import Foundation

extension Date {
    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }

    var startOfWeek: Date {
        startOfWeek(weekStartDay: 2) // Monday default
    }

    func startOfWeek(weekStartDay: Int) -> Date {
        let cal = Calendar.current
        var components = cal.dateComponents([.yearForWeekOfYear, .weekOfYear], from: self)
        components.weekday = weekStartDay
        return cal.date(from: components) ?? self
    }

    var endOfWeek: Date {
        Calendar.current.date(byAdding: .day, value: 6, to: startOfWeek) ?? self
    }

    func daysBetween(_ other: Date) -> Int {
        let cal = Calendar.current
        let start = cal.startOfDay(for: self)
        let end = cal.startOfDay(for: other)
        return cal.dateComponents([.day], from: start, to: end).day ?? 0
    }

    var weekdayIndex: Int {
        Calendar.current.component(.weekday, from: self) // 1=Sun, 7=Sat
    }

    var shortDayName: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: self).uppercased()
    }

    var mediumDateString: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: self)
    }

    var fullDayDateString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMMM d"
        return formatter.string(from: self).uppercased()
    }

    func datesOfWeek(weekStartDay: Int = 2) -> [Date] {
        let start = startOfWeek(weekStartDay: weekStartDay)
        return (0..<7).compactMap {
            Calendar.current.date(byAdding: .day, value: $0, to: start)
        }
    }
}
