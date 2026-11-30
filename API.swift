import Foundation

struct StatusDTO: Decodable { let running: Bool }
struct LogDTO: Decodable { let lines: [String] }

struct API {
    var base: String
    var token: String

    func call(_ path: String, method: String = "GET", body: [String: String]? = nil) async throws -> Data {
        guard let url = URL(string: base + path) else { throw URLError(.badURL) }
        var r = URLRequest(url: url)
        r.httpMethod = method
        r.timeoutInterval = 8
        r.setValue(token, forHTTPHeaderField: "X-Token")
        if let b = body {
            r.httpBody = try JSONSerialization.data(withJSONObject: b)
            r.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        let (d, resp) = try await URLSession.shared.data(for: r)
        if let h = resp as? HTTPURLResponse, h.statusCode == 401 { throw URLError(.userAuthenticationRequired) }
        return d
    }
}
