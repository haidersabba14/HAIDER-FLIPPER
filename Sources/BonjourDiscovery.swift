import Foundation
import Network

struct DiscoveredService: Identifiable, Hashable {
    let id: String
    let name: String
    let type: String
    let domain: String
}

@MainActor
final class BonjourDiscovery: ObservableObject {
    @Published private(set) var services: [DiscoveredService] = []
    @Published private(set) var isScanning = false
    @Published var status = "Ready"
    private let types = ["_http._tcp", "_https._tcp", "_googlecast._tcp", "_airplay._tcp", "_raop._tcp", "_androidtvremote2._tcp"]
    private var browsers: [NWBrowser] = []
    private var found = Set<DiscoveredService>()

    func start() {
        stop()
        found.removeAll()
        services = []
        isScanning = true
        status = "Searching local network…"
        for type in types {
            let browser = NWBrowser(for: .bonjour(type: type, domain: nil), using: .tcp)
            browser.stateUpdateHandler = { [weak self] state in
                Task { @MainActor in
                    guard let self else { return }
                    if case .failed(let error) = state {
                        self.status = "Some scans unavailable: \(error.localizedDescription)"
                    }
                }
            }
            browser.browseResultsChangedHandler = { [weak self] results, _ in
                Task { @MainActor in
                    guard let self else { return }
                    for result in results {
                        guard case let .service(name, serviceType, domain, _) = result.endpoint else { continue }
                        let item = DiscoveredService(id: "\(name).\(serviceType).\(domain)", name: name, type: serviceType, domain: domain)
                        self.found.insert(item)
                    }
                    self.services = self.found.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
                    self.status = self.services.isEmpty ? "Scanning… no advertised services found yet." : "\(self.services.count) service(s) found"
                }
            }
            browser.start(queue: .main)
            browsers.append(browser)
        }
    }

    func stop() {
        browsers.forEach { $0.cancel() }
        browsers.removeAll()
        isScanning = false
    }
}
