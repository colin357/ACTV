import XCTest
@testable import ACTV

final class DateUtilitiesTests: XCTestCase {

    func testWeekStartDate() {
        // Test that weekStartDate returns Monday at 00:00:00
        let calendar = Calendar.current

        // Create a date in the middle of a week (e.g., Wednesday)
        var components = DateComponents()
        components.year = 2024
        components.month = 1
        components.day = 10 // Wednesday, Jan 10, 2024
        components.hour = 15
        components.minute = 30

        let wednesday = calendar.date(from: components)!
        let weekStart = DateUtilities.weekStartDate(for: wednesday)

        // Week start should be Monday, Jan 8, 2024 at 00:00:00
        let weekStartComponents = calendar.dateComponents([.year, .month, .day, .hour, .minute, .second, .weekday], from: weekStart)

        XCTAssertEqual(weekStartComponents.year, 2024)
        XCTAssertEqual(weekStartComponents.month, 1)
        XCTAssertEqual(weekStartComponents.day, 8) // Monday
        XCTAssertEqual(weekStartComponents.hour, 0)
        XCTAssertEqual(weekStartComponents.minute, 0)
        XCTAssertEqual(weekStartComponents.second, 0)
        XCTAssertEqual(weekStartComponents.weekday, 2) // Monday is weekday 2
    }

    func testWeekStartDateForMonday() {
        // Test that a Monday returns itself at 00:00:00
        let calendar = Calendar.current

        var components = DateComponents()
        components.year = 2024
        components.month = 1
        components.day = 8 // Monday
        components.hour = 10

        let monday = calendar.date(from: components)!
        let weekStart = DateUtilities.weekStartDate(for: monday)

        let weekStartComponents = calendar.dateComponents([.year, .month, .day, .hour], from: weekStart)

        XCTAssertEqual(weekStartComponents.year, 2024)
        XCTAssertEqual(weekStartComponents.month, 1)
        XCTAssertEqual(weekStartComponents.day, 8)
        XCTAssertEqual(weekStartComponents.hour, 0)
    }

    func testIsInCurrentWeek() {
        let now = Date()
        let weekRange = DateUtilities.currentWeekRange()

        // Current date should be in current week
        XCTAssertTrue(DateUtilities.isInCurrentWeek(now))

        // Date 7 days ago should not be in current week (likely)
        let lastWeek = Calendar.current.date(byAdding: .day, value: -7, to: now)!
        XCTAssertFalse(DateUtilities.isInCurrentWeek(lastWeek))

        // Test week boundaries
        XCTAssertTrue(DateUtilities.isInCurrentWeek(weekRange.start))
        XCTAssertTrue(DateUtilities.isInCurrentWeek(weekRange.end))
    }

    func testUniqueDays() {
        let calendar = Calendar.current

        // Create dates on different days
        let day1 = calendar.date(from: DateComponents(year: 2024, month: 1, day: 1, hour: 10))!
        let day1Later = calendar.date(from: DateComponents(year: 2024, month: 1, day: 1, hour: 15))!
        let day2 = calendar.date(from: DateComponents(year: 2024, month: 1, day: 2, hour: 10))!
        let day3 = calendar.date(from: DateComponents(year: 2024, month: 1, day: 3, hour: 10))!

        let dates = [day1, day1Later, day2, day3]
        let uniqueDays = DateUtilities.uniqueDays(from: dates)

        // Should count 3 unique days (day1 and day1Later are same day)
        XCTAssertEqual(uniqueDays, 3)
    }

    func testRelativeDate() {
        let calendar = Calendar.current

        // Today
        let today = Date()
        XCTAssertEqual(DateUtilities.relativeDate(today), "Today")

        // Yesterday
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!
        XCTAssertEqual(DateUtilities.relativeDate(yesterday), "Yesterday")

        // This week (if not today/yesterday)
        let twoDaysAgo = calendar.date(byAdding: .day, value: -2, to: today)!
        if DateUtilities.isInCurrentWeek(twoDaysAgo) {
            let result = DateUtilities.relativeDate(twoDaysAgo)
            // Should return day name like "Monday", "Tuesday", etc.
            XCTAssertTrue(["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"].contains(result))
        }
    }
}
