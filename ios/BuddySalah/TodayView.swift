import SwiftUI

struct TodayView: View {
    @EnvironmentObject private var state: AppState

    var body: some View {
        NavigationStack {
            List {
                if let currentGroup = state.groups.first(where: { $0.id == state.selectedGroupID }) {
                    Section("My Group") {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(currentGroup.name)
                                .font(.headline)
                            Text("\(currentGroup.membersCount) trusted members")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }

                        ForEach(state.buddyStatuses) { buddy in
                            HStack(spacing: 12) {
                                ZStack {
                                    Circle()
                                        .fill(Color.accentColor.opacity(0.15))
                                        .frame(width: 34, height: 34)
                                    Text(buddy.initials)
                                        .font(.caption.weight(.semibold))
                                }

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(buddy.displayName)
                                    Text("\(buddy.completedCount)/\(buddy.totalCount) prayers done • \(buddy.summary)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .padding(.vertical, 2)
                        }
                    }
                }

                Section("Today") {
                    ForEach(Prayer.allCases, id: \.rawValue) { prayer in
                        row(for: prayer)
                    }
                }
            }
            .overlay {
                if state.isSyncing {
                    ProgressView()
                }
            }
            .navigationTitle(Text("Buddy Salah"))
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
                    .foregroundStyle(status?.status == .marked ? .green : .accentColor)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text("Mark"))
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    TodayView()
        .environmentObject(AppState())
}
