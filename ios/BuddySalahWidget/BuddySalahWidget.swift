import SwiftUI
import WidgetKit

struct WidgetPrayerRow: Identifiable, Hashable {
    let id = UUID()
    let prayer: Prayer
    let end: Date
    let isMarked: Bool
    let buddiesSummary: String
}

struct BuddySalahEntry: TimelineEntry {
    let date: Date
    let groupID: String
    let rows: [WidgetPrayerRow]
}

struct BuddySalahProvider: TimelineProvider {
    func placeholder(in context: Context) -> BuddySalahEntry {
        BuddySalahEntry(date: .now, groupID: "preview", rows: sampleRows())
    }

    func getSnapshot(in context: Context, completion: @escaping (BuddySalahEntry) -> Void) {
        completion(placeholder(in: context))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<BuddySalahEntry>) -> Void) {
        let entry = BuddySalahEntry(date: .now, groupID: currentGroupID(), rows: sampleRows())
        let nextRefresh = Calendar.current.date(byAdding: .minute, value: 30, to: .now) ?? .now.addingTimeInterval(1800)
        completion(Timeline(entries: [entry], policy: .after(nextRefresh)))
    }
}

struct BuddySalahWidgetView: View {
    let entry: BuddySalahProvider.Entry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(entry.rows.prefix(5)) { row in
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(LocalizedStringKey(row.prayer.localizedKey))
                            .font(.subheadline)
                        Text(row.buddiesSummary)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Button(intent: MarkPrayerIntent(date: DateFormatter.dayKey.string(from: .now), prayer: row.prayer.rawValue, groupID: entry.groupID)) {
                        Image(systemName: row.isMarked ? "checkmark.circle.fill" : "checkmark.circle")
                    }
                }
            }
        }
        .padding(12)
    }
}

struct BuddySalahWidget: Widget {
    let kind: String = "BuddySalahWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: BuddySalahProvider()) { entry in
            BuddySalahWidgetView(entry: entry)
        }
        .configurationDisplayName("Buddy Salah")
        .description("Tick prayers and see your group at a glance.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

private func sampleRows() -> [WidgetPrayerRow] {
    Prayer.allCases.map {
        WidgetPrayerRow(prayer: $0, end: .now, isMarked: false, buddiesSummary: "0/0 done")
    }
}

private func currentGroupID() -> String {
    "default-group"
}
