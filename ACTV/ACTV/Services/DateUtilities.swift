import Foundation

enum DateUtilities {

    /// Returns the Monday 00:00:00 of the week containing the given date
    /// This is the normalized weekStartDate used for weekly leaderboards
    static func weekStartDate(for date: Date = Date()) -> Date {
        let calendar = Calendar.current
        var components = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)
        components.weekday = 2 // Monday
        components.hour = 0
        components.minute = 0
        components.second = 0
        return calendar.date(from: components) ?? date
    }

    /// Returns the date range for the current week (Monday 00:00 to Sunday 23:59:59)
    static func currentWeekRange() -> (start: Date, end: Date) {
        let start = weekStartDate()
        let calendar = Calendar.current
        let end = calendar.date(byAdding: .day, value: 7, to: start)!.addingTimeInterval(-1)
        return (start, end)
    }

    /// Checks if a date is in the current week
    static func isInCurrentWeek(_ date: Date) -> Bool {
        let range = currentWeekRange()
        return date >= range.start && date <= range.end
    }

    /// Returns all unique dates (normalized to 00:00:00) from a list of dates
    static func uniqueDays(from dates: [Date]) -> Int {
        let calendar = Calendar.current
        let uniqueDays = Set(dates.map { calendar.startOfDay(for: $0) })
        return uniqueDays.count
    }

    /// Format date for display
    static func formatDate(_ date: Date, style: DateFormatter.Style = .medium) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = style
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }

    /// Format time for display
    static func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .none
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }

    /// Returns relative date string (Today, Yesterday, etc.)
    static func relativeDate(_ date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) {
            return "Today"
        } else if calendar.isDateInYesterday(date) {
            return "Yesterday"
        } else if isInCurrentWeek(date) {
            let formatter = DateFormatter()
            formatter.dateFormat = "EEEE" // Day name
            return formatter.string(from: date)
        } else {
            return formatDate(date, style: .short)
        }
    }
}
