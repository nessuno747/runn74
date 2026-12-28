import Foundation
import RunningCore
import Testing

@Test func paceUsesActualDuration() {
    let plan = ScheduledWorkout(id: UUID(), start: Date(timeIntervalSince1970: 0), durationSeconds: 600)
    let activity = RecordedActivity(id: UUID(), workoutID: plan.id, start: plan.start,
                                    durationSeconds: 630, distanceMeters: 2_000)
    #expect(activity.averageSecondsPerKilometer == 315)
    #expect(activity.workoutID == plan.id)
    #expect(activity.id != plan.id)
}

@Test(arguments: [0.0, -1, .nan, .infinity, Double.leastNonzeroMagnitude])
func invalidDistanceHasNoPace(_ meters: Double) {
    let activity = RecordedActivity(id: UUID(), workoutID: nil, start: Date(timeIntervalSince1970: 0),
                                    durationSeconds: 30, distanceMeters: meters)
    #expect(activity.averageSecondsPerKilometer == nil)
}
