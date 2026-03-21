import AppIntents

struct MarkPrayerIntent: AppIntent {
    static var title: LocalizedStringResource = "Mark Prayer"

    @Parameter(title: "Date") var date: String
    @Parameter(title: "Prayer") var prayer: String
    @Parameter(title: "Group ID") var groupID: String

    static var parameterSummary: some ParameterSummary {
        Summary("Mark \(\.$prayer) on \(\.$date) in group \(\.$groupID)")
    }

    func perform() async throws -> some IntentResult {
        guard let prayerValue = Prayer(rawValue: prayer) else {
            return .result()
        }

        try await APIClient.shared.mark(date: date, prayer: prayerValue)
        return .result()
    }
}
