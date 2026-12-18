import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            WiFiRemoteView()
                .tabItem { Label("Wi-Fi Lab", systemImage: "wifi") }
            AboutView()
                .tabItem { Label("About", systemImage: "info.circle") }
        }
        .tint(.cyan)
    }
}

struct AboutView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("HAIDER FLIPPER") {
                    Text("Native iPhone network-control lab.")
                    Text("Discovery is passive. Actual control requires a documented API supported by the target device.")
                }
                Section("Hardware limits") {
                    Text("iPhone has no built-in infrared transmitter. Sub-GHz, 125 kHz RFID, iButton and GPIO require external hardware.")
                    Text("This app does not emulate Apple devices or collect data from nearby devices without consent.")
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.black)
            .navigationTitle("About")
        }
    }
}
