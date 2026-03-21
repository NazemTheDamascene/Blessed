import Foundation

@MainActor
final class APIClient {
    static let shared = APIClient()

    private let store: MockDataStore

    private init(store: MockDataStore = MockDataStore()) {
        self.store = store
    }

    func fetchDay(date: String) async throws -> DayStatuses {
        try await store.loadDayStatuses(for: date)
    }

    func mark(date: String, prayer: Prayer, timestamp: Date = .now) async throws {
        try await store.markPrayer(date: date, prayer: prayer, timestamp: timestamp)
    }

    func fetchGroups() async throws -> [Group] {
        try await store.loadGroups()
    }

    func fetchBuddyStatuses(groupID: String, date: String) async throws -> [BuddyStatus] {
        try await store.loadBuddyStatuses(groupID: groupID, date: date)
    }
}
