//
//  DataStructureDoToAlarmApp.swift
//  DataStructureToDoAlarm
//
//  Created by 육도연 on 4/23/26.
//
import SwiftUI
import SwiftData
import UserNotifications

final class AppNotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        // 앱이 foreground일 때도 알림센터/배너 표시
        return [.banner, .sound, .badge, .list]
    }
}

@main
struct TimeGravityApp: App {
    @State private var notificationDelegate = AppNotificationDelegate()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .onAppear {
                    UNUserNotificationCenter.current().delegate = notificationDelegate
                }
        }
        .modelContainer(for: [TaskItem.self, Category.self])
    }
}
