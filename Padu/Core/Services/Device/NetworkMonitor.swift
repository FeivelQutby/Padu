import Network
import Observation

/// Tells the UI whether the phone is online, for the "You're offline" toast (Epic 3, 11).
@MainActor
@Observable
final class NetworkMonitor {
    private(set) var isOnline = true

    private let monitor = NWPathMonitor()

    init() {
        monitor.pathUpdateHandler = { [weak self] path in
            let online = path.status == .satisfied
            Task { @MainActor in
                self?.isOnline = online
            }
        }
        monitor.start(queue: DispatchQueue(label: "Padu.NetworkMonitor"))
    }

    deinit {
        monitor.cancel()
    }
}
