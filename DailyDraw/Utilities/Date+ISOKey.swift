import Foundation

extension Date {
    nonisolated var isoDateKey: String {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: self)
        return Date.isoFormatter.string(from: startOfDay)
    }

    private static let isoFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = .current
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
}
