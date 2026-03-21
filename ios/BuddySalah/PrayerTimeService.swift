import Foundation

final class PrayerTimeService {
    struct DayTimes {
        let items: [Prayer: PrayerWindow]
    }

    private let calendar: Calendar

    init(calendar: Calendar = .current) {
        self.calendar = calendar
    }

    func compute(for date: Date, timeZone: TimeZone, alertLeadMinutes: Int = 30) -> DayTimes {
        var localCalendar = calendar
        localCalendar.timeZone = timeZone

        func makeDate(hour: Int, minute: Int) -> Date {
            localCalendar.date(bySettingHour: hour, minute: minute, second: 0, of: date) ?? date
        }

        let starts: [Prayer: Date] = [
            .fajr: makeDate(hour: 5, minute: 0),
            .dhuhr: makeDate(hour: 12, minute: 0),
            .asr: makeDate(hour: 15, minute: 30),
            .maghrib: makeDate(hour: 18, minute: 0),
            .isha: makeDate(hour: 19, minute: 15)
        ]

        let ends: [Prayer: Date] = [
            .fajr: starts[.dhuhr] ?? date,
            .dhuhr: starts[.asr] ?? date,
            .asr: starts[.maghrib] ?? date,
            .maghrib: starts[.isha] ?? date,
            .isha: makeDate(hour: 23, minute: 59)
        ]

        let windows = Dictionary(uniqueKeysWithValues: Prayer.allCases.map { prayer in
            let end = ends[prayer] ?? date
            let alertBoundary = localCalendar.date(byAdding: .minute, value: -alertLeadMinutes, to: end) ?? end
            return (
                prayer,
                PrayerWindow(
                    prayer: prayer,
                    start: starts[prayer] ?? date,
                    end: end,
                    alertBoundary: alertBoundary
                )
            )
        })

        return DayTimes(items: windows)
    }
}
