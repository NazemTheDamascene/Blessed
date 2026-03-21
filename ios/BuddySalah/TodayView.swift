import SwiftUI

struct TodayView: View {
    @EnvironmentObject private var state: AppState

    var body: some View {
        NavigationStack {
            List {
                ForEach(Prayer.allCases, id: \.rawValue) { prayer in
                    row(for: prayer)
                }
            }
            .overlay {
                if state.isSyncing {
                    ProgressView()
                }
            }
            .navigationTitle(Text("Today"))
            .task {
                await state.bootstrap()
            }
            .refreshable {
                await state.refreshToday()
            }
        }
    }

    @ViewBuilder
    private func row(for prayer: Prayer) -> some View {
        let window = state.prayerWindows[prayer]
        let status = state.todayStatuses.statuses[prayer]

        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(LocalizedStringKey(prayer.localizedKey))
                    .font(.headline)

                if let end = window?.end {
                    Text(String(format: NSLocalizedString("Ends %@", comment: "Prayer end time"), DateFormatter.prayerTime.string(from: end)))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            Button {
                Task {
                    await state.mark(prayer)
                }
            } label: {
                Image(systemName: status?.status == .marked ? "checkmark.circle.fill" : "checkmark.circle")
                    .imageScale(.large)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text("Mark"))
        }
        .padding(.vertical, 4)
    }
}
