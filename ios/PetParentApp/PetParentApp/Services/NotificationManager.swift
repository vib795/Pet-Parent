import Foundation
import UserNotifications
import SwiftUI

@MainActor
class NotificationManager: NSObject, ObservableObject {
    @Published var isAuthorized = false
    @Published var authorizationStatus: UNAuthorizationStatus = .notDetermined

    static let shared = NotificationManager()

    override init() {
        super.init()
        UNUserNotificationCenter.current().delegate = self
        checkAuthorizationStatus()
    }

    func checkAuthorizationStatus() {
        Task {
            let settings = await UNUserNotificationCenter.current().notificationSettings()
            await MainActor.run {
                self.authorizationStatus = settings.authorizationStatus
                self.isAuthorized = settings.authorizationStatus == .authorized
            }
        }
    }

    func requestAuthorization() async -> Bool {
        do {
            let granted = try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound, .badge])
            await MainActor.run {
                self.isAuthorized = granted
                self.authorizationStatus = granted ? .authorized : .denied
            }
            return granted
        } catch {
            print("Error requesting notification authorization: \(error)")
            return false
        }
    }

    // MARK: - Schedule Reminder Notification
    func scheduleReminderNotification(for reminder: Reminder) async throws {
        guard isAuthorized else {
            throw NotificationError.notAuthorized
        }

        let content = UNMutableNotificationContent()
        content.title = reminder.type.rawValue
        content.body = reminder.title
        content.sound = .default
        content.badge = 1
        content.categoryIdentifier = "REMINDER_CATEGORY"
        content.userInfo = [
            "reminderId": reminder.id.uuidString,
            "type": "reminder"
        ]

        if let notes = reminder.notes {
            content.subtitle = notes
        }

        // Schedule notification
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month, .day, .hour, .minute],
                                                 from: reminder.dueDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

        let identifier = "reminder-\(reminder.id.uuidString)"
        let request = UNNotificationRequest(identifier: identifier,
                                           content: content,
                                           trigger: trigger)

        try await UNUserNotificationCenter.current().add(request)

        // Update reminder with notification identifier
        // Note: In real app, you'd update via SwiftData context
        print("Scheduled notification for reminder: \(reminder.title)")
    }

    func cancelReminderNotification(identifier: String) async {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: [identifier])
    }

    // MARK: - Schedule Recall Alert
    func scheduleRecallAlert(for recall: RecallItem) async throws {
        guard isAuthorized else {
            throw NotificationError.notAuthorized
        }

        let content = UNMutableNotificationContent()
        content.title = "⚠️ Pet Food Recall Alert"
        content.body = "A recall has been issued for \(recall.brandName). Tap to view details."
        content.sound = .defaultCritical
        content.badge = 1
        content.categoryIdentifier = "RECALL_CATEGORY"
        content.userInfo = [
            "recallId": recall.id.uuidString,
            "type": "recall"
        ]

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let identifier = "recall-\(recall.id.uuidString)"
        let request = UNNotificationRequest(identifier: identifier,
                                           content: content,
                                           trigger: trigger)

        try await UNUserNotificationCenter.current().add(request)
    }

    // MARK: - Schedule Lost Pet Alert
    func scheduleLostPetAlert(petName: String, location: String, postId: UUID) async throws {
        guard isAuthorized else {
            throw NotificationError.notAuthorized
        }

        let content = UNMutableNotificationContent()
        content.title = "🔔 Lost Pet Alert Nearby"
        content.body = "\(petName) was last seen near \(location)"
        content.sound = .default
        content.badge = 1
        content.categoryIdentifier = "LOST_PET_CATEGORY"
        content.userInfo = [
            "postId": postId.uuidString,
            "type": "lostPet"
        ]

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let identifier = "lostpet-\(postId.uuidString)"
        let request = UNNotificationRequest(identifier: identifier,
                                           content: content,
                                           trigger: trigger)

        try await UNUserNotificationCenter.current().add(request)
    }

    // MARK: - Badge Management
    func updateBadgeCount(_ count: Int) {
        UNUserNotificationCenter.current().setBadgeCount(count)
    }

    func clearBadge() {
        updateBadgeCount(0)
    }

    // MARK: - Clear All Notifications
    func clearAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
    }
}

// MARK: - UNUserNotificationCenterDelegate
extension NotificationManager: UNUserNotificationCenterDelegate {
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        // Show notification even when app is in foreground
        completionHandler([.banner, .sound, .badge])
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let userInfo = response.notification.request.content.userInfo

        // Handle notification tap
        Task { @MainActor in
            if let type = userInfo["type"] as? String {
                switch type {
                case "reminder":
                    if let reminderIdString = userInfo["reminderId"] as? String,
                       let reminderId = UUID(uuidString: reminderIdString) {
                        // Navigate to reminder detail
                        NotificationCenter.default.post(
                            name: .didTapReminderNotification,
                            object: nil,
                            userInfo: ["reminderId": reminderId]
                        )
                    }
                case "recall":
                    if let recallIdString = userInfo["recallId"] as? String,
                       let recallId = UUID(uuidString: recallIdString) {
                        // Navigate to recall detail
                        NotificationCenter.default.post(
                            name: .didTapRecallNotification,
                            object: nil,
                            userInfo: ["recallId": recallId]
                        )
                    }
                case "lostPet":
                    if let postIdString = userInfo["postId"] as? String,
                       let postId = UUID(uuidString: postIdString) {
                        // Navigate to lost pet post
                        NotificationCenter.default.post(
                            name: .didTapLostPetNotification,
                            object: nil,
                            userInfo: ["postId": postId]
                        )
                    }
                default:
                    break
                }
            }
        }

        completionHandler()
    }
}

// MARK: - Errors
enum NotificationError: LocalizedError {
    case notAuthorized
    case schedulingFailed

    var errorDescription: String? {
        switch self {
        case .notAuthorized:
            return "Notification permissions not granted"
        case .schedulingFailed:
            return "Failed to schedule notification"
        }
    }
}

// MARK: - Notification Names
extension Notification.Name {
    static let didTapReminderNotification = Notification.Name("didTapReminderNotification")
    static let didTapRecallNotification = Notification.Name("didTapRecallNotification")
    static let didTapLostPetNotification = Notification.Name("didTapLostPetNotification")
}
