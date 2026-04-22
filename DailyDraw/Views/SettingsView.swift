import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var notificationManager: NotificationManager

    var body: some View {
        Form {
            Section("Daily Reminder") {
                Toggle("Enable reminder", isOn: Binding(
                    get: { notificationManager.remindersEnabled },
                    set: { enabled in
                        Task { await notificationManager.updateReminder(enabled: enabled) }
                    }
                ))

                DatePicker(
                    "Time",
                    selection: $notificationManager.reminderDate,
                    displayedComponents: .hourAndMinute
                )
                .disabled(!notificationManager.remindersEnabled)
                .onChange(of: notificationManager.reminderDate) { _, _ in
                    guard notificationManager.remindersEnabled else { return }
                    Task { await notificationManager.updateReminder(enabled: true) }
                }
            }
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await notificationManager.refreshAuthorizationStatus()
        }
    }
}
