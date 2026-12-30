import SwiftUI

struct PrayerTimesView: View {
    @EnvironmentObject private var prayerManager: PrayerScheduleManager
    @EnvironmentObject private var notificationService: NotificationService
    @EnvironmentObject private var quranService: QuranService
    @EnvironmentObject private var adhkarService: AdhkarService

    @Binding var selectedTab: Int

    private var hijriDateString: String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .islamicUmmAlQura)
        formatter.locale = Locale(identifier: "ar_SA")
        formatter.dateStyle = .full
        return formatter.string(from: Date())
    }

    private var gregorianDateString: String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "ar_SA")
        formatter.dateStyle = .medium
        return formatter.string(from: Date())
    }

    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 { return "صباح الخير والبركة" }
        if hour < 17 { return "طاب يومك بذكر الله" }
        return "مساء السكينة والطمأنينة"
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    nextPrayerHeroCard
                    quickAccessStrip
                    locationAndSyncBar
                    prayerTimesList
                }
                .padding(.vertical)
            }
            .background(AppTheme.groupedBackground)
            .navigationTitle("مواقيت الصلاة")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task {
                            await prayerManager.syncTodayPrayersOnline()
                            await notificationService.rescheduleAllNotifications(using: prayerManager)
                        }
                    } label: {
                        if prayerManager.isSyncingOnline {
                            ProgressView()
                        } else {
                            Image(systemName: "arrow.clockwise")
                        }
                    }
                }
            }
            .refreshable {
                await prayerManager.syncTodayPrayersOnline()
                await notificationService.rescheduleAllNotifications(using: prayerManager)
            }
        }
    }

    private var nextPrayerHeroCard: some View {
        VStack(spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(greetingText)
                        .font(.caption.bold())
                        .foregroundStyle(AppTheme.goldSoft)
                    Text(hijriDateString)
                        .font(.subheadline.bold())
                        .foregroundStyle(.white)
                    Text(gregorianDateString)
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.75))
                }
                Spacer()
                Label(
                    prayerManager.useGPSLocation ? "تلقائي (GPS)" : prayerManager.selectedCity.name,
                    systemImage: "location.fill"
                )
                .font(.caption.bold())
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.white.opacity(0.16))
                .foregroundStyle(.white)
                .clipShape(Capsule())
            }

            Divider().background(Color.white.opacity(0.25))

            if let next = prayerManager.nextPrayer {
                HStack(alignment: .bottom) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("الصلاة القادمة")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.85))
                        Text(next.name.rawValue)
                            .font(.system(size: 34, weight: .bold))
                            .foregroundStyle(.white)
                        Text("موعد الأذان: \(next.formattedTime)")
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.goldSoft)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("المتبقي")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.85))
                        Text(prayerManager.timeRemainingText)
                            .font(.title2.monospacedDigit().bold())
                            .foregroundStyle(.white)
                    }
                }

                ProgressView(value: prayerManager.nextPrayerProgress, total: 1.0)
                    .tint(AppTheme.goldAccent)
            }
        }
        .padding(18)
        .background(AppTheme.headerGradient)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .shadow(color: AppTheme.emeraldPrimary.opacity(0.28), radius: 10, y: 5)
        .padding(.horizontal)
    }

    private var quickAccessStrip: some View {
        HStack(spacing: 10) {
            Button {
                selectedTab = 1
            } label: {
                QuickShortcutCard(
                    icon: "book.closed.fill",
                    title: "المصحف",
                    subtitle: "ص \(quranService.lastReadPage.arabicNumerals)"
                )
            }
            .buttonStyle(.plain)

            Button {
                selectedTab = 2
            } label: {
                QuickShortcutCard(
                    icon: "sparkles",
                    title: "الأذكار",
                    subtitle: String(format: "%.0f%%", adhkarService.overallCompletionPercentage)
                )
            }
            .buttonStyle(.plain)

            Button {
                selectedTab = 3
            } label: {
                QuickShortcutCard(
                    icon: "location.north.circle.fill",
                    title: "القبلة",
                    subtitle: "البوصلة"
                )
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal)
    }

    private var locationAndSyncBar: some View {
        HStack {
            Label(prayerManager.syncSourceLabel, systemImage: "calendar.badge.clock")
                .font(.caption)
                .foregroundStyle(AppTheme.emeraldPrimary)
            Spacer()
        }
        .padding(.horizontal, 20)
    }

    private var prayerTimesList: some View {
        VStack(spacing: 10) {
            ForEach(prayerManager.todayPrayers) { item in
                let isNext = prayerManager.nextPrayer?.id == item.id
                let isNotifOn = notificationService.enabledPrayers.contains(item.name)

                HStack(spacing: 14) {
                    Image(systemName: item.name.iconName)
                        .font(.title3)
                        .foregroundStyle(isNext ? .white : AppTheme.emeraldPrimary)
                        .frame(width: 40, height: 40)
                        .background(isNext ? AppTheme.emeraldPrimary : AppTheme.emeraldPrimary.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 12))

                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 6) {
                            Text(item.name.rawValue)
                                .font(.headline)
                                .foregroundStyle(.primary)
                            if isNext {
                                Text("القادمة")
                                    .font(.caption2.bold())
                                    .padding(.horizontal, 7)
                                    .padding(.vertical, 2)
                                    .background(AppTheme.goldAccent.opacity(0.2))
                                    .foregroundStyle(AppTheme.emeraldDark)
                                    .clipShape(Capsule())
                            }
                        }
                    }

                    Spacer()

                    Text(item.formattedTime)
                        .font(.headline.monospacedDigit())
                        .foregroundStyle(isNext ? AppTheme.emeraldPrimary : .primary)

                    if item.name.isObligatoryPrayer {
                        Button {
                            if isNotifOn {
                                notificationService.enabledPrayers.remove(item.name)
                            } else {
                                notificationService.enabledPrayers.insert(item.name)
                            }
                            Task {
                                await notificationService.rescheduleAllNotifications(using: prayerManager)
                            }
                        } label: {
                            Image(systemName: isNotifOn ? "bell.fill" : "bell.slash")
                                .foregroundStyle(isNotifOn ? AppTheme.goldAccent : .secondary)
                        }
                        .buttonStyle(.borderless)
                    }
                }
                .padding()
                .background(isNext ? AppTheme.emeraldPrimary.opacity(0.08) : AppTheme.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(isNext ? AppTheme.emeraldPrimary.opacity(0.5) : Color.clear, lineWidth: 1.5)
                )
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
        }
        .padding(.horizontal)
    }
}

private struct QuickShortcutCard: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(AppTheme.emeraldPrimary)
            Text(title)
                .font(.caption.bold())
                .foregroundStyle(.primary)
            Text(subtitle)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}
