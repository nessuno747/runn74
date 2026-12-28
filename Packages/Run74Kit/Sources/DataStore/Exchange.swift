import Foundation
import RunningCore
import SwiftData

public struct RunSnapshot: Sendable, Equatable {
    public let workout: ScheduledWorkout?
    public let ready: Bool
    public let latest: RecordedActivity?
    public let pending: Bool
    public let healthUnconfirmed: Bool
}

public enum ExchangeError: Error, Equatable {
    case unsupportedVersion, invalidMessage, conflict, unfinishedWorkout, missingRecord
}

private typealias Exchange = RunSchemaV3.Exchange

// Each side sends a complete replacement for its previous application context.
private struct Context: Codable {
    let version: Int
    let generation: Int
    let workout: ScheduledWorkout? // Phone only
    let result: RecordedActivity? // Watch only
    let receipt: UUID? // Last result on phone, current workout on Watch
}

public extension RunStore {
    func snapshot() throws -> RunSnapshot {
        guard let state = try exchange() else {
            return RunSnapshot(workout: nil, ready: false, latest: nil, pending: false, healthUnconfirmed: false)
        }
        let latest = try state.latestID.map { id in
            guard let value = try activity(id: id) else { throw ExchangeError.missingRecord }
            return value
        }
        let hasResult = latest?.workoutID == state.workoutID
        guard let current = try workout(id: state.workoutID) else { throw ExchangeError.missingRecord }
        return RunSnapshot(workout: hasResult ? nil : current, ready: !hasResult && state.ready,
                           latest: latest, pending: state.pending,
                           healthUnconfirmed: try hasPendingHealthWrite())
    }

    func schedule(_ workout: ScheduledWorkout) throws {
        try validate(workout)
        let state = try exchange()
        if let state {
            guard state.phone, state.generation < Int.max else { throw ExchangeError.conflict }
            if state.workoutID == workout.id, try self.workout(id: workout.id) == workout { return }
            guard try snapshot().workout == nil else { throw ExchangeError.unfinishedWorkout }
        }
        guard try self.workout(id: workout.id) == nil else { throw ExchangeError.conflict }
        try install(workout, generation: (state?.generation ?? 0) + 1, phone: true, state: state)
    }

    func finish(_ activity: RecordedActivity, awaitingHealth: Bool = false) throws {
        guard let state = try exchange(), !state.phone else { throw ExchangeError.conflict }
        try record(activity, state: state, awaitingHealth: awaitingHealth)
    }

    func confirmHealthWrite(id: UUID) throws {
        if let marker = try pendingHealthWrite(id: id) {
            modelContext.delete(marker)
            try commit()
        }
    }

    func outbound(phone: Bool) throws -> Data? {
        guard let state = try exchange() else { return nil }
        guard phone == state.phone else { throw ExchangeError.conflict }
        let view = try snapshot()
        let context = Context(version: 1, generation: state.generation,
                              workout: phone ? view.workout : nil,
                              result: state.pending ? view.latest : nil,
                              receipt: phone ? state.latestID : state.workoutID)
        let encoder = JSONEncoder()
        encoder.outputFormatting = .sortedKeys
        return try encoder.encode(context)
    }

    func receive(_ data: Data, phone: Bool) throws {
        guard data.count <= 4096, let message = try? JSONDecoder().decode(Context.self, from: data),
              message.generation > 0 else { throw ExchangeError.invalidMessage }
        guard message.version == 1 else { throw ExchangeError.unsupportedVersion }
        let state = try exchange()
        if let state {
            guard state.phone == phone else { throw ExchangeError.conflict }
            if message.generation < state.generation { return }
        }
        if phone {
            guard let state, message.generation == state.generation, message.workout == nil,
                  message.receipt == state.workoutID else { throw ExchangeError.conflict }
            if let result = message.result {
                try record(result, state: state)
            } else if !state.ready {
                state.ready = true
                try commit()
            }
        } else {
            try acceptSchedule(message, state: state)
        }
    }
}

private extension RunStore {
    func exchange() throws -> Exchange? {
        var query = FetchDescriptor<Exchange>()
        query.fetchLimit = 1
        return try modelContext.fetch(query).first
    }

    func validate(_ workout: ScheduledWorkout) throws {
        guard (1...86_400).contains(workout.durationSeconds), workout.start.timeIntervalSinceReferenceDate.isFinite
        else { throw RunStoreError.invalidRecord }
    }

    func acceptSchedule(_ message: Context, state: Exchange?) throws {
        guard message.result == nil else { throw ExchangeError.invalidMessage }
        if let state, state.generation == message.generation {
            if let incoming = message.workout {
                // A delayed copy of the original schedule must never reopen a completed run.
                guard try workout(id: state.workoutID) == incoming else { throw ExchangeError.conflict }
                return
            }
            guard let receipt = message.receipt, receipt == state.latestID,
                  try activity(id: receipt)?.workoutID == state.workoutID else { throw ExchangeError.conflict }
            if state.pending {
                state.pending = false
                try commit()
            }
            return
        }

        // A newer schedule may replace a standalone receipt before it reaches the Watch.
        if let state {
            guard message.receipt == state.latestID, message.generation - 1 == state.generation,
                  try snapshot().workout == nil else { throw ExchangeError.conflict }
        } else if message.workout == nil, message.receipt != nil {
            // A reinstalled Watch has no local result to acknowledge.
            return
        }
        guard let incoming = message.workout, try workout(id: incoming.id) == nil
        else { throw ExchangeError.conflict }
        try validate(incoming)
        try install(incoming, generation: message.generation, phone: false, state: state)
    }

    func install(_ workout: ScheduledWorkout, generation: Int, phone: Bool, state: Exchange?) throws {
        if let state {
            if !phone {
                let oldID = state.workoutID
                let query = FetchDescriptor<RunSchemaV1.Workout>(predicate: #Predicate { $0.id == oldID })
                if let old = try modelContext.fetch(query).first { modelContext.delete(old) }
            }
            state.generation = generation
            state.workoutID = workout.id
            state.pending = false
            state.ready = !phone
        } else {
            modelContext.insert(Exchange(phone: phone, generation: generation, workoutID: workout.id))
        }
        modelContext.insert(RunSchemaV1.Workout(workout))
        try commit()
    }

    func hasPendingHealthWrite() throws -> Bool {
        var query = FetchDescriptor<RunSchemaV4.HealthWrite>()
        query.fetchLimit = 1
        return try !modelContext.fetch(query).isEmpty
    }

    func pendingHealthWrite(id: UUID) throws -> RunSchemaV4.HealthWrite? {
        var query = FetchDescriptor<RunSchemaV4.HealthWrite>(predicate: #Predicate { $0.activityID == id })
        query.fetchLimit = 1
        return try modelContext.fetch(query).first
    }

    func record(_ result: RecordedActivity, state: Exchange, awaitingHealth: Bool = false) throws {
        guard result.workoutID == state.workoutID, result.id != state.workoutID,
              (0...172_800).contains(result.durationSeconds), (0...1_000_000).contains(result.distanceMeters),
              result.start.timeIntervalSinceReferenceDate.isFinite else { throw RunStoreError.invalidRecord }
        let view = try snapshot()
        if view.latest == result { return }
        guard view.workout != nil, try activity(id: result.id) == nil else { throw ExchangeError.conflict }
        if !state.phone, let oldID = state.latestID, try pendingHealthWrite(id: oldID) == nil {
            let query = FetchDescriptor<RunSchemaV3.Activity>(predicate: #Predicate { $0.id == oldID })
            if let old = try modelContext.fetch(query).first { modelContext.delete(old) }
        }
        if awaitingHealth { modelContext.insert(RunSchemaV4.HealthWrite(activityID: result.id)) }
        modelContext.insert(RunSchemaV3.Activity(result))
        state.latestID = result.id
        state.ready = true
        state.pending = !state.phone
        try commit()
    }
}
