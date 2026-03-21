import Foundation

enum Prayer: String, CaseIterable, Codable {
    case fajr
    case dhuhr
    case asr
    case maghrib
    case isha

    var localizedKey: String {
        switch self {
        case .fajr: return "Fajr"
        case .dhuhr: return "Dhuhr"
        case .asr: return "Asr"
        case .maghrib: return "Maghrib"
        case .isha: return "Isha"
        }
    }
}

struct PrayerStatus: Codable, Identifiable, Hashable {
    var id: String { prayer.rawValue }
    let prayer: Prayer
    var status: Status
    var markedAt: Date?

    enum Status: String, Codable {
        case unmarked
        case marked
    }
}

struct DayStatuses: Codable, Hashable {
    let date: String
    var statuses: [Prayer: PrayerStatus]

    static func empty(for date: String) -> DayStatuses {
        DayStatuses(date: date, statuses: Dictionary(uniqueKeysWithValues: Prayer.allCases.map {
            ($0, PrayerStatus(prayer: $0, status: .unmarked, markedAt: nil))
        }))
    }
}

struct Group: Identifiable, Codable, Hashable {
    let id: String
    var name: String
    var membersCount: Int
}

struct UserProfile: Codable, Hashable {
    let id: String
    var displayName: String
    var locale: String
    var timeZoneIdentifier: String
    var maxGroups: Int
}

struct PrayerWindow: Codable, Hashable {
    let prayer: Prayer
    let start: Date
    let end: Date
    let alertBoundary: Date
}

struct BuddyStatus: Identifiable, Codable, Hashable {
    let id: String
    var displayName: String
    var initials: String
    var completedCount: Int
    var totalCount: Int
    var summary: String
}
