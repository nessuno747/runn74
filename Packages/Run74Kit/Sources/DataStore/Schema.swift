import Foundation
import RunningCore
import SwiftData

enum RunSchemaV1: VersionedSchema {
    static let versionIdentifier = Schema.Version(1, 0, 0)
    static var models: [any PersistentModel.Type] { [Workout.self] }

    @Model
    final class Workout {
        #Index<Workout>([\.start, \.id])
        @Attribute(.unique) var id: UUID
        var start: Date
        var durationSeconds: Int

        init(_ value: ScheduledWorkout) {
            id = value.id
            start = value.start
            durationSeconds = value.durationSeconds
        }

        var value: ScheduledWorkout {
            ScheduledWorkout(id: id, start: start, durationSeconds: durationSeconds)
        }
    }
}

enum RunSchemaV2: VersionedSchema {
    typealias Workout = RunSchemaV1.Workout
    static let versionIdentifier = Schema.Version(2, 0, 0)
    static var models: [any PersistentModel.Type] { [Workout.self, Activity.self, SampleBlock.self] }

    @Model
    final class Activity {
        #Index<Activity>([\.start, \.id])
        @Attribute(.unique) var id: UUID
        var workoutID: UUID?
        var start: Date
        var durationSeconds: Int
        var distanceMeters: Double

        init(_ value: RecordedActivity) {
            id = value.id
            workoutID = value.workoutID
            start = value.start
            durationSeconds = value.durationSeconds
            distanceMeters = value.distanceMeters
        }

        var value: RecordedActivity {
            RecordedActivity(id: id, workoutID: workoutID, start: start,
                             durationSeconds: durationSeconds, distanceMeters: distanceMeters)
        }
    }

    // One opaque synthetic stream per activity for the M1 storage benchmark.
    @Model
    final class SampleBlock {
        #Unique<SampleBlock>([\.activityID, \.sequence])
        var activityID: UUID
        var sequence: Int
        var sampleCount: Int
        var payload: Data

        init(activityID: UUID, sequence: Int, sampleCount: Int, payload: Data) {
            self.activityID = activityID
            self.sequence = sequence
            self.sampleCount = sampleCount
            self.payload = payload
        }
    }
}

enum RunSchemaV3: VersionedSchema {
    static let versionIdentifier = Schema.Version(3, 0, 0)
    static var models: [any PersistentModel.Type] {
        [RunSchemaV1.Workout.self, Activity.self, RunSchemaV2.SampleBlock.self, Exchange.self]
    }

    @Model
    final class Activity {
        #Index<Activity>([\.start, \.id])
        @Attribute(.unique) var id: UUID
        var workoutID: UUID?
        var start: Date
        var durationSeconds: Int
        var distanceMeters: Double
        var isPartial: Bool = false

        init(_ value: RecordedActivity) {
            id = value.id
            workoutID = value.workoutID
            start = value.start
            durationSeconds = value.durationSeconds
            distanceMeters = value.distanceMeters
            isPartial = value.isPartial
        }

        var value: RecordedActivity {
            RecordedActivity(id: id, workoutID: workoutID, start: start,
                             durationSeconds: durationSeconds, distanceMeters: distanceMeters, isPartial: isPartial)
        }
    }

    @Model
    final class Exchange {
        @Attribute(.unique) var key: String = "current"
        var phone: Bool
        var generation: Int
        var workoutID: UUID
        var latestID: UUID?
        var ready: Bool
        var pending: Bool = false

        init(phone: Bool, generation: Int, workoutID: UUID) {
            self.phone = phone
            self.generation = generation
            self.workoutID = workoutID
            ready = !phone
        }
    }
}

enum RunSchemaV4: VersionedSchema {
    static let versionIdentifier = Schema.Version(4, 0, 0)
    static var models: [any PersistentModel.Type] { RunSchemaV3.models + [HealthWrite.self] }

    @Model
    final class HealthWrite {
        @Attribute(.unique) var activityID: UUID
        init(activityID: UUID) { self.activityID = activityID }
    }
}

enum RunMigration: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] { [RunSchemaV1.self, RunSchemaV2.self, RunSchemaV3.self, RunSchemaV4.self] }
    static var stages: [MigrationStage] {
        [.lightweight(fromVersion: RunSchemaV1.self, toVersion: RunSchemaV2.self),
         .lightweight(fromVersion: RunSchemaV2.self, toVersion: RunSchemaV3.self),
         .lightweight(fromVersion: RunSchemaV3.self, toVersion: RunSchemaV4.self)]
    }
}
