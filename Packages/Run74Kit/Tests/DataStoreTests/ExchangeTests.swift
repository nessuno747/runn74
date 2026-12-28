import Foundation
import RunningCore
import SwiftData
import Testing
@testable import DataStore

struct ExchangeTests {
    private let root = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
    private var phoneURL: URL { root.appending(path: "phone") }
    private var watchURL: URL { root.appending(path: "watch") }
    private let start = Date(timeIntervalSinceReferenceDate: 700_000_000.1234567)

    private func session() -> ScheduledWorkout {
        ScheduledWorkout(id: UUID(), start: start, durationSeconds: 100)
    }

    private func run(_ workout: ScheduledWorkout) -> RecordedActivity {
        RecordedActivity(id: UUID(), workoutID: workout.id, start: start, durationSeconds: 101, distanceMeters: 300.5)
    }

    @Test func restartAndCoalescedReceipt() async throws {
        defer { try? FileManager.default.removeItem(at: root) }
        let first = session()
        let result = run(first)
        let plan: Data
        let sent: Data
        do {
            let phone = try await RunStore.open(at: phoneURL)
            let watch = try await RunStore.open(at: watchURL)
            try await phone.schedule(first)
            try await phone.schedule(first)
            await #expect(throws: ExchangeError.unfinishedWorkout) { try await phone.schedule(session()) }
            plan = try #require(try await phone.outbound(phone: true))
            try await watch.receive(plan, phone: false)
            let ready = try #require(try await watch.outbound(phone: false))
            try await phone.receive(ready, phone: true)
            #expect(try await phone.snapshot().ready)
            #expect(try await phone.outbound(phone: true) == plan)
            try await watch.finish(result)
            try await watch.finish(result)
            sent = try #require(try await watch.outbound(phone: false))
        }
        let phone = try await RunStore.open(at: phoneURL)
        let watch = try await RunStore.open(at: watchURL)
        #expect(try await watch.snapshot().pending)
        #expect(try await watch.outbound(phone: false) == sent)
        try await phone.receive(sent, phone: true)
        try await phone.receive(sent, phone: true)
        let receipt = try #require(try await phone.outbound(phone: true))
        let second = session()
        try await phone.schedule(second)
        let next = try #require(try await phone.outbound(phone: true))
        try await watch.receive(next, phone: false)
        try await watch.receive(next, phone: false)
        try await watch.receive(receipt, phone: false)
        try await watch.receive(plan, phone: false)
        try await phone.receive(sent, phone: true)
        let current = try await watch.snapshot()
        #expect(current.workout == second && current.latest == result && !current.pending && current.ready)
        #expect(try await phone.snapshot().latest == result)
        #expect(try await watch.workout(id: first.id) == nil)

        let secondResult = run(second)
        try await watch.finish(secondResult)
        let final = try #require(try await watch.outbound(phone: false))
        try await phone.receive(final, phone: true)
        let ack = try #require(try await phone.outbound(phone: true))
        try await watch.receive(ack, phone: false)
        try await watch.receive(next, phone: false)
        try await watch.receive(ack, phone: false)
        let done = try await watch.snapshot()
        #expect(!done.pending && done.workout == nil && done.latest == secondResult)
        #expect(try await phone.snapshot() == done)
        #expect(try await phone.activity(id: result.id) == result)
        #expect(try await watch.activity(id: result.id) == nil)
    }

    @Test func rejectsInvalidMessagesAndConflictingResults() async throws {
        defer { try? FileManager.default.removeItem(at: root) }
        let phone = try await RunStore.open(at: phoneURL)
        let watch = try await RunStore.open(at: watchURL)
        let first = session()
        try await phone.schedule(first)
        let plan = try #require(try await phone.outbound(phone: true))
        let newer = Data(#"{"version":2,"generation":1}"#.utf8)
        await #expect(throws: ExchangeError.unsupportedVersion) { try await watch.receive(newer, phone: false) }
        await #expect(throws: ExchangeError.invalidMessage) {
            try await watch.receive(Data(repeating: 1, count: 4097), phone: false)
        }
        try await watch.receive(plan, phone: false)
        await #expect(throws: RunStoreError.invalidRecord) { try await watch.finish(run(session())) }
        let original = run(first)
        try await watch.finish(original)
        await #expect(throws: ExchangeError.conflict) { try await watch.finish(run(first)) }
        let wrong = Data(#"{"version":1,"generation":1,"receipt":"00000000-0000-0000-0000-000000000000"}"#.utf8)
        await #expect(throws: ExchangeError.conflict) { try await watch.receive(wrong, phone: false) }
        #expect(try await watch.snapshot().pending)
        #expect(try await watch.snapshot().latest == original)
    }

    @Test func newWatchAcceptsCurrentScheduleAndReturnsPartialRun() async throws {
        defer { try? FileManager.default.removeItem(at: root) }
        let phone = try await RunStore.open(at: phoneURL)
        let first = session()
        try await phone.schedule(first)
        do {
            let watch = try await RunStore.open(at: watchURL)
            let plan = try #require(try await phone.outbound(phone: true))
            try await watch.receive(plan, phone: false)
            try await watch.finish(run(first))
            let result = try #require(try await watch.outbound(phone: false))
            try await phone.receive(result, phone: true)
        }

        let fresh = try await RunStore.open(at: root.appending(path: "fresh"))
        let oldReceipt = try #require(try await phone.outbound(phone: true))
        try await fresh.receive(oldReceipt, phone: false)
        #expect(try await fresh.outbound(phone: false) == nil)
        let second = session()
        try await phone.schedule(second)
        let current = try #require(try await phone.outbound(phone: true))
        try await fresh.receive(current, phone: false)
        #expect(try await fresh.snapshot().workout == second)
        let partial = RecordedActivity(id: UUID(), workoutID: second.id, start: start,
                                       durationSeconds: 30, distanceMeters: 80, isPartial: true)
        try await fresh.finish(partial)
        let report = try #require(try await fresh.outbound(phone: false))
        try await phone.receive(report, phone: true)
        let reopened = try await RunStore.open(at: phoneURL)
        #expect(try await reopened.snapshot().latest == partial)
        #expect(try await reopened.activity(id: partial.id)?.isPartial == true)
        try await reopened.schedule(session())
    }

    @Test func migrateV2PreservesUnrelatedRecords() async throws {
        defer { try? FileManager.default.removeItem(at: root) }
        try FileManager.default.createDirectory(at: phoneURL, withIntermediateDirectories: true)
        let first = session()
        let result = run(first)
        do {
            let schema = Schema(versionedSchema: RunSchemaV2.self)
            let config = ModelConfiguration(schema: schema, url: phoneURL.appending(path: "Run74.store"),
                                            cloudKitDatabase: .none)
            let container = try ModelContainer(for: schema, configurations: [config])
            let context = ModelContext(container)
            context.insert(RunSchemaV2.Workout(first))
            context.insert(RunSchemaV2.Activity(result))
            context.insert(RunSchemaV2.SampleBlock(activityID: result.id, sequence: 0,
                                                    sampleCount: 1, payload: Data([42])))
            try context.save()
        }
        let phone = try await RunStore.open(at: phoneURL)
        #expect(try await phone.outbound(phone: true) == nil)
        try await phone.schedule(session())
        #expect(try await phone.workout(id: first.id) == first)
        #expect(try await phone.activity(id: result.id) == result)
        #expect(try await phone.sampleBlock(activityID: result.id, sequence: 0) == Data([42]))
    }

    @Test func phoneReceiptCannotConfirmHealthWrite() async throws {
        defer { try? FileManager.default.removeItem(at: root) }
        let first = session()
        let result = run(first)
        let phone = try await RunStore.open(at: phoneURL)
        do {
            let watch = try await RunStore.open(at: watchURL)
            try await phone.schedule(first)
            try await watch.receive(#require(try await phone.outbound(phone: true)), phone: false)
            try await watch.finish(result, awaitingHealth: true)
            try await phone.receive(#require(try await watch.outbound(phone: false)), phone: true)
            try await watch.receive(#require(try await phone.outbound(phone: true)), phone: false)
            let snapshot = try await watch.snapshot()
            #expect(snapshot.healthUnconfirmed && !snapshot.pending)
        }
        let reopened = try await RunStore.open(at: watchURL)
        #expect(try await reopened.snapshot().healthUnconfirmed)
        try await reopened.confirmHealthWrite(id: UUID())
        #expect(try await reopened.snapshot().healthUnconfirmed)
        try await reopened.confirmHealthWrite(id: result.id)
        #expect(try await reopened.snapshot().healthUnconfirmed == false)
    }
}
