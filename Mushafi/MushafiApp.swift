import SwiftUI
import UserNotifications
import BackgroundTasks

@main
struct MushafiApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    @StateObject private var quranService = QuranService()
    @StateObject private var adhkarService = AdhkarService()
    @StateObject private var prayerManager = PrayerScheduleManager()
    @StateObject private var qiblaService = LocationQiblaService()
    @StateObject private var notificationService = NotificationService()

    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(quranService)
                .environmentObject(adhkarService)
                .environmentObject(prayerManager)
                .environmentObject(qiblaService)
                .environmentObject(notificationService)
                .environment(\.layoutDirection, .rightToLeft)
                .tint(AppTheme.emeraldPrimary)
                .task {
                    qiblaService.requestPermissionAndStart()
                    if let coord = qiblaService.userCoordinate {
                        prayerManager.updateGPSCoordinates(latitude: coord.latitude, longitude: coord.longitude)
                    }
                    await notificationService.rescheduleAllNotifications(using: prayerManager)
                }
                .onChange(of: scenePhase) { _, newPhase in
                    if newPhase == .active {
                        adhkarService.loadAndCheckDailyReset()
                        prayerManager.refreshTodayPrayers()
                        Task {
                            await notificationService.rescheduleAllNotifications(using: prayerManager)
                        }
                    } else if newPhase == .background {
                        AppDelegate.scheduleDailyRefreshTask()
                    }
                }
        }
    }
}

final class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    static let refreshTaskID = "com.mushafi.dailyPrayerRefresh"

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        UNUserNotificationCenter.current().delegate = self

        BGTaskScheduler.shared.register(forTaskWithIdentifier: Self.refreshTaskID, using: nil) { task in
            guard let refreshTask = task as? BGAppRefreshTask else { return }
            Self.handleDailyRefresh(task: refreshTask)
        }

        return true
    }

    static func scheduleDailyRefreshTask() {
        let request = BGAppRefreshTaskRequest(identifier: refreshTaskID)
        // Schedule for next day early morning (1:00 AM)
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date()
        let nextRun = Calendar.current.date(bySettingHour: 1, minute: 0, second: 0, of: tomorrow)
        request.earliestBeginDate = nextRun
        try? BGTaskScheduler.shared.submit(request)
    }

    private static func handleDailyRefresh(task: BGAppRefreshTask) {
        scheduleDailyRefreshTask()
        Task { @MainActor in
            let prayerManager = PrayerScheduleManager()
            let notificationService = NotificationService()
            await notificationService.rescheduleAllNotifications(using: prayerManager)
            task.setTaskCompleted(success: true)
        }
    }

    // Show banner + play sound even when app is in foreground
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .sound, .list]
    }
}
