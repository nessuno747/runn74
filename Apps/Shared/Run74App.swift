import DataStore
import OSLog
import SwiftUI

@main
struct Run74App: App {
    private enum Phase {
        case idle, opening
        case ready(RunStore)
        case failed
    }

    private let logger = Logger(subsystem: "com.run74.personal", category: "Archive")
    @State private var phase: Phase = .idle
    @State private var attempt = 0

    var body: some Scene {
        WindowGroup {
            archiveView.task(id: attempt) {
                guard case .idle = phase else { return }
                phase = .opening
                do {
                    let store = try await RunStore.open()
                    phase = .ready(store)
                    logger.info("Local archive ready")
                } catch {
                    phase = .failed
                    logger.error("Local archive initialization failed: \(String(describing: type(of: error)), privacy: .public)")
                }
            }
        }
    }

    private var archiveView: some View {
        VStack(spacing: 12) {
            Text("Run74").font(.title.bold())
            switch phase {
            case .idle, .opening:
                ProgressView("Apertura archivio…")
            case .ready:
                Label("Archivio locale pronto", systemImage: "checkmark.circle")
            case .failed:
                Text("Impossibile aprire l’archivio locale.")
                Button("Riprova") {
                    phase = .idle
                    attempt += 1
                }
            }
        }
        .multilineTextAlignment(.center)
        .padding()
    }
}
