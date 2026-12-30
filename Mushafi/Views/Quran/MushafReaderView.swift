import SwiftUI

struct MushafReaderView: View {
    @EnvironmentObject private var quranService: QuranService

    let initialPage: Int

    @State private var currentPage: Int
    @State private var showControls: Bool = true
    @State private var showPagePicker: Bool = false
    @AppStorage("mushaf_font_size") private var fontSize: Double = 24
    @AppStorage("mushaf_theme") private var selectedThemeRaw: String = AppTheme.MushafTheme.classic.rawValue

    init(initialPage: Int) {
        self.initialPage = max(1, min(SurahCatalog.totalPages, initialPage))
        _currentPage = State(initialValue: max(1, min(SurahCatalog.totalPages, initialPage)))
    }

    private var theme: AppTheme.MushafTheme {
        AppTheme.MushafTheme(rawValue: selectedThemeRaw) ?? .classic
    }

    var body: some View {
        ZStack {
            theme.backgroundColor.ignoresSafeArea()

            TabView(selection: $currentPage) {
                ForEach(1...SurahCatalog.totalPages, id: \.self) { page in
                    MushafPageContentView(
                        page: page,
                        ayahs: quranService.ayahs(forPage: page),
                        fontSize: fontSize,
                        theme: theme,
                        isFullDownloaded: quranService.isFullMushafDownloaded,
                        isDownloading: quranService.isDownloading,
                        onDownloadTap: {
                            Task { await quranService.downloadFullMushaf() }
                        }
                    )
                    .tag(page)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .onTapGesture {
                withAnimation(.easeInOut(duration: 0.2)) {
                    showControls.toggle()
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(showControls ? .visible : .hidden, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Button {
                    showPagePicker = true
                } label: {
                    VStack(spacing: 1) {
                        Text(pageSurahTitle(for: currentPage))
                            .font(.subheadline.bold())
                        Text("صفحة \(currentPage.arabicNumerals) من \(SurahCatalog.totalPages.arabicNumerals)")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
                .foregroundStyle(.primary)
            }

            ToolbarItem(placement: .topBarTrailing) {
                HStack(spacing: 14) {
                    Menu {
                        Section("حجم الخط") {
                            Button("تكبير الخط") { fontSize = min(36, fontSize + 2) }
                            Button("تصغير الخط") { fontSize = max(16, fontSize - 2) }
                        }
                        Section("مظهر الصفحة") {
                            ForEach(AppTheme.MushafTheme.allCases) { t in
                                Button {
                                    selectedThemeRaw = t.rawValue
                                } label: {
                                    Label(t.rawValue, systemImage: selectedThemeRaw == t.rawValue ? "checkmark" : "circle")
                                }
                            }
                        }
                    } label: {
                        Image(systemName: "textformat.size")
                    }

                    Button {
                        quranService.toggleBookmark(page: currentPage, surahName: pageSurahTitle(for: currentPage))
                    } label: {
                        Image(systemName: quranService.isBookmarked(page: currentPage) ? "bookmark.fill" : "bookmark")
                            .foregroundStyle(quranService.isBookmarked(page: currentPage) ? AppTheme.goldAccent : .primary)
                    }
                }
            }
        }
        .onChange(of: currentPage) { _, newPage in
            quranService.lastReadPage = newPage
        }
        .onAppear {
            quranService.lastReadPage = currentPage
        }
        .sheet(isPresented: $showPagePicker) {
            PageJumpSheet(currentPage: $currentPage)
                .presentationDetents([.medium])
        }
    }

    private func pageSurahTitle(for page: Int) -> String {
        if let first = quranService.ayahs(forPage: page).first {
            return first.surahName
        }
        let match = SurahCatalog.allSurahs.last { $0.startPage <= page }
        return match?.name ?? "مصحف المدينة"
    }
}

private struct MushafPageContentView: View {
    let page: Int
    let ayahs: [Ayah]
    let fontSize: Double
    let theme: AppTheme.MushafTheme
    let isFullDownloaded: Bool
    let isDownloading: Bool
    let onDownloadTap: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Top Page Metadata Bar
                HStack {
                    Text("الجزء \((ayahs.first?.juz ?? estimatedJuz).arabicNumerals)")
                    Spacer()
                    Text(ayahs.first?.surahName ?? "مصحف المدينة")
                }
                .font(.caption.bold())
                .foregroundStyle(theme.secondaryTextColor)
                .padding(.horizontal, 6)

                // Ornamental Mushaf Frame
                VStack(spacing: 18) {
                    if ayahs.isEmpty {
                        VStack(spacing: 16) {
                            Image(systemName: "book.closed")
                                .font(.system(size: 44))
                                .foregroundStyle(AppTheme.goldAccent)
                            Text("صفحة \(page.arabicNumerals)")
                                .font(.title2.bold())
                                .foregroundStyle(theme.textColor)
                            Text("هذه الصفحة تتطلب تحميل نص المصحف الكامل مرة واحدة للقراءة بدون إنترنت.")
                                .font(.subheadline)
                                .foregroundStyle(theme.secondaryTextColor)
                                .multilineTextAlignment(.center)

                            if isDownloading {
                                ProgressView("جاري تحميل مصحف المدينة كاملاً...")
                            } else {
                                Button("تحميل المصحف كاملاً الآن") {
                                    onDownloadTap()
                                }
                                .buttonStyle(.borderedProminent)
                                .tint(AppTheme.emeraldPrimary)
                            }
                        }
                        .padding(.vertical, 60)
                    } else {
                        pageAyahsContent
                    }
                }
                .padding(20)
                .frame(maxWidth: .infinity, minHeight: 520, alignment: .top)
                .background(theme.backgroundColor)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(theme.borderColor, lineWidth: 2)
                )

                // Bottom Page Number
                Text("— \(page.arabicNumerals) —")
                    .font(.subheadline.bold())
                    .foregroundStyle(theme.secondaryTextColor)
            }
            .padding()
        }
    }

    @ViewBuilder
    private var pageAyahsContent: some View {
        let groupedBySurah = Dictionary(grouping: ayahs, by: { $0.surahNumber })
        let sortedSurahNumbers = groupedBySurah.keys.sorted()

        ForEach(sortedSurahNumbers, id: \.self) { surahNum in
            let surahAyahs = groupedBySurah[surahNum] ?? []
            if let first = surahAyahs.first, first.numberInSurah == 1 {
                // Surah Ornamental Banner
                VStack(spacing: 8) {
                    Text(first.surahName)
                        .font(.title3.bold())
                        .foregroundStyle(AppTheme.emeraldPrimary)
                        .padding(.vertical, 8)
                        .frame(maxWidth: .infinity)
                        .background(AppTheme.goldAccent.opacity(0.16))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(AppTheme.goldAccent.opacity(0.5), lineWidth: 1)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 10))

                    if surahNum != 1 && surahNum != 9 {
                        Text("بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ")
                            .font(.system(size: fontSize, weight: .medium, design: .serif))
                            .foregroundStyle(theme.textColor)
                            .padding(.top, 4)
                    }
                }
            }

            Text(joinedAyahText(surahAyahs))
                .font(.system(size: fontSize, weight: .regular, design: .serif))
                .foregroundStyle(theme.textColor)
                .lineSpacing(14)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
        }
    }

    private func joinedAyahText(_ items: [Ayah]) -> String {
        items.map { ayah in
            "\(ayah.text) ﴿\(ayah.numberInSurah.arabicNumerals)﴾"
        }.joined(separator: " ")
    }

    private var estimatedJuz: Int {
        SurahCatalog.juzStartPages.last(where: { $0.startPage <= page })?.juz ?? 1
    }
}

private struct PageJumpSheet: View {
    @Binding var currentPage: Int
    @Environment(\.dismiss) private var dismiss
    @State private var sliderValue: Double = 1

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Text("الانتقال إلى صفحة")
                    .font(.headline)

                Text("صفحة \(Int(sliderValue).arabicNumerals)")
                    .font(.largeTitle.bold())
                    .foregroundStyle(AppTheme.emeraldPrimary)

                Slider(value: $sliderValue, in: 1...Double(SurahCatalog.totalPages), step: 1)
                    .tint(AppTheme.emeraldPrimary)
                    .padding(.horizontal)

                Button("انتقال") {
                    currentPage = Int(sliderValue)
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .tint(AppTheme.emeraldPrimary)
            }
            .padding()
            .onAppear {
                sliderValue = Double(currentPage)
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("إغلاق") { dismiss() }
                }
            }
        }
    }
}
