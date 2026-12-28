import Foundation

public struct ScheduledWorkout: Sendable, Equatable, Identifiable, Codable {
    public let id: UUID
    public let start: Date
    public let durationSeconds: Int

    public init(id: UUID, start: Date, durationSeconds: Int) {
        self.id = id
        self.start = start
        self.durationSeconds = durationSeconds
    }
}

public struct RecordedActivity: Sendable, Equatable, Identifiable, Codable {
    public let id: UUID
    public let workoutID: UUID?
    public let start: Date
    public let durationSeconds: Int
    public let distanceMeters: Double
    public let isPartial: Bool

    public init(id: UUID, workoutID: UUID?, start: Date, durationSeconds: Int,
                distanceMeters: Double, isPartial: Bool = false) {
        self.id = id
        self.workoutID = workoutID
        self.start = start
        self.durationSeconds = durationSeconds
        self.distanceMeters = distanceMeters
        self.isPartial = isPartial
    }

    public var averageSecondsPerKilometer: Double? {
        guard durationSeconds > 0, distanceMeters.isFinite, distanceMeters > 0 else { return nil }
        let pace = Double(durationSeconds) * 1_000 / distanceMeters
        return pace.isFinite ? pace : nil
    }
}
