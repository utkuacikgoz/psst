import UIKit
import UserNotifications

/// Owns the live store so notification callbacks work even before any view appears.
final class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    static let signalCategory = "SIGNAL"
    static let sendBackAction = "SEND_BACK"

    private(set) var store: LiveStore?

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        #if DEBUG
        if let testStore = UITestAPI.storeFromLaunchArguments() {
            store = testStore
            return true
        }
        #endif
        guard let config = AppConfig.live else { return true }
        store = LiveStore(api: APIClient(config: config))
        // The widget's read token moves from the App Group to the shared Keychain (30 Dec 2026).
        WidgetReadToken.migrateIfNeeded()

        let center = UNUserNotificationCenter.current()
        center.delegate = self
        // Face ID or the passcode first, like the widget and Control Center button
        // (requiresAuthentication): nobody can psst back from a locked phone.
        let sendBack = UNNotificationAction(identifier: Self.sendBackAction, title: String(localized: "Psst back"),
                                            options: [.authenticationRequired])
        center.setNotificationCategories([
            UNNotificationCategory(identifier: Self.signalCategory, actions: [sendBack], intentIdentifiers: [])
        ])
        return true
    }

    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        let token = deviceToken.map { String(format: "%02x", $0) }.joined()
        Task { await store?.registerDeviceToken(token) }
    }

    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        // Signals still appear in the app; nothing else to do.
    }

    /// In the foreground on the home list, the full-screen arrival replaces the
    /// banner, but the whisper still plays: iOS plays the push's own sound (your
    /// choice), so silent mode and Focus still apply.
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        let userInfo = notification.request.content.userInfo
        Task { @MainActor in
            // "Kim is in": on home, refreshing shows the welcome instead of a banner.
            if Self.isJoined(userInfo), let store = self.store, store.isHomeVisible {
                completionHandler([.sound])
                await store.refresh()
                return
            }
            guard let store = self.store, let payload = SignalPayload(userInfo: userInfo), store.isHomeVisible else {
                completionHandler([.banner, .list, .sound])
                return
            }
            completionHandler([.sound])
            await store.openedNotification(payload)
        }
    }

    /// The Sunday recap push (weekly-recap function).
    nonisolated static func isRecap(_ userInfo: [AnyHashable: Any]) -> Bool {
        (userInfo["psst"] as? [String: Any])?["recap"] as? Bool == true
    }

    /// Day 5 of an unopened Psst link (3A): the code to share again.
    nonisolated static func inviteReminderCode(_ userInfo: [AnyHashable: Any]) -> String? {
        guard let psst = userInfo["psst"] as? [String: Any], psst["invite_reminder"] as? Bool == true else { return nil }
        return psst["code"] as? String
    }

    /// What the reminded link held (13A): "doodle", "psst" or "code"; nil from older servers.
    nonisolated static func inviteReminderKind(_ userInfo: [AnyHashable: Any]) -> String? {
        guard inviteReminderCode(userInfo) != nil else { return nil }
        return (userInfo["psst"] as? [String: Any])?["kind"] as? String
    }

    /// The streak saver's 8 PM reminder (5A) or the quiet-week Sunday push (11A):
    /// the person whose band it opens.
    nonisolated static func focusedConnection(_ userInfo: [AnyHashable: Any]) -> UUID? {
        guard let psst = userInfo["psst"] as? [String: Any],
              psst["streak_reminder"] as? Bool == true || psst["quiet_week"] as? Bool == true,
              let id = psst["connection_id"] as? String else { return nil }
        return UUID(uuidString: id)
    }

    /// The push the inviter gets when someone accepts (accept-invite function).
    nonisolated static func isJoined(_ userInfo: [AnyHashable: Any]) -> Bool {
        (userInfo["psst"] as? [String: Any])?["joined"] as? Bool == true
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let content = response.notification.request.content
        let userInfo = content.userInfo
        let senderName = content.title
        let action = response.actionIdentifier
        Task { @MainActor in
            defer { completionHandler() }
            if Self.isJoined(userInfo) {
                await self.store?.refresh()
                return
            }
            if Self.isRecap(userInfo) {
                self.store?.showingRecap = true
                return
            }
            if let code = Self.inviteReminderCode(userInfo) {
                self.store?.reshareKind = Self.inviteReminderKind(userInfo)
                self.store?.reshareCode = code
                return
            }
            if let id = Self.focusedConnection(userInfo) {
                guard let store = self.store else { return }
                // Someone home doesn't know yet: fetch the people first.
                if !store.connections.contains(where: { $0.id == id }) { await store.refresh() }
                store.focusConnectionID = id
                return
            }
            guard let store = self.store, let payload = SignalPayload(userInfo: userInfo) else { return }
            switch action {
            case Self.sendBackAction:
                // Runs in the background: ask iOS for time, so a session refresh this
                // reply needs isn't stopped between the server's answer and saving it.
                let time = BackgroundTime(name: "Psst back")
                defer { time.end() }
                if !(await store.sendBack(payload)) {
                    await Self.postSendBackFailure(to: senderName, signal: payload.signal)
                }
            case UNNotificationDefaultActionIdentifier:
                await store.openedNotification(payload)
            default:
                break
            }
        }
    }

    /// A failed background reply must not look sent.
    private static func postSendBackFailure(to name: String, signal: Signal) async {
        let content = UNMutableNotificationContent()
        content.title = String(localized: "Didn't make it")
        content.body = String(localized: "Couldn't send your \(signal.title) to \(name). Open Psst to try again.")
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        try? await UNUserNotificationCenter.current().add(request)
    }
}

/// Background time for work a notification action starts (beginBackgroundTask),
/// ended when it's done or when iOS says time is up.
@MainActor
private final class BackgroundTime {
    private var id = UIBackgroundTaskIdentifier.invalid

    init(name: String) {
        id = UIApplication.shared.beginBackgroundTask(withName: name) { [weak self] in
            // iOS calls this on the main thread.
            MainActor.assumeIsolated { () -> Void in self?.end() }
        }
    }

    func end() {
        guard id != .invalid else { return }
        UIApplication.shared.endBackgroundTask(id)
        id = .invalid
    }
}
