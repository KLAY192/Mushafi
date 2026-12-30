import SwiftUI

struct MainTabView: View {
    @State private var selectedTab: Int = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            PrayerTimesView(selectedTab: $selectedTab)
                .tabItem {
                    Label("الصلوات", systemImage: "clock.fill")
                }
                .tag(0)

            QuranHomeView()
                .tabItem {
                    Label("المصحف", systemImage: "book.closed.fill")
                }
                .tag(1)

            AdhkarListView()
                .tabItem {
                    Label("الأذكار", systemImage: "sparkles")
                }
                .tag(2)

            QiblaView()
                .tabItem {
                    Label("القبلة", systemImage: "location.north.circle.fill")
                }
                .tag(3)

            SettingsView()
                .tabItem {
                    Label("الإعدادات", systemImage: "gearshape.fill")
                }
                .tag(4)
        }
        .tint(AppTheme.emeraldPrimary)
    }
}
