import Foundation
import Combine
import UserNotifications

@MainActor
final class NotificationManager: ObservableObject {
    @Published var isAuthorized = false
    @Published var reminderDate = Date()
    @Published var remindersEnabled = false

    private let center = UNUserNotificationCenter.current()

    init() {
        Task {
            await refreshAuthorizationStatus()
        }
    }

    func refreshAuthorizationStatus() async {
        let settings = await center.notificationSettings()
        isAuthorized = settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional
    }

    func requestPermissionIfNeeded() async {
        guard !isAuthorized else { return }
        do {
            isAuthorized = try await center.requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            isAuthorized = false
        }
    }

    func updateReminder(enabled: Bool) async {
        remindersEnabled = enabled
        guard enabled else {
            center.removePendingNotificationRequests(withIdentifiers: ["daily-draw-reminder"])
            return
        }

        await requestPermissionIfNeeded()
        guard isAuthorized else {
            remindersEnabled = false
            return
        }

        let components = Calendar.current.dateComponents([.hour, .minute], from: reminderDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let content = UNMutableNotificationContent()
        content.title = "DailyDraw Reminder"
        content.body = "Take a minute to sketch today."
        content.sound = .default

        let request = UNNotificationRequest(identifier: "daily-draw-reminder", content: content, trigger: trigger)
        try? await center.add(request)
    }
}
