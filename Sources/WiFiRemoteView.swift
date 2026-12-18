import SwiftUI

struct WiFiRemoteView: View {
    @StateObject private var discovery = BonjourDiscovery()
    @State private var host = ""
    @State private var port = "80"
    @State private var path = "/"
    @State private var method = "GET"
    @State private var response = "No request sent."
    @State private var isSending = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 7) {
                        Text("NETWORK CONTROL LAB")
                            .font(.caption.bold()).tracking(2).foregroundStyle(.cyan)
                        Text("Find devices on your Wi-Fi")
                            .font(.title2.bold())
                        Text("Discovery is passive. Commands require a supported device API.")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                    panel {
                        HStack {
                            Text("Discovered services").font(.headline)
                            Spacer()
                            Text(discovery.status).font(.caption).foregroundStyle(.secondary)
                        }
                        if discovery.services.isEmpty {
                            Text("No services found. Make sure both devices use the same Wi-Fi.")
                                .font(.footnote).foregroundStyle(.secondary)
                        } else {
                            ForEach(discovery.services) { service in
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(service.name).foregroundStyle(.white)
                                    Text("\(service.type) • \(service.domain)")
                                        .font(.caption2).foregroundStyle(.secondary)
                                }
                                .padding(.vertical, 5)
                            }
                        }
                        Button(discovery.isScanning ? "Stop scan" : "Scan local network") {
                            discovery.isScanning ? discovery.stop() : discovery.start()
                        }
                        .buttonStyle(.borderedProminent).tint(.cyan)
                    }
                    panel {
                        Text("Manual device connection").font(.headline)
                        TextField("IP or hostname, e.g. 192.168.1.20", text: $host)
                            .textInputAutocapitalization(.never).autocorrectionDisabled()
                            .textFieldStyle(.roundedBorder)
                        HStack {
                            TextField("Port", text: $port).keyboardType(.numberPad).textFieldStyle(.roundedBorder).frame(width: 100)
                            TextField("API path, e.g. /", text: $path)
                                .textInputAutocapitalization(.never).autocorrectionDisabled().textFieldStyle(.roundedBorder)
                        }
                        Picker("Method", selection: $method) {
                            Text("GET").tag("GET")
                            Text("POST").tag("POST")
                        }
                        .pickerStyle(.segmented)
                        Button {
                            Task { await sendTestRequest() }
                        } label: {
                            HStack {
                                if isSending { ProgressView().tint(.black) }
                                Text(isSending ? "Testing…" : "Send test request").bold()
                            }
                            .frame(maxWidth: .infinity).padding(5)
                        }
                        .buttonStyle(.borderedProminent).tint(.cyan)
                        .disabled(isSending || host.trimmingCharacters(in: .whitespaces).isEmpty)
                        Text("Only sends the request you configure. It does not guess power or volume commands.")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                    panel {
                        Text("Response").font(.headline)
                        Text(response).font(.system(.footnote, design: .monospaced))
                            .textSelection(.enabled).frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding()
            }
            .background(Color.black.ignoresSafeArea())
            .navigationTitle("HAIDER FLIPPER")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(discovery.isScanning ? "Stop" : "Scan") {
                        discovery.isScanning ? discovery.stop() : discovery.start()
                    }
                }
            }
            .onDisappear { discovery.stop() }
        }
    }

    private func panel<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 11, content: content)
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 16))
    }

    @MainActor
    private func sendTestRequest() async {
        guard let portNumber = Int(port), (1...65535).contains(portNumber) else {
            response = "Invalid port. Enter a number from 1 to 65535."
            return
        }
        let cleanHost = host.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanPath = path.hasPrefix("/") ? path : "/" + path
        guard let url = URL(string: "http://\(cleanHost):\(portNumber)\(cleanPath)") else {
            response = "Invalid host or URL."
            return
        }
        isSending = true
        defer { isSending = false }
        var request = URLRequest(url: url, timeoutInterval: 8)
        request.httpMethod = method
        do {
            let (data, result) = try await URLSession.shared.data(for: request)
            let code = (result as? HTTPURLResponse)?.statusCode ?? -1
            let body = String(data: data.prefix(3000), encoding: .utf8) ?? "[Non-text response]"
            response = "HTTP \(code)\n\(body)"
        } catch {
            response = "Request failed: \(error.localizedDescription)\nCheck local-network permission, host, port and API path."
        }
    }
}
