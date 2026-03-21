import Foundation

final class APIClient {
    static let shared = APIClient()

    private let baseURL = URL(string: "https://api.example.com")!
    private let session: URLSession
    private let decoder = JSONDecoder()
    private let encoder = JSONEncoder()

    private init(session: URLSession = .shared) {
        self.session = session
        decoder.dateDecodingStrategy = .iso8601
        encoder.dateEncodingStrategy = .iso8601
    }

    func fetchDay(date: String) async throws -> DayStatuses {
        let url = baseURL.appending(path: "day").appending(path: date)
        let (data, _) = try await session.data(from: url)
        return try decoder.decode(DayStatuses.self, from: data)
    }

    func mark(date: String, prayer: Prayer, timestamp: Date = .now) async throws {
        let url = baseURL.appending(path: "mark")
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try encoder.encode(MarkPrayerRequest(date: date, prayer: prayer.rawValue, timestamp: timestamp))
        _ = try await session.data(for: request)
    }

    func fetchGroups() async throws -> [Group] {
        let url = baseURL.appending(path: "groups")
        let (data, _) = try await session.data(from: url)
        return try decoder.decode([Group].self, from: data)
    }
}

private struct MarkPrayerRequest: Encodable {
    let date: String
    let prayer: String
    let timestamp: Date
}
