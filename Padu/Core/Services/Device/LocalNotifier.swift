import UserNotifications

/// Partner notification (Epic 3, 06) shown by the phone itself while Padu is running.
/// Real push notifications (app closed) need Cloud Functions on the Blaze plan.
@MainActor
final class LocalNotifier: NSObject {
    private let center = UNUserNotificationCenter.current()

    override init() {
        super.init()
        center.delegate = self
    }

    /// Asks once. Later calls return the saved answer without showing a prompt.
    func requestPermission() async {
        _ = try? await center.requestAuthorization(options: [.alert, .sound])
    }

    func notify(title: String, body: String, id: String) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        let request = UNNotificationRequest(identifier: id, content: content, trigger: nil)
        center.add(request)
    }
}

extension LocalNotifier: @preconcurrency UNUserNotificationCenterDelegate {
    // Without this, iOS hides notifications while Padu is on screen
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .sound, .list]
    }
}
