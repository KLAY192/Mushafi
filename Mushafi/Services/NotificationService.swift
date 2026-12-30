import Foundation
import UserNotifications
import AVFoundation
import Combine

@MainActor
final class NotificationService: ObservableObject {
    @Published var isAuthorized: Bool = false

    @Published var soundMode: NotificationSoundMode {
        didSet {
            UserDefaults.standard.set(soundMode.rawValue, forKey: Keys.soundMode)
        }
    }

    @Published var selectedSheikh: SheikhAdhanVoice {
        didSet {
            UserDefaults.standard.set(selectedSheikh.rawValue, forKey: Keys.selectedSheikh)
        }
    }

    @Published var includeTipsInNotifications: Bool {
        didSet {
            UserDefaults.standard.set(includeTipsInNotifications, forKey: Keys.includeTips)
        }
    }

    @Published var enabledPrayers: Set<PrayerName> {
        didSet {
            let raw = enabledPrayers.map(\.rawValue)
            UserDefaults.standard.set(raw, forKey: Keys.enabledPrayers)
        }
    }

    @Published var adhkarRemindersEnabled: Bool {
        didSet {
            UserDefaults.standard.set(adhkarRemindersEnabled, forKey: Keys.adhkarReminders)
        }
    }

    @Published var isPreviewPlaying: Bool = false

    private var audioPlayer: AVAudioPlayer?

    private enum Keys {
        static let soundMode = "notif_sound_mode"
        static let selectedSheikh = "notif_selected_sheikh"
        static let includeTips = "notif_include_tips"
        static let enabledPrayers = "notif_enabled_prayers"
        static let adhkarReminders = "notif_adhkar_reminders"
    }

    init() {
        if let rawMode = UserDefaults.standard.string(forKey: Keys.soundMode),
           let mode = NotificationSoundMode(rawValue: rawMode) {
            self.soundMode = mode
        } else {
            self.soundMode = .sheikhAdhan
        }

        if let rawSheikh = UserDefaults.standard.string(forKey: Keys.selectedSheikh),
           let sheikh = SheikhAdhanVoice(rawValue: rawSheikh) {
            self.selectedSheikh = sheikh
        } else {
            self.selectedSheikh = .alafasy
        }

        if UserDefaults.standard.object(forKey: Keys.includeTips) != nil {
            self.includeTipsInNotifications = UserDefaults.standard.bool(forKey: Keys.includeTips)
        } else {
            self.includeTipsInNotifications = true
        }

        if let rawArray = UserDefaults.standard.stringArray(forKey: Keys.enabledPrayers) {
            self.enabledPrayers = Set(rawArray.compactMap(PrayerName.init(rawValue:)))
        } else {
            self.enabledPrayers = Set(PrayerName.allCases.filter(\.isObligatoryPrayer))
        }

        if UserDefaults.standard.object(forKey: Keys.adhkarReminders) != nil {
            self.adhkarRemindersEnabled = UserDefaults.standard.bool(forKey: Keys.adhkarReminders)
        } else {
            self.adhkarRemindersEnabled = true
        }

        Task {
            await refreshAuthorizationStatus()
        }
    }

    func refreshAuthorizationStatus() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        isAuthorized = settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional
    }

    func requestPermission() async -> Bool {
        do {
            let granted = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
            await refreshAuthorizationStatus()
            return granted
        } catch {
            return false
        }
    }

    private func currentNotificationSound() -> UNNotificationSound? {
        switch soundMode {
        case .sheikhAdhan:
            return UNNotificationSound(named: UNNotificationSoundName(rawValue: selectedSheikh.fileName))
        case .standard:
            return .default
        case .silent:
            return nil
        }
    }

    /// Schedules daily prayer notifications for the next 7 days + daily Adhkar reminders with rotating Islamic tips.
    func rescheduleAllNotifications(using prayerManager: PrayerScheduleManager) async {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()

        await refreshAuthorizationStatus()
        guard isAuthorized else { return }

        let calendar = Calendar.current
        let now = Date()
        let sound = currentNotificationSound()
        var tipIndex = calendar.ordinality(of: .day, in: .year, for: now) ?? 0

        for dayOffset in 0..<7 {
            guard let targetDay = calendar.date(byAdding: .day, value: dayOffset, to: now) else { continue }
            let dayPrayers = prayerManager.prayers(for: targetDay)

            for item in dayPrayers where enabledPrayers.contains(item.name) && item.time > now {
                let content = UNMutableNotificationContent()
                content.title = "حان الآن موعد صلاة \(item.name.rawValue)"
                if includeTipsInNotifications {
                    let tip = IslamicTipsCatalog.tip(forIndex: tipIndex)
                    content.body = "حي على الصلاة • \(tip)"
                    tipIndex += 1
                } else {
                    content.body = "حي على الصلاة، حي على الفلاح."
                }
                content.sound = sound

                let comps = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: item.time)
                let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
                let identifier = "prayer_\(item.name.rawValue)_\(dayOffset)"
                let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
                try? await center.add(request)
            }
        }

        if adhkarRemindersEnabled {
            scheduleAdhkarReminder(
                id: "adhkar_morning",
                title: "أذكار الصباح",
                hour: 6,
                minute: 30,
                tipIndex: tipIndex + 1
            )
            scheduleAdhkarReminder(
                id: "adhkar_evening",
                title: "أذكار المساء",
                hour: 16,
                minute: 30,
                tipIndex: tipIndex + 2
            )
        }
    }

    private func scheduleAdhkarReminder(id: String, title: String, hour: Int, minute: Int, tipIndex: Int) {
        let content = UNMutableNotificationContent()
        content.title = "تذكير: \(title)"
        if includeTipsInNotifications {
            content.body = "ابدأ ذكرك وتابع نسبة إنجازك اليومية • \(IslamicTipsCatalog.tip(forIndex: tipIndex))"
        } else {
            content.body = "لا تنسَ وردك اليومي من الأذكار."
        }
        // Adhkar reminders use standard chime even if Adhan is selected for prayers
        content.sound = soundMode == .silent ? nil : .default

        var comps = DateComponents()
        comps.hour = hour
        comps.minute = minute
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    /// Sends an immediate test notification (in 3 seconds) so the user can verify the sound and tip.
    func sendTestNotificationNow() async {
        if !isAuthorized {
            _ = await requestPermission()
        }
        let content = UNMutableNotificationContent()
        content.title = soundMode == .sheikhAdhan ? "تجربة إشعار الأذان (\(selectedSheikh.rawValue))" : "تجربة إشعار مصحفي"
        let tip = IslamicTipsCatalog.tip(forIndex: Int.random(in: 0..<IslamicTipsCatalog.tips.count))
        content.body = includeTipsInNotifications ? tip : "تم تفعيل الإشعارات بنجاح."
        content.sound = currentNotificationSound()

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 3, repeats: false)
        let request = UNNotificationRequest(identifier: "test_notification_\(UUID().uuidString)", content: content, trigger: trigger)
        try? await UNUserNotificationCenter.current().add(request)
    }

    func togglePreviewSound() {
        if isPreviewPlaying {
            audioPlayer?.stop()
            isPreviewPlaying = false
            return
        }

        guard soundMode == .sheikhAdhan else {
            AudioServicesPlaySystemSound(1007)
            return
        }

        let nameWithoutExt = (selectedSheikh.fileName as NSString).deletingPathExtension
        let ext = (selectedSheikh.fileName as NSString).pathExtension
        guard let url = Bundle.main.url(forResource: nameWithoutExt, withExtension: ext) else {
            AudioServicesPlaySystemSound(1007)
            return
        }

        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.play()
            isPreviewPlaying = true
        } catch {
            isPreviewPlaying = false
        }
    }
}
