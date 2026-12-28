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

enum RunMigration: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] { [RunSchemaV1.self, RunSchemaV2.self] }
    static var stages: [MigrationStage] { [.lightweight(fromVersion: RunSchemaV1.self, toVersion: RunSchemaV2.self)] }
}
