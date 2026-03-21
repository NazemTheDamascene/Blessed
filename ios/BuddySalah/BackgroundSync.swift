import Foundation
#if canImport(WidgetKit)
import WidgetKit
#endif

protocol SharedCacheWriting {
    func write(dayStatuses: DayStatuses) throws
}

struct SharedCacheWriter: SharedCacheWriting {
    let appGroupID: String
    let fileName: String = "widget-cache.json"

    func write(dayStatuses: DayStatuses) throws {
        guard let containerURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupID) else {
            return
        }

        let data = try JSONEncoder().encode(dayStatuses)
        try data.write(to: containerURL.appendingPathComponent(fileName), options: .atomic)
    }
}

@MainActor
final class BackgroundSyncCoordinator {
    private let cacheWriter: SharedCacheWriting

    init(cacheWriter: SharedCacheWriting) {
        self.cacheWriter = cacheWriter
    }

    func syncMinimalUpdates() async {
        let date = DateFormatter.dayKey.string(from: .now)

        do {
            let statuses = try await APIClient.shared.fetchDay(date: date)
            try cacheWriter.write(dayStatuses: statuses)
            #if canImport(WidgetKit)
            WidgetCenter.shared.reloadAllTimelines()
            #endif
        } catch {
            return
        }
    }
}
