#if os(watchOS)
import HealthKit
import RunningCore
import SwiftUI

struct WatchRunView: View {
    let workout: ScheduledWorkout
    let save: @MainActor (RecordedActivity) async throws -> Void

    let confirmHealth: @MainActor (UUID) async throws -> Void

    @StateObject private var run = WatchRun()
    @State private var confirmingEnd = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(spacing: 8) {
                let goal = Duration.seconds(workout.durationSeconds).formatted(.time(pattern: .hourMinuteSecond))
                if case .running(let start) = run.phase {
                    let target = start.addingTimeInterval(TimeInterval(workout.durationSeconds))
                    TimelineView(.explicit([start, target])) { context in
                        if context.date >= target {
                            Text("Obiettivo raggiunto").bold().foregroundStyle(.green)
                        } else {
                            Text("Obiettivo · \(goal)").font(.footnote)
                        }
                    }
                } else {
                    Text("Obiettivo · \(goal)").font(.footnote)
                }
                switch run.phase {
                case .ready:
                    Text("Corsa all’aperto")
                    Button("Avvia") {
                        Task { await run.start(workoutID: workout.id, save: save, confirm: confirmHealth) }
                    }
                    .buttonStyle(.borderedProminent)
                case .starting:
                    ProgressView("Avvio…")
                case .running(let start):
                    Text(start, style: .timer)
                        .font(.title.bold()).monospacedDigit()
                        .accessibilityLabel("Tempo trascorso")
                    distance
                    Button("Termina", role: .destructive) { confirmingEnd = true }
                        .confirmationDialog("Terminare la corsa?", isPresented: $confirmingEnd, titleVisibility: .visible) {
                            Button("Termina e salva", role: .destructive) { run.stop() }
                            Button("Continua", role: .cancel) {}
                        }
                case .saving:
                    ProgressView("Salvataggio…")
                case .retry(let result):
                    Text("Salvataggio locale fallito. Riprova prima di uscire.")
                    Button("Riprova") { Task { await run.retry(result, save: save, confirm: confirmHealth) } }
                case .saved(let result):
                    Text("Salvata su Watch").font(.headline)
                    Text(Duration.seconds(result.durationSeconds).formatted(.time(pattern: .hourMinuteSecond)))
                    distance
                }
                if let warning = run.warning {
                    Text(warning).font(.footnote).foregroundStyle(.orange)
                }
                if case .saved = run.phase {
                    Button("Chiudi") { dismiss() }
                }
            }
            .multilineTextAlignment(.center)
        }
        .navigationBarBackButtonHidden(run.phase != .ready)
        .interactiveDismissDisabled(run.phase != .ready)
    }

    private var distance: some View {
        Group {
            if run.meters > 0 {
                Text("\(run.meters / 1000, format: .number.precision(.fractionLength(2))) km")
                    .font(.title3).monospacedDigit()
            } else {
                Text("Distanza non rilevata").font(.footnote)
            }
        }
    }
}

@MainActor
private final class WatchRun: NSObject, ObservableObject, HKWorkoutSessionDelegate, HKLiveWorkoutBuilderDelegate {
    enum Phase: Equatable {
        case ready, starting, running(Date), saving, retry(RecordedActivity), saved(RecordedActivity)
    }

    @Published private(set) var phase: Phase = .ready
    @Published private(set) var meters = 0.0
    @Published private(set) var warning: String?

    private let store = HKHealthStore()
    private let distanceType = HKQuantityType(.distanceWalkingRunning)
    private var session: HKWorkoutSession?
    private var builder: HKLiveWorkoutBuilder?
    private var completion: (@MainActor (Date, Bool) async -> Void)?

    private var healthSaved = false

    func start(workoutID: UUID, save: @escaping @MainActor (RecordedActivity) async throws -> Void,
               confirm: @escaping @MainActor (UUID) async throws -> Void) async {
        guard phase == .ready else { return }
        guard HKHealthStore.isHealthDataAvailable() else {
            warning = "Salute non disponibile."
            return
        }
        phase = .starting
        warning = nil
        meters = 0
        do {
            let workoutType = HKObjectType.workoutType()
            try await store.requestAuthorization(toShare: [workoutType], read: [distanceType])
            guard store.authorizationStatus(for: workoutType) == .sharingAuthorized else {
                warning = "Autorizza la scrittura degli allenamenti in Salute."
                phase = .ready
                return
            }
            let configuration = HKWorkoutConfiguration()
            configuration.activityType = .running
            configuration.locationType = .outdoor
            let session = try HKWorkoutSession(healthStore: store, configuration: configuration)
            let builder = session.associatedWorkoutBuilder()
            self.session = session
            self.builder = builder
            session.delegate = self
            builder.delegate = self
            builder.dataSource = HKLiveWorkoutDataSource(healthStore: store, workoutConfiguration: configuration)
            let activityID = UUID()
            let start = Date()
            session.startActivity(with: start)
            do {
                try await builder.beginCollection(at: start)
                guard self.session === session else { return }
                try await builder.addMetadata([
                    HKMetadataKeySyncIdentifier: activityID.uuidString,
                    HKMetadataKeySyncVersion: NSNumber(value: 1)
                ])
            } catch {
                if self.session === session { abortStart() }
                return
            }
            guard self.session === session else { return }
            completion = { [weak self] end, interrupted in
                await self?.finish(activityID: activityID, workoutID: workoutID, start: start,
                                   end: end, interrupted: interrupted, save: save, confirm: confirm)
            }
            phase = .running(start)
        } catch {
            if phase == .starting { abortStart() }
        }
    }

    private func abortStart() {
        session?.delegate = nil
        session?.end()
        builder?.discardWorkout()
        session = nil
        builder = nil
        warning = "Avvio fallito. Controlla Salute e gli allenamenti già attivi."
        phase = .ready
    }

    func stop() {
        guard case .running = phase else { return }
        phase = .saving
        session?.stopActivity(with: Date())
    }

    private func finish(activityID: UUID, workoutID: UUID, start: Date, end: Date, interrupted: Bool,
                        save: @MainActor (RecordedActivity) async throws -> Void,
                        confirm: @MainActor (UUID) async throws -> Void) async {
        guard let session, let builder else { return }
        phase = .saving
        session.delegate = nil
        builder.delegate = nil
        defer {
            session.end()
            self.session = nil
            self.builder = nil
        }
        var collected = false
        do {
            try await builder.endCollection(at: end)
            collected = true
        } catch {
            warning = "Raccolta incompleta. Verifica le misure."
        }
        if interrupted { warning = "Sessione interrotta. Verifica le misure." }
        updateDistance()
        let seconds = collected ? builder.elapsedTime(at: end) : end.timeIntervalSince(start)
        let result = RecordedActivity(id: activityID, workoutID: workoutID, start: start,
                                      durationSeconds: max(0, Int(seconds)), distanceMeters: meters,
                                      isPartial: interrupted || !collected)
        var saved = false
        do {
            try await save(result)
            saved = true
        } catch {
            // Retain the same activity ID across retries, even if HealthKit succeeds.
        }
        if collected {
            do {
                healthSaved = try await builder.finishWorkout() != nil
                if healthSaved && saved { try await confirm(activityID) }
                if !healthSaved { healthSaveFailed() }
            } catch {
                healthSaveFailed()
            }
        } else {
            builder.discardWorkout()
            healthSaveFailed()
        }
        phase = saved ? .saved(result) : .retry(result)
    }

    private func healthSaveFailed() {
        warning = [warning, "Salvataggio in Salute non confermato."].compactMap { $0 }.joined(separator: " ")
    }

    func retry(_ result: RecordedActivity, save: @MainActor (RecordedActivity) async throws -> Void,
                        confirm: @MainActor (UUID) async throws -> Void) async {
        guard phase == .retry(result) else { return }
        phase = .saving
        do {
            try await save(result)
            if healthSaved {
                do { try await confirm(result.id) }
                catch { healthSaveFailed() }
            }
            phase = .saved(result)
        } catch {
            phase = .retry(result)
        }
    }

    private func updateDistance() {
        if let value = builder?.statistics(for: distanceType)?.sumQuantity()?.doubleValue(for: .meter()),
           value.isFinite, value >= 0 {
            meters = value
        }
    }

    nonisolated func workoutBuilder(_ workoutBuilder: HKLiveWorkoutBuilder, didCollectDataOf types: Set<HKSampleType>) {
        guard types.contains(HKQuantityType(.distanceWalkingRunning)) else { return }
        Task { @MainActor in
            guard builder === workoutBuilder else { return }
            updateDistance()
        }
    }

    nonisolated func workoutBuilderDidCollectEvent(_ workoutBuilder: HKLiveWorkoutBuilder) {}

    nonisolated func workoutSession(_ workoutSession: HKWorkoutSession, didChangeTo toState: HKWorkoutSessionState,
                                    from fromState: HKWorkoutSessionState, date: Date) {
        guard toState == .stopped || toState == .ended else { return }
        terminate(workoutSession, at: date, interrupted: toState == .ended)
    }

    nonisolated func workoutSession(_ workoutSession: HKWorkoutSession, didFailWithError error: any Error) {
        terminate(workoutSession, at: Date(), interrupted: true)
    }

    private nonisolated func terminate(_ source: HKWorkoutSession, at date: Date, interrupted: Bool) {
        Task { @MainActor in
            guard session === source else { return }
            if phase == .starting {
                abortStart()
                return
            }
            let finish = completion
            completion = nil
            await finish?(date, interrupted)
        }
    }
}
#endif
