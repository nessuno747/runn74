import DataStore
import OSLog
import RunningCore
import SwiftUI

@main
struct Run74App: App {
    private enum Phase {
        case idle, opening, ready(RunStore, WatchBridge), failed
    }

    private let logger = Logger(subsystem: "com.run74.personal", category: "Archive")
    @State private var phase: Phase = .idle
    @State private var attempt = 0
    @Environment(\.scenePhase) private var scene

    var body: some Scene {
        WindowGroup {
            content.task(id: attempt) {
                guard case .idle = phase else { return }
                phase = .opening
                do {
                    var testDirectory: URL?
                    #if DEBUG && targetEnvironment(simulator) && os(iOS)
                    if let token = ProcessInfo.processInfo.environment["RUN74_UI_ARCHIVE"],
                       let id = UUID(uuidString: token) {
                        testDirectory = FileManager.default.temporaryDirectory.appending(path: id.uuidString)
                    }
                    #endif
                    let store = try await RunStore.open(at: testDirectory)
                    let bridge = WatchBridge(store: store, localOnly: testDirectory != nil)
                    phase = .ready(store, bridge)
                    bridge.start()
                    logger.info("Local archive ready")
                } catch {
                    phase = .failed
                    logger.error("Local archive initialization failed: \(String(describing: type(of: error)), privacy: .public)")
                }
            }
            .onChange(of: scene) {
                if scene == .active, case let .ready(_, bridge) = phase {
                    Task { await bridge.refresh() }
                }
            }
        }
    }

    @ViewBuilder private var content: some View {
        switch phase {
        case .idle, .opening:
            ProgressView("Apertura archivio…")
        case let .ready(store, bridge):
            #if os(iOS)
            PhoneView(store: store, bridge: bridge)
            #else
            WatchHome(store: store, bridge: bridge)
            #endif
        case .failed:
            VStack {
                Text("Impossibile aprire l’archivio locale.")
                Button("Riprova") {
                    phase = .idle
                    attempt += 1
                }
            }
            .multilineTextAlignment(.center)
            .padding()
        }
    }
}

struct Summary: View {
    let activity: RecordedActivity

    var body: some View {
        let seconds = activity.durationSeconds
        if activity.isPartial { Text("Registrazione parziale").foregroundStyle(.orange) }
        LabeledContent("Durata", value: String(format: "%d:%02d:%02d", seconds / 3600, seconds / 60 % 60, seconds % 60))
        if activity.distanceMeters > 0 {
            LabeledContent("Distanza", value: (activity.distanceMeters / 1000).formatted(.number.precision(.fractionLength(2))) + " km")
        } else {
            Text("Distanza non rilevata")
        }
        #if os(iOS)
        if let pace = activity.averageSecondsPerKilometer, pace < 86400 {
            let rounded = Int(pace.rounded())
            LabeledContent("Passo medio", value: String(format: "%d:%02d min/km", rounded / 60, rounded % 60))
        }
        #endif
    }
}

#if os(watchOS)
private struct WatchHome: View {
    let store: RunStore
    let bridge: WatchBridge
    @State private var selected: ScheduledWorkout?

    var body: some View {
        NavigationStack {
            List {
                if let state = bridge.snapshot {
                    if let workout = state.workout {
                        Text(workout.start.formatted(date: .abbreviated, time: .shortened))
                        Button { selected = workout } label: {
                            Label("Corsa · \(workout.durationSeconds / 60) min", systemImage: "figure.run")
                        }
                        .tint(.green)
                    } else if state.latest == nil {
                        Text("Crea una corsa su iPhone.")
                    }
                    if state.healthUnconfirmed {
                        Text("Salvataggio in Salute non confermato per una o più corse.")
                            .font(.footnote).foregroundStyle(.orange)
                    }
                    if let result = state.latest {
                        Section("Ultima corsa") {
                            Summary(activity: result)
                            Text(state.pending ? "In attesa di iPhone" : "Ricevuta su iPhone")
                                .font(.footnote)
                        }
                    }
                } else if bridge.issue == nil {
                    ProgressView()
                }
                if let issue = bridge.issue {
                    Text(issue)
                    Button("Riprova") { Task { await bridge.refresh() } }
                }
            }
            .navigationTitle("Run74")
            .navigationDestination(isPresented: Binding(
                get: { selected != nil },
                set: { if !$0 { selected = nil } }
            )) {
                if let selected {
                    WatchRunView(workout: selected) { activity in
                        try await store.finish(activity, awaitingHealth: true)
                        await bridge.refresh()
                    } confirmHealth: { id in
                        try await store.confirmHealthWrite(id: id)
                        await bridge.refresh()
                    }
                }
            }
        }
    }
}
#endif
