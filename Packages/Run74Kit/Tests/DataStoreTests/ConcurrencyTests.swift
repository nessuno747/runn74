import DataStore
import Foundation
import RunningCore
import Testing

struct ConcurrencyTests {
    @Test func competingWritesPersistOnlyTheSuccessfulPayload() async throws {
        let directory = FileManager.default.temporaryDirectory
            .appending(path: UUID().uuidString, directoryHint: .isDirectory)
        defer { try? FileManager.default.removeItem(at: directory) }

        let id = UUID()
        let winner: Data
        do {
            let store = try await RunStore.open(at: directory)
            try await store.save(RecordedActivity(id: id, workoutID: nil,
                                                  start: Date(timeIntervalSinceReferenceDate: 700_000_000),
                                                  durationSeconds: 30, distanceMeters: 112))

            @Sendable func attempt(_ payload: Data) async throws -> Data? {
                do {
                    try await store.saveSampleBlock(activityID: id, sequence: 0, sampleCount: 1, payload: payload)
                    return payload
                } catch RunStoreError.conflictingBlock {
                    return nil
                }
            }

            async let first = attempt(Data([1, 2]))
            async let second = attempt(Data([3, 4]))
            let results = try await [first, second].compactMap { $0 }
            try #require(results.count == 1)
            winner = results[0]
        }

        let reopened = try await RunStore.open(at: directory)
        #expect(try await reopened.sampleBlock(activityID: id, sequence: 0) == winner)
    }

    @Test func openingOnExistingFilePreservesItsContents() async throws {
        let file = FileManager.default.temporaryDirectory
            .appending(path: UUID().uuidString, directoryHint: .notDirectory)
        let original = Data("existing file".utf8)
        try original.write(to: file, options: .withoutOverwriting)
        defer { try? FileManager.default.removeItem(at: file) }

        await #expect {
            try await RunStore.open(at: file)
        } throws: { error in
            (error as? CocoaError)?.code == .fileWriteFileExists
        }
        #expect(try Data(contentsOf: file) == original)
    }
}
