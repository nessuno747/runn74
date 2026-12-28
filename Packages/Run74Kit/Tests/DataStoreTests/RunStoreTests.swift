import Foundation
import RunningCore
import SwiftData
import Testing
@testable import DataStore

struct RunStoreTests {
    private let directory = FileManager.default.temporaryDirectory
        .appending(path: UUID().uuidString, directoryHint: .isDirectory)
    private let start = Date(timeIntervalSinceReferenceDate: 700_000_000)

    private func seedV1(_ workout: ScheduledWorkout) throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let schema = Schema(versionedSchema: RunSchemaV1.self)
        let config = ModelConfiguration(schema: schema, url: directory.appending(path: "Run74.store"),
                                        cloudKitDatabase: .none)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        context.insert(RunSchemaV1.Workout(workout))
        try context.save()
    }

    @Test func migratesWorkoutAndPersistsNewActivity() async throws {
        defer { try? FileManager.default.removeItem(at: directory) }
        let workout = ScheduledWorkout(id: UUID(), start: start, durationSeconds: 1200)
        let activity = RecordedActivity(id: UUID(), workoutID: workout.id, start: start,
                                        durationSeconds: 1199, distanceMeters: 3250.5)
        try seedV1(workout)
        do {
            let store = try await RunStore.open(at: directory)
            #expect(try await store.workout(id: workout.id) == workout)
            try await store.save(activity)
        }
        let reopened = try await RunStore.open(at: directory)
        #expect(try await reopened.workout(id: workout.id) == workout)
        #expect(try await reopened.activity(id: activity.id) == activity)
        let values = try directory.resourceValues(forKeys: [.isExcludedFromBackupKey])
        #expect(values.isExcludedFromBackup == true)
    }

    @Test func calendarLimitsOrdersAndReplaces() async throws {
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = try await RunStore.open(at: directory)
        let rows = [0, 0, 60, 120].map {
            ScheduledWorkout(id: UUID(), start: start.addingTimeInterval(Double($0)), durationSeconds: 900)
        }
        try await store.save(rows.reversed())
        let end = start.addingTimeInterval(120)
        let result = try await store.workouts(from: start, until: end, limit: 50)
        #expect(result == rows.prefix(2).sorted { $0.id < $1.id } + [rows[2]])
        #expect(try await store.workouts(from: start, until: end, limit: 1) == Array(result.prefix(1)))
        let edited = ScheduledWorkout(id: rows[2].id, start: start, durationSeconds: 1800)
        try await store.save(edited)
        #expect(try await store.workout(id: edited.id) == edited)
        #expect(try await store.workouts(from: start, until: end, limit: 50).count == 3)
        await #expect(throws: RunStoreError.invalidRange) {
            try await store.workouts(from: start, until: end, limit: 0)
        }
    }

    @Test func invalidBatchLeavesNoPartialWrites() async throws {
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = try await RunStore.open(at: directory)
        let valid = ScheduledWorkout(id: UUID(), start: start, durationSeconds: 60)
        let invalid = ScheduledWorkout(id: UUID(), start: start, durationSeconds: -1)
        await #expect(throws: RunStoreError.invalidRecord) { try await store.save([valid, invalid]) }
        await #expect(throws: RunStoreError.invalidBatch) { try await store.save([valid, valid]) }
        #expect(try await store.workout(id: valid.id) == nil)
    }

    @Test func blocksAreBoundedImmutableAndReplayable() async throws {
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = try await RunStore.open(at: directory)
        let id = UUID()
        let bytes = Data(repeating: 42, count: 65536)
        await #expect(throws: RunStoreError.missingActivity) {
            try await store.saveSampleBlock(activityID: id, sequence: 0, sampleCount: 1, payload: bytes)
        }
        try await store.save(RecordedActivity(id: id, workoutID: nil, start: start,
                                              durationSeconds: 30, distanceMeters: 112))
        for _ in 0..<2 {
            try await store.saveSampleBlock(activityID: id, sequence: 0, sampleCount: 1, payload: bytes)
        }
        await #expect(throws: RunStoreError.conflictingBlock) {
            try await store.saveSampleBlock(activityID: id, sequence: 0, sampleCount: 2, payload: bytes)
        }
        await #expect(throws: RunStoreError.invalidBlock) {
            try await store.saveSampleBlock(activityID: id, sequence: 1, sampleCount: 1, payload: bytes + Data([1]))
        }
        let reopened = try await RunStore.open(at: directory)
        #expect(try await reopened.sampleBlock(activityID: id, sequence: 0) == bytes)
        #expect(try await reopened.sampleBlock(activityID: id, sequence: 1) == nil)
    }
}
