import DataStore
import RunningCore
import SwiftUI

struct PhoneView: View {
    let store: RunStore
    let bridge: WatchBridge
    @State private var minutes = 10
    @State private var start = Date()
    @State private var saving = false
    @State private var saveFailed = false

    var body: some View {
        NavigationStack {
            Form {
                if let state = bridge.snapshot {
                    if let workout = state.workout {
                        Section("Prossima corsa") {
                            Label("Corsa · \(workout.durationSeconds / 60) min", systemImage: "figure.run")
                                .font(.title2.bold())
                            Text(workout.start.formatted(date: .abbreviated, time: .shortened))
                            Label(state.ready ? "Pronto sul Watch" : "In attesa del Watch",
                                  systemImage: state.ready ? "checkmark.circle.fill" : "clock")
                                .foregroundStyle(state.ready ? Color.green : Color.secondary)
                        }
                    } else {
                        Section {
                            DatePicker("Partenza", selection: $start)
                            Stepper("Durata · \(minutes) min", value: $minutes, in: 1...360)
                            Button(action: schedule) {
                                Label("Salva e invia al Watch", systemImage: "applewatch")
                                    .font(.headline)
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.borderedProminent)
                            .disabled(saving)
                        } header: {
                            Text("Nuova corsa")
                        } footer: {
                            Text("Puoi programmare una corsa alla volta. Avviala dal Watch anche senza iPhone.")
                        }
                    }
                    if let result = state.latest {
                        Section("Ultima corsa") {
                            Text(result.start.formatted(date: .abbreviated, time: .shortened))
                            Summary(activity: result)
                        }
                    }
                } else if bridge.issue == nil {
                    ProgressView()
                }
                if let issue = bridge.issue {
                    Section {
                        Text(issue)
                        Button("Riprova") { Task { await bridge.refresh() } }
                    }
                }
            }
            .navigationTitle("Run74")
            .refreshable { await bridge.refresh() }
            .alert("Corsa non salvata", isPresented: $saveFailed) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Controlla la seduta in corso e riprova.")
            }
        }
    }

    private func schedule() {
        guard !saving else { return }
        saving = true
        let workout = ScheduledWorkout(id: UUID(), start: start, durationSeconds: minutes * 60)
        Task {
            defer { saving = false }
            do { try await store.schedule(workout) }
            catch { saveFailed = true }
            await bridge.refresh()
        }
    }
}
