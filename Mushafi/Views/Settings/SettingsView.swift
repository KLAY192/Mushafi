import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var notificationService: NotificationService
    @EnvironmentObject private var prayerManager: PrayerScheduleManager

    @State private var testSentBanner = false

    var body: some View {
        NavigationStack {
            Form {
                notificationSoundSection
                notificationTipsAndTestSection
                prayerSettingsSection
                aboutSection
            }
            .navigationTitle("الإعدادات والإشعارات")
            .onChange(of: notificationService.soundMode) { _, _ in reschedule() }
            .onChange(of: notificationService.selectedSheikh) { _, _ in reschedule() }
            .onChange(of: notificationService.includeTipsInNotifications) { _, _ in reschedule() }
            .onChange(of: notificationService.adhkarRemindersEnabled) { _, _ in reschedule() }
        }
    }

    private var notificationSoundSection: some View {
        Section {
            if !notificationService.isAuthorized {
                Button {
                    Task {
                        let granted = await notificationService.requestPermission()
                        if granted {
                            await notificationService.rescheduleAllNotifications(using: prayerManager)
                        }
                    }
                } label: {
                    Label("تفعيل إذن الإشعارات", systemImage: "bell.badge.fill")
                        .foregroundStyle(AppTheme.emeraldPrimary)
                }
            }

            Picker("نوع صوت الإشعار", selection: $notificationService.soundMode) {
                ForEach(NotificationSoundMode.allCases) { mode in
                    Text(mode.rawValue).tag(mode)
                }
            }

            if notificationService.soundMode == .sheikhAdhan {
                Picker("صوت الشيخ المؤذن", selection: $notificationService.selectedSheikh) {
                    ForEach(SheikhAdhanVoice.allCases) { sheikh in
                        VStack(alignment: .leading) {
                            Text(sheikh.rawValue)
                            Text(sheikh.shortDescription)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .tag(sheikh)
                    }
                }
            }

            Button {
                notificationService.togglePreviewSound()
            } label: {
                Label(
                    notificationService.isPreviewPlaying ? "إيقاف التجربة" : "تجربة الصوت المختار",
                    systemImage: notificationService.isPreviewPlaying ? "stop.circle.fill" : "speaker.wave.2.fill"
                )
            }
        } header: {
            Text("صوت إشعارات الصلاة")
        } footer: {
            Text("يمكنك اختيار صوت أذان شيخ أو صوت إشعار النظام العادي عند دخول وقت الصلاة.")
        }
    }

    private var notificationTipsAndTestSection: some View {
        Section {
            Toggle("إضافة نصيحة إيمانية في الإشعارات", isOn: $notificationService.includeTipsInNotifications)
            Toggle("تذكير أذكار الصباح والمساء", isOn: $notificationService.adhkarRemindersEnabled)

            Button {
                Task {
                    await notificationService.sendTestNotificationNow()
                    testSentBanner = true
                }
            } label: {
                Label("إرسال إشعار تجريبي الآن (خلال ٣ ثوانٍ)", systemImage: "paperplane.fill")
                    .foregroundStyle(AppTheme.emeraldPrimary)
            }

            if testSentBanner {
                Text("تم إرسال الإشعار التجريبي بنجاح مع نصيحة والصوت المختار.")
                    .font(.caption)
                    .foregroundStyle(.green)
            }
        } header: {
            Text("النصائح والتذكيرات")
        }
    }

    private var prayerSettingsSection: some View {
        Section("مواقيت الصلاة والموقع") {
            Toggle("استخدام الموقع التلقائي (GPS)", isOn: $prayerManager.useGPSLocation)

            if !prayerManager.useGPSLocation {
                Picker("المدينة", selection: $prayerManager.selectedCity) {
                    ForEach(CityPreset.presets) { city in
                        Text(city.name).tag(city)
                    }
                }
            }

            Picker("طريقة الحساب", selection: $prayerManager.calculationMethod) {
                ForEach(CalculationMethod.allCases) { method in
                    Text(method.rawValue).tag(method)
                }
            }
        }
    }

    private var aboutSection: some View {
        Section("عن تطبيق مصحفي") {
            LabeledContent("المصحف", value: "مصحف المدينة (٦٠٤ صفحات)")
            LabeledContent("التحديث", value: "تحديث يومي تلقائي للمواقيت")
            LabeledContent("اللغة", value: "Swift / SwiftUI لنظام iOS")
        }
    }

    private func reschedule() {
        Task {
            await notificationService.rescheduleAllNotifications(using: prayerManager)
        }
    }
}
