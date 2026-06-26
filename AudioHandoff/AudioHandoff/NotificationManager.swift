//
//  NotificationManager.swift
//  AudioHandoff
//
//  Created by Umair Momin on 22/06/26.
//

import Foundation
import UserNotifications

@MainActor
final class NotificationManager: NSObject, UNUserNotificationCenterDelegate {

    static let shared = NotificationManager()

    private override init() {
        super.init()
        UNUserNotificationCenter.current().delegate = self
    }

    func requestPermission() {

        UNUserNotificationCenter.current()
            .requestAuthorization(
                options: [.alert, .sound, .badge]
            ) { granted, error in

                if granted {

                    print("✅ Notifications Allowed")
                    Task { @MainActor in
                        NotificationManager.shared.registerCategories()
                    }

                } else {

                    print("❌ Notifications Denied")
                }

                if let error {

                    print(error)
                }
            }
    }

    private func registerCategories() {
        let switchAction = UNNotificationAction(
            identifier: "SWITCH_ACTION",
            title: "Switch",
            options: [.foreground]
        )

        let ignoreAction = UNNotificationAction(
            identifier: "IGNORE_ACTION",
            title: "Ignore",
            options: []
        )

        let category = UNNotificationCategory(
            identifier: "HANDOFF_CATEGORY",
            actions: [switchAction, ignoreAction],
            intentIdentifiers: [],
            options: []
        )

        UNUserNotificationCenter.current().setNotificationCategories([category])
    }

    func showNotification(
        title: String,
        body: String
    ) {

        let content = UNMutableNotificationContent()

        content.title = title
        content.body = body
        content.sound = .default

        if title == "Switch Galaxy Buds?" {
            content.categoryIdentifier = "HANDOFF_CATEGORY"
        }

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil
        )

        UNUserNotificationCenter.current()
            .add(request)
    }

    // Handle user action selection
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let action = response.actionIdentifier
        
        if action == "SWITCH_ACTION" {
            print("🚀 USER ACTION: Switch Buds Triggered")
            Task { @MainActor in
                BluetoothController.shared.connectBuds()
            }
        } else if action == "IGNORE_ACTION" {
            print("🔇 USER ACTION: Ignore Hand-off Selected")
        } else {
            print("🔔 Notification clicked without button action")
        }
        
        completionHandler()
    }
}
