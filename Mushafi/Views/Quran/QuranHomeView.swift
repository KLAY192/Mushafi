import SwiftUI

struct QuranHomeView: View {
    @EnvironmentObject private var quranService: QuranService

    @State private var selectedSection: QuranSection = .surahs
    @State private var searchText: String = ""
    @State private var activePage: Int?
    @State private var showReader = false

    enum QuranSection: String, CaseIterable, Identifiable {
        case surahs = "السور"
        case juz = "الأجزاء"
        case bookmarks = "المفضلة"

        var id: String { rawValue }
    }

    private var filteredSurahs: [SurahInfo] {
        guard !searchText.isEmpty else { return SurahCatalog.allSurahs }
        return SurahCatalog.allSurahs.filter {
            $0.name.contains(searchText) ||
            $0.englishName.localizedCaseInsensitiveContains(searchText) ||
            "\($0.number)" == searchText
        }
    }

    private var searchAyahResults: [Ayah] {
        quranService.searchAyahs(query: searchText)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    continueReadingCard
                    offlineMushafBanner

                    Picker("القسم", selection: $selectedSection) {
                        ForEach(QuranSection.allCases) { section in
                            Text(section.rawValue).tag(section)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)

                    if !searchText.isEmpty && !searchAyahResults.isEmpty {
                        ayahSearchResultsSection
                    }

                    switch selectedSection {
                    case .surahs:
                        surahsListSection
                    case .juz:
                        juzListSection
                    case .bookmarks:
                        bookmarksSection
                    }
                }
                .padding(.vertical)
            }
            .background(AppTheme.groupedBackground)
            .navigationTitle("مصحف المدينة")
            .searchable(text: $searchText, prompt: "ابحث عن سورة أو آية...")
            .navigationDestination(isPresented: $showReader) {
                MushafReaderView(initialPage: activePage ?? quranService.lastReadPage)
            }
        }
    }

    private var continueReadingCard: some View {
        Button {
            activePage = quranService.lastReadPage
            showReader = true
        } label: {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("متابعة القراءة")
                            .font(.headline)
                            .foregroundStyle(.white.opacity(0.9))
                        Text("صفحة \(quranService.lastReadPage.arabicNumerals) من \(SurahCatalog.totalPages.arabicNumerals)")
                            .font(.title2.bold())
                            .foregroundStyle(.white)
                    }
                    Spacer()
                    Image(systemName: "book.pages.fill")
                        .font(.system(size: 36))
                        .foregroundStyle(AppTheme.goldSoft)
                }

                ProgressView(value: quranService.readingProgressPercentage, total: 100)
                    .tint(AppTheme.goldAccent)

                HStack {
                    Text(String(format: "نسبة الختمة: %.1f%%", quranService.readingProgressPercentage))
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.85))
                    Spacer()
                    Text("اضغط لفتح المصحف")
                        .font(.caption.bold())
                        .foregroundStyle(AppTheme.goldSoft)
                }
            }
            .padding()
            .background(AppTheme.headerGradient)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .shadow(color: AppTheme.emeraldPrimary.opacity(0.25), radius: 8, y: 4)
        }
        .padding(.horizontal)
    }

    @ViewBuilder
    private var offlineMushafBanner: some View {
        if !quranService.isFullMushafDownloaded {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 12) {
                    Image(systemName: "arrow.down.circle.fill")
                        .font(.title2)
                        .foregroundStyle(AppTheme.emeraldPrimary)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("تحميل مصحف المدينة كاملاً")
                            .font(.subheadline.bold())
                        Text("للقراءة بدون إنترنت (٦٠٤ صفحات • ١١٤ سورة)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    if quranService.isDownloading {
                        ProgressView()
                    } else {
                        Button("تحميل") {
                            Task {
                                await quranService.downloadFullMushaf()
                            }
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(AppTheme.emeraldPrimary)
                    }
                }

                if let error = quranService.downloadError {
                    Text(error)
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            }
            .padding()
            .background(AppTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .padding(.horizontal)
        }
    }

    private var surahsListSection: some View {
        LazyVStack(spacing: 10) {
            ForEach(filteredSurahs) { surah in
                Button {
                    activePage = surah.startPage
                    showReader = true
                } label: {
                    HStack(spacing: 14) {
                        ZStack {
                            Image(systemName: "seal.fill")
                                .font(.title2)
                                .foregroundStyle(AppTheme.emeraldPrimary.opacity(0.15))
                            Text(surah.number.arabicNumerals)
                                .font(.caption.bold())
                                .foregroundStyle(AppTheme.emeraldPrimary)
                        }
                        .frame(width: 40, height: 40)

                        VStack(alignment: .leading, spacing: 3) {
                            Text(surah.name)
                                .font(.headline)
                                .foregroundStyle(.primary)
                            Text("\(surah.revelationType) • \(surah.ayahCount.arabicNumerals) آية")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        VStack(alignment: .trailing, spacing: 2) {
                            Text("ص \(surah.startPage.arabicNumerals)")
                                .font(.subheadline.bold())
                                .foregroundStyle(AppTheme.emeraldPrimary)
                            Text("الجزء \(surah.juz.arabicNumerals)")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding()
                    .background(AppTheme.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal)
    }

    private var juzListSection: some View {
        LazyVStack(spacing: 10) {
            ForEach(SurahCatalog.juzStartPages, id: \.juz) { item in
                Button {
                    activePage = item.startPage
                    showReader = true
                } label: {
                    HStack {
                        Text(item.juz.arabicNumerals)
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(width: 36, height: 36)
                            .background(AppTheme.emeraldPrimary)
                            .clipShape(Circle())

                        Text(item.title)
                            .font(.headline)
                            .foregroundStyle(.primary)

                        Spacer()

                        Text("صفحة \(item.startPage.arabicNumerals)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Image(systemName: "chevron.left")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding()
                    .background(AppTheme.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal)
    }

    private var bookmarksSection: some View {
        Group {
            if quranService.bookmarks.isEmpty {
                ContentUnavailableView(
                    "لا توجد علامات مرجعية",
                    systemImage: "bookmark",
                    description: Text("اضغط على أيقونة العلامة أثناء القراءة لحفظ الصفحة.")
                )
                .padding(.top, 30)
            } else {
                LazyVStack(spacing: 10) {
                    ForEach(quranService.bookmarks) { bookmark in
                        HStack {
                            Button {
                                activePage = bookmark.page
                                showReader = true
                            } label: {
                                HStack {
                                    Image(systemName: "bookmark.fill")
                                        .foregroundStyle(AppTheme.goldAccent)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(bookmark.surahName)
                                            .font(.headline)
                                            .foregroundStyle(.primary)
                                        Text(bookmark.note)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                }
                            }
                            .buttonStyle(.plain)

                            Button(role: .destructive) {
                                quranService.removeBookmark(bookmark)
                            } label: {
                                Image(systemName: "trash")
                                    .foregroundStyle(.red)
                            }
                        }
                        .padding()
                        .background(AppTheme.cardBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                }
                .padding(.horizontal)
            }
        }
    }

    private var ayahSearchResultsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("نتائج الآيات (\(searchAyahResults.count.arabicNumerals))")
                .font(.subheadline.bold())
                .foregroundStyle(.secondary)
                .padding(.horizontal)

            ForEach(searchAyahResults) { ayah in
                Button {
                    activePage = ayah.page
                    showReader = true
                } label: {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(ayah.text)
                            .font(.body)
                            .foregroundStyle(.primary)
                            .multilineTextAlignment(.leading)
                        HStack {
                            Text("\(ayah.surahName) • آية \(ayah.numberInSurah.arabicNumerals)")
                            Spacer()
                            Text("ص \(ayah.page.arabicNumerals)")
                        }
                        .font(.caption)
                        .foregroundStyle(AppTheme.emeraldPrimary)
                    }
                    .padding()
                    .background(AppTheme.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(.plain)
                .padding(.horizontal)
            }
        }
    }
}
