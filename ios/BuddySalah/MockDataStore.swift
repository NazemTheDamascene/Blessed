import Foundation

actor MockDataStore {
    private enum Keys {
        static let statusesPrefix = "buddy-salah.demo.statuses."
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func loadDayStatuses(for date: String) throws -> DayStatuses {
        if let data = defaults.data(forKey: Keys.statusesPrefix + date) {
            return try JSONDecoder().decode(DayStatuses.self, from: data)
        }

        let fresh = DayStatuses.empty(for: date)
        try persist(fresh)
        return fresh
    }

    func markPrayer(date: String, prayer: Prayer, timestamp: Date) throws {
        var day = try loadDayStatuses(for: date)
        day.statuses[prayer] = PrayerStatus(prayer: prayer, status: .marked, markedAt: timestamp)
        try persist(day)
    }

    func loadGroups() -> [Group] {
        [
            Group(id: "family-circle", name: "Family Circle", membersCount: 4)
        ]
    }

    func loadBuddyStatuses(groupID: String, date: String) throws -> [BuddyStatus] {
        let day = try loadDayStatuses(for: date)
        let myCompleted = day.statuses.values.filter { $0.status == .marked }.count

        return [
            BuddyStatus(id: "me", displayName: "You", initials: "Y", completedCount: myCompleted, totalCount: Prayer.allCases.count, summary: "Your progress today"),
            BuddyStatus(id: "sara", displayName: "Sara", initials: "S", completedCount: 3, totalCount: Prayer.allCases.count, summary: "Doing well today"),
            BuddyStatus(id: "omar", displayName: "Omar", initials: "O", completedCount: 2, totalCount: Prayer.allCases.count, summary: "Check in before Asr ends"),
            BuddyStatus(id: "layla", displayName: "Layla", initials: "L", completedCount: 4, totalCount: Prayer.allCases.count, summary: "Almost finished"),
        ]
    }

    private func persist(_ statuses: DayStatuses) throws {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(statuses)
        defaults.set(data, forKey: Keys.statusesPrefix + statuses.date)
    }
}
