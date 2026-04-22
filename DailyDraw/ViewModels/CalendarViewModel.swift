import Foundation
import Combine
import UIKit

@MainActor
final class CalendarViewModel: ObservableObject {
    @Published var displayedMonth: Date = Date()
    @Published private(set) var availableDates: Set<Date> = []
    @Published private(set) var streakCount: Int = 0
    @Published private(set) var thumbnails: [String: UIImage] = [:]

    private let store: DrawingStore
    private let calendar: Calendar

    init(store: DrawingStore = .shared, calendar: Calendar = .current) {
        self.store = store
        self.calendar = calendar
    }

    func refresh() async {
        let allDates = await store.allDates().map { calendar.startOfDay(for: $0) }
        availableDates = Set(allDates)
        streakCount = StreakTracker.currentStreak(from: allDates, calendar: calendar)

        var loadedThumbnails: [String: UIImage] = [:]
        for date in allDates {
            if let image = await store.thumbnail(for: date) {
                loadedThumbnails[date.isoDateKey] = image
            }
        }
        thumbnails = loadedThumbnails
    }

    func monthGridDays() -> [Date] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: displayedMonth),
              let firstWeek = calendar.dateInterval(of: .weekOfMonth, for: monthInterval.start),
              let lastWeekAnchor = calendar.date(byAdding: .day, value: -1, to: monthInterval.end),
              let lastWeek = calendar.dateInterval(of: .weekOfMonth, for: lastWeekAnchor)
        else {
            return []
        }

        var days: [Date] = []
        var cursor = firstWeek.start

        while cursor < lastWeek.end {
            days.append(cursor)
            guard let next = calendar.date(byAdding: .day, value: 1, to: cursor) else { break }
            cursor = next
        }

        return days
    }

    func isInDisplayedMonth(_ date: Date) -> Bool {
        calendar.isDate(date, equalTo: displayedMonth, toGranularity: .month)
    }

    func hasDrawing(on date: Date) -> Bool {
        availableDates.contains(calendar.startOfDay(for: date))
    }

    func thumbnail(for date: Date) -> UIImage? {
        thumbnails[calendar.startOfDay(for: date).isoDateKey]
    }

    func goToPreviousMonth() {
        displayedMonth = calendar.date(byAdding: .month, value: -1, to: displayedMonth) ?? displayedMonth
    }

    func goToNextMonth() {
        displayedMonth = calendar.date(byAdding: .month, value: 1, to: displayedMonth) ?? displayedMonth
    }
}
