import Foundation
import RunningCore
import SwiftData

public enum RunStoreError: Error, Equatable {
    case invalidBatch, invalidRecord, invalidRange, invalidBlock
    case missingActivity, conflictingBlock, backupExclusionFailed
}

@ModelActor
public actor RunStore {
    private typealias Workout = RunSchemaV2.Workout
    private typealias Activity = RunSchemaV2.Activity
    private typealias SampleBlock = RunSchemaV2.SampleBlock

    /// The URL must be a dedicated storage directory. Its entire contents are excluded from backup.
    @concurrent public static func open(at url: URL? = nil) async throws -> RunStore {
        var directory = url ?? URL.applicationSupportDirectory.appending(path: "Run74", directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        try directory.setResourceValues(values)
        let schema = Schema(versionedSchema: RunSchemaV2.self)
        let config = ModelConfiguration(schema: schema, url: directory.appending(path: "Run74.store"),
                                        cloudKitDatabase: .none)
        let container = try ModelContainer(for: schema, migrationPlan: RunMigration.self, configurations: [config])
        directory.removeAllCachedResourceValues()
        guard try directory.resourceValues(forKeys: [.isExcludedFromBackupKey]).isExcludedFromBackup == true else {
            throw RunStoreError.backupExclusionFailed
        }
        return RunStore(modelContainer: container)
    }

    public func save(_ workout: ScheduledWorkout) throws { try save([workout]) }
    public func save(_ activity: RecordedActivity) throws { try save([activity]) }

    // Local edits replace the same UUID. Remote source reconciliation is a separate operation.
    public func save(_ workouts: [ScheduledWorkout]) throws {
        try validateBatch(workouts)
        guard workouts.allSatisfy({ $0.durationSeconds > 0 && $0.start.timeIntervalSinceReferenceDate.isFinite })
        else { throw RunStoreError.invalidRecord }
        for workout in workouts { modelContext.insert(Workout(workout)) }
        try commit()
    }

    public func save(_ activities: [RecordedActivity]) throws {
        try validateBatch(activities)
        guard activities.allSatisfy({
            $0.durationSeconds >= 0 && $0.start.timeIntervalSinceReferenceDate.isFinite
                && $0.distanceMeters.isFinite && $0.distanceMeters >= 0
        }) else { throw RunStoreError.invalidRecord }
        for activity in activities { modelContext.insert(Activity(activity)) }
        try commit()
    }

    public func workout(id: UUID) throws -> ScheduledWorkout? {
        try first(#Predicate<Workout> { $0.id == id })?.value
    }

    public func activity(id: UUID) throws -> RecordedActivity? {
        try first(#Predicate<Activity> { $0.id == id })?.value
    }

    public func workouts(from: Date, until: Date, limit: Int) throws -> [ScheduledWorkout] {
        guard from < until, (1...500).contains(limit) else { throw RunStoreError.invalidRange }
        var query = FetchDescriptor<Workout>(
            predicate: #Predicate { $0.start >= from && $0.start < until },
            sortBy: [SortDescriptor(\.start), SortDescriptor(\.id)]
        )
        query.fetchLimit = limit
        return try modelContext.fetch(query).map(\.value)
    }

    public func saveSampleBlock(activityID: UUID, sequence: Int, sampleCount: Int, payload: Data) throws {
        guard sequence >= 0, sampleCount > 0, (1...65_536).contains(payload.count)
        else { throw RunStoreError.invalidBlock }
        guard try activity(id: activityID) != nil else { throw RunStoreError.missingActivity }
        if let prior = try block(activityID: activityID, sequence: sequence) {
            guard prior.sampleCount == sampleCount, prior.payload == payload
            else { throw RunStoreError.conflictingBlock }
            return
        }
        modelContext.insert(SampleBlock(activityID: activityID, sequence: sequence,
                                        sampleCount: sampleCount, payload: payload))
        try commit()
    }

    public func sampleBlock(activityID: UUID, sequence: Int) throws -> Data? {
        try block(activityID: activityID, sequence: sequence)?.payload
    }

    private func block(activityID: UUID, sequence: Int) throws -> SampleBlock? {
        try first(#Predicate<SampleBlock> { $0.activityID == activityID && $0.sequence == sequence })
    }

    private func first<T: PersistentModel>(_ predicate: Predicate<T>) throws -> T? {
        var query = FetchDescriptor<T>(predicate: predicate)
        query.fetchLimit = 1
        return try modelContext.fetch(query).first
    }

    private func validateBatch<T: Identifiable>(_ records: [T]) throws {
        guard (1...500).contains(records.count), Set(records.map(\.id)).count == records.count
        else { throw RunStoreError.invalidBatch }
    }

    private func commit() throws {
        do { try modelContext.save() }
        catch {
            modelContext.rollback()
            throw error
        }
    }
}
