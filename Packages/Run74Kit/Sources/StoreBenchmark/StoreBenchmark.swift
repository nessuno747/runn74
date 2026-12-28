import DataStore
import Foundation
import RunningCore

@main
struct StoreBenchmark {
    enum Failure: Error { case invalidResult }

    static func main() async throws {
        let directory = FileManager.default.temporaryDirectory
            .appending(path: UUID().uuidString, directoryHint: .isDirectory)
        defer { try? FileManager.default.removeItem(at: directory) }
        let epoch = Date(timeIntervalSince1970: 1_700_000_000)
        let clock = ContinuousClock()
        let start = clock.now
        let last = try await populate(directory, epoch: epoch)
        print("Population:", start.duration(to: clock.now))
        let reopen = clock.now
        let store = try await RunStore.open(at: directory)
        guard try await store.activity(id: last.id) == last,
              try await store.sampleBlock(activityID: last.id, sequence: 0) == payload(9_999)
        else { throw Failure.invalidResult }
        print("Reopen + last activity and block:", reopen.duration(to: clock.now))

        for days in [7, 31] {
            var times = [Duration]()
            for index in 0..<30 {
                let from = epoch.addingTimeInterval(Double(index * 271) * 86_400)
                let until = from.addingTimeInterval(Double(days) * 86_400)
                let elapsed = try await clock.measure {
                    let page = try await store.workouts(from: from, until: until, limit: 50)
                    guard page.count == days, page.first?.start == from,
                          page.last?.start == until.addingTimeInterval(-86_400)
                    else { throw Failure.invalidResult }
                }
                times.append(elapsed)
            }
            times.sort()
            print(days, "days, n=30, median:", (times[14] + times[15]) / 2,
                  "p95:", times[28], "max:", times[29])
        }
    }

    private static func payload(_ index: Int) -> Data {
        // 100 synthetic records of 16 bytes each. No sensor codec is assumed.
        Data((0..<1_600).map { UInt8(truncatingIfNeeded: index + $0) })
    }

    private static func populate(_ directory: URL, epoch: Date) async throws -> RecordedActivity {
        let store = try await RunStore.open(at: directory)
        var last: RecordedActivity?
        for base in stride(from: 0, to: 10_000, by: 500) {
            let workouts = (base..<(base + 500)).map { index in
                ScheduledWorkout(id: UUID(), start: epoch.addingTimeInterval(Double(index) * 86_400),
                                 durationSeconds: 1_800)
            }
            let activities = workouts.map {
                RecordedActivity(id: UUID(), workoutID: $0.id, start: $0.start,
                                 durationSeconds: 1_820, distanceMeters: 5_000)
            }
            try await store.save(workouts)
            try await store.save(activities)
            for (offset, activity) in activities.enumerated() {
                try await store.saveSampleBlock(activityID: activity.id, sequence: 0,
                                                sampleCount: 100, payload: payload(base + offset))
            }
            last = activities.last
        }
        guard let last else { throw Failure.invalidResult }
        return last
    }
}
