import Foundation
import Combine

@MainActor
final class AppState: ObservableObject {
    @Published var profile = UserProfile(
        id: "demo-user",
        displayName: "Demo User",
        locale: Locale.current.language.languageCode?.identifier ?? "en",
        timeZoneIdentifier: TimeZone.current.identifier,
        maxGroups: 5
    )
    @Published var groups: [Group] = []
    @Published var selectedGroupID: String?
    @Published var todayStatuses: DayStatuses = .empty(for: DateFormatter.dayKey.string(from: .now))
    @Published var prayerWindows: [Prayer: PrayerWindow] = [:]
    @Published var buddyStatuses: [BuddyStatus] = []
    @Published var isSyncing = false

    func bootstrap() async {
        prayerWindows = PrayerTimeService().compute(for: .now, timeZone: .current).items
        await loadGroups()
        await refreshToday()
    }

    func loadGroups() async {
        do {
            groups = try await APIClient.shared.fetchGroups()
            selectedGroupID = selectedGroupID ?? groups.first?.id
        } catch {
            groups = []
            selectedGroupID = nil
        }
    }

    func refreshToday() async {
        isSyncing = true
        defer { isSyncing = false }

        let date = DateFormatter.dayKey.string(from: .now)
        do {
            todayStatuses = try await APIClient.shared.fetchDay(date: date)
            if let selectedGroupID {
                buddyStatuses = try await APIClient.shared.fetchBuddyStatuses(groupID: selectedGroupID, date: date)
            }
        } catch {
            todayStatuses = .empty(for: date)
            buddyStatuses = []
        }
    }

    func mark(_ prayer: Prayer) async {
        let date = DateFormatter.dayKey.string(from: .now)
        do {
            try await APIClient.shared.mark(date: date, prayer: prayer)
            await refreshToday()
        } catch {
            return
        }
    }
}

extension DateFormatter {
    static let dayKey: DateFormatter = {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    static let prayerTime: DateFormatter = {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter
    }()
}
