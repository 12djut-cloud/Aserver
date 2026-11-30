import SwiftUI

struct ContentView: View {
    @AppStorage("url") private var url = "http://192.168.0.10:8080"
    @AppStorage("token") private var token = ""
    @State private var running = false
    @State private var lines: [String] = []
    @State private var cmd = ""
    @State private var error = ""
    private let timer = Timer.publish(every: 2, on: .main, in: .common).autoconnect()
    private var api: API { API(base: url, token: token) }

    var body: some View {
        VStack(spacing: 12) {
            TextField("Server-URL", text: $url)
                .textFieldStyle(.roundedBorder)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            SecureField("Token", text: $token).textFieldStyle(.roundedBorder)

            HStack {
                Circle().fill(running ? .green : .red).frame(width: 12, height: 12)
                Text(running ? "Läuft" : "Gestoppt").bold()
                Spacer()
                Button("Start") { send("/start") }.buttonStyle(.borderedProminent).tint(.green).disabled(running)
                Button("Stop") { send("/stop") }.buttonStyle(.borderedProminent).tint(.red).disabled(!running)
            }
            if !error.isEmpty { Text(error).font(.caption).foregroundColor(.orange) }

            ScrollViewReader { proxy in
                ScrollView {
                    Text(lines.joined(separator: "\n"))
                        .font(.system(size: 11, design: .monospaced))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .id("end")
                }
                .padding(8)
                .background(Color.black.opacity(0.5))
                .cornerRadius(8)
                .onChange(of: lines) { _ in proxy.scrollTo("end", anchor: .bottom) }
            }

            HStack {
                TextField("Befehl, z. B. op Name", text: $cmd)
                    .textFieldStyle(.roundedBorder)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                Button("Senden") {
                    let c = cmd; cmd = ""
                    send("/cmd", body: ["cmd": c])
                }.disabled(cmd.isEmpty)
            }
        }
        .padding()
        .onReceive(timer) { _ in Task { await refresh() } }
        .task { await refresh() }
    }

    private func send(_ path: String, body: [String: String]? = nil) {
        Task {
            do { _ = try await api.call(path, method: "POST", body: body ?? [:]); error = "" }
            catch { self.error = "Fehler: \(error.localizedDescription)" }
            await refresh()
        }
    }

    private func refresh() async {
        do {
            let s = try JSONDecoder().decode(StatusDTO.self, from: try await api.call("/status"))
            let l = try JSONDecoder().decode(LogDTO.self, from: try await api.call("/log"))
            running = s.running; lines = l.lines; error = ""
        } catch {
            self.error = "Keine Verbindung / Token falsch"
        }
    }
}
