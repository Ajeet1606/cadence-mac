import Foundation
import UserNotifications

final class NotificationManager: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationManager()

    static let categoryID = "CADENCE_RENEWAL_REMINDER"
    static let actionViewDetails = "VIEW_DETAILS"
    static let actionSnooze = "SNOOZE_1D"
    static let actionDismiss = "DISMISS"

    weak var store: SubscriptionStore?

    private var canUseUserNotifications: Bool {
        Bundle.main.bundleURL.pathExtension == "app" && Bundle.main.bundleIdentifier != nil
    }

    private override init() {
        super.init()
    }

    func configure() {
        guard canUseUserNotifications else { return }
        let center = UNUserNotificationCenter.current()
        center.delegate = self

        let dismiss = UNNotificationAction(identifier: Self.actionDismiss, title: "Dismiss", options: [])
        let snooze = UNNotificationAction(identifier: Self.actionSnooze, title: "Snooze", options: [])
        let viewDetails = UNNotificationAction(identifier: Self.actionViewDetails, title: "View details", options: [.foreground])

        let category = UNNotificationCategory(
            identifier: Self.categoryID,
            actions: [viewDetails, snooze, dismiss],
            intentIdentifiers: [],
            options: []
        )
        center.setNotificationCategories([category])
        center.requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }

    func rescheduleAll(subscriptions: [Subscription], settings: AppSettings) {
        guard canUseUserNotifications else { return }
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()

        guard settings.notificationsEnabled else { return }

        let cal = Calendar.current
        let now = Date()

        for sub in subscriptions where sub.status == .active {
            for leadDays in sub.reminderDays {
                guard let fireDay = cal.date(byAdding: .day, value: -leadDays, to: sub.nextRenewalDate) else { continue }
                var comps = cal.dateComponents([.year, .month, .day], from: fireDay)
                comps.hour = 9
                comps.minute = 0

                guard let fireDate = cal.date(from: comps), fireDate > now else { continue }

                let content = UNMutableNotificationContent()
                content.categoryIdentifier = Self.categoryID
                content.sound = .default
                content.userInfo = ["subscriptionID": sub.id.uuidString]

                let price = sub.currency.format(sub.amount)
                if leadDays == 0 {
                    content.title = "\(sub.name) renews today"
                    content.body = "Your subscription of \(price) is scheduled to renew today."
                } else if leadDays == 1 {
                    content.title = "\(sub.name) renews tomorrow"
                    content.body = "Your \(sub.name) subscription of \(price) is scheduled for renewal tomorrow."
                } else {
                    content.title = "\(sub.name) renewal approaching"
                    content.body = "Your \(sub.name) subscription of \(price) renews in \(leadDays) days."
                }

                let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
                let request = UNNotificationRequest(
                    identifier: "cadence-\(sub.id.uuidString)-\(leadDays)d",
                    content: content,
                    trigger: trigger
                )
                center.add(request)
            }
        }
    }

    func sendTestNotification(for subscription: Subscription?) -> Bool {
        guard canUseUserNotifications else { return false }
        let center = UNUserNotificationCenter.current()
        let content = UNMutableNotificationContent()
        content.categoryIdentifier = Self.categoryID
        content.sound = .default

        if let sub = subscription {
            content.title = "\(sub.name) renewal approaching"
            content.body = "Your \(sub.name) subscription of \(sub.currency.format(sub.amount)) \(sub.statusBadgeLabel().lowercased())."
            content.userInfo = ["subscriptionID": sub.id.uuidString]
        } else {
            content.title = "Cadence reminders active"
            content.body = "You'll receive calm alerts before your subscriptions renew."
        }

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(identifier: "cadence-test-\(UUID().uuidString)", content: content, trigger: trigger)
        center.add(request)
        return true
    }

    // MARK: - UNUserNotificationCenterDelegate

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound])
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let userInfo = response.notification.request.content.userInfo
        let idString = userInfo["subscriptionID"] as? String
        let subID = idString.flatMap(UUID.init(uuidString:))

        Task { @MainActor [weak self] in
            guard let store = self?.store, let subID else { return }
            switch response.actionIdentifier {
            case Self.actionSnooze:
                store.snoozeSubscription(id: subID, days: 1)
            case Self.actionViewDetails, UNNotificationDefaultActionIdentifier:
                store.openSubscriptionDetail(id: subID)
            default:
                break
            }
        }
        completionHandler()
    }
}
