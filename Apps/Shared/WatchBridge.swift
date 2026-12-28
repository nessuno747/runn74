import DataStore
import Foundation
import Observation
import WatchConnectivity

@MainActor
@Observable
final class WatchBridge: NSObject, WCSessionDelegate {
    private(set) var snapshot: RunSnapshot?
    private(set) var issue: String?

    private let store: RunStore
    @ObservationIgnored private var activating = false
    @ObservationIgnored private var pending: Task<Void, Never>?

    #if os(iOS)
    private let phone = true
    #else
    private let phone = false
    #endif

    private let localOnly: Bool

    init(store: RunStore, localOnly: Bool) {
        self.localOnly = localOnly
        self.store = store
        super.init()
    }

    func start() {
        if !localOnly && WCSession.isSupported() {
            WCSession.default.delegate = self
        }
        Task { await refresh() }
    }

    // MainActor alone allows another refresh to interleave at each store call.
    func refresh() async {
        let previous = pending
        let work = Task {
            await previous?.value
            await synchronize()
        }
        pending = work
        await work.value
    }

    private func synchronize() async {
        issue = nil
        do {
            if !localOnly { try await exchangeContext() }
        } catch {
            issue = "Sincronizzazione non riuscita. Riprova riaprendo l’app."
        }

        // Local workouts must remain accessible while the companion is unavailable.
        do {
            snapshot = try await store.snapshot()
        } catch {
            issue = "Impossibile aggiornare i dati locali."
        }
    }

    private func exchangeContext() async throws {
        guard WCSession.isSupported() else {
            issue = "Collegamento tra dispositivi non supportato."
            return
        }
        let session = WCSession.default
        guard session.activationState == .activated else {
            if session.activationState == .notActivated && !activating {
                activating = true
                session.activate()
            }
            issue = "Collegamento in attivazione. I dati restano sul dispositivo."
            return
        }

        // Reconcile the latest durable context even when a previous launch ended
        // before its delegate callback finished saving the incoming revision.
        let context = session.receivedApplicationContext
        if !context.isEmpty {
            do {
                guard let data = context["payload"] as? Data else { throw ExchangeError.invalidMessage }
                try await store.receive(data, phone: phone)
            } catch {
                // A stale or incompatible inbound context must not starve the outgoing result.
                issue = "Dati ricevuti non applicati. Verifica le versioni di Run74 sui due dispositivi."
            }
        }

        guard let data = try await store.outbound(phone: phone),
              session.activationState == .activated else { return }
        #if os(iOS)
        guard session.isPaired, session.isWatchAppInstalled else {
            issue = "Controlla l’abbinamento e l’installazione di Run74 su Apple Watch."
            return
        }
        #else
        guard session.isCompanionAppInstalled else {
            issue = "Installa Run74 sull’iPhone abbinato."
            return
        }
        #endif

        // An identical context is already queued or delivered. Reachability is
        // only required for interactive messages, not for background delivery.
        guard session.applicationContext["payload"] as? Data != data else { return }
        try session.updateApplicationContext(["payload": data])
    }

    nonisolated func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState,
                             error: (any Error)?) {
        let active = activationState == .activated && error == nil
        Task { @MainActor in
            activating = false
            if active {
                await refresh()
            } else {
                issue = "Collegamento non disponibile. Riprova riaprendo l’app."
            }
        }
    }

    nonisolated func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        Task { await refresh() }
    }

    #if os(iOS)
    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {
        Task { @MainActor in issue = "Cambio di Apple Watch in corso." }
    }

    nonisolated func sessionDidDeactivate(_ session: WCSession) {
        Task { @MainActor in
            activating = false
            await refresh()
        }
    }

    nonisolated func sessionWatchStateDidChange(_ session: WCSession) {
        Task { await refresh() }
    }
    #else
    nonisolated func sessionCompanionAppInstalledDidChange(_ session: WCSession) {
        Task { await refresh() }
    }
    #endif
}
