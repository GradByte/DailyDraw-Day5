//
//  DailyDrawApp.swift
//  DailyDraw
//
//  Created by Efe Ertekin on 21.04.2026.
//

import SwiftUI

@main
struct DailyDrawApp: App {
    @StateObject private var notificationManager = NotificationManager()

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environmentObject(notificationManager)
        }
    }
}
