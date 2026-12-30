import Foundation
import Combine

@MainActor
final class QuranService: ObservableObject {
    @Published private(set) var ayahsByPage: [Int: [Ayah]] = [:]
    @Published private(set) var allAyahs: [Ayah] = []
    @Published private(set) var isFullMushafDownloaded: Bool = false
    @Published private(set) var isDownloading: Bool = false
    @Published private(set) var downloadError: String?

    @Published var lastReadPage: Int {
        didSet {
            UserDefaults.standard.set(lastReadPage, forKey: Keys.lastReadPage)
        }
    }

    @Published var bookmarks: [QuranBookmark] = [] {
        didSet {
            saveBookmarks()
        }
    }

    private enum Keys {
        static let lastReadPage = "quran_last_read_page"
        static let bookmarks = "quran_bookmarks"
    }

    private var fullMushafFileURL: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        return docs.appendingPathComponent("quran_madinah_full.json")
    }

    var readingProgressPercentage: Double {
        let clamped = max(1, min(SurahCatalog.totalPages, lastReadPage))
        return (Double(clamped) / Double(SurahCatalog.totalPages)) * 100.0
    }

    init() {
        let savedPage = UserDefaults.standard.integer(forKey: Keys.lastReadPage)
        self.lastReadPage = savedPage > 0 ? savedPage : 1
        loadBookmarks()
        loadInitialQuranData()
    }

    func loadInitialQuranData() {
        if FileManager.default.fileExists(atPath: fullMushafFileURL.path),
           let data = try? Data(contentsOf: fullMushafFileURL),
           let decoded = try? JSONDecoder().decode([Ayah].self, from: data),
           !decoded.isEmpty {
            indexAyahs(decoded)
            isFullMushafDownloaded = decoded.count >= 6000
            return
        }

        // Load bundled starter Quran data (works offline immediately)
        if let starterURL = Bundle.main.url(forResource: "starter_quran", withExtension: "json"),
           let data = try? Data(contentsOf: starterURL),
           let decoded = try? JSONDecoder().decode([Ayah].self, from: data) {
            indexAyahs(decoded)
        }
        isFullMushafDownloaded = false
    }

    private func indexAyahs(_ ayahs: [Ayah]) {
        self.allAyahs = ayahs
        self.ayahsByPage = Dictionary(grouping: ayahs, by: { $0.page })
    }

    func ayahs(forPage page: Int) -> [Ayah] {
        ayahsByPage[page] ?? []
    }

    func isBookmarked(page: Int) -> Bool {
        bookmarks.contains { $0.page == page }
    }

    func toggleBookmark(page: Int, surahName: String) {
        if let idx = bookmarks.firstIndex(where: { $0.page == page }) {
            bookmarks.remove(at: idx)
        } else {
            let newBookmark = QuranBookmark(
                id: UUID(),
                page: page,
                surahName: surahName,
                ayahNumber: ayahs(forPage: page).first?.numberInSurah,
                createdAt: Date(),
                note: "صفحة \(page.arabicNumerals)"
            )
            bookmarks.insert(newBookmark, at: 0)
        }
    }

    func removeBookmark(_ bookmark: QuranBookmark) {
        bookmarks.removeAll { $0.id == bookmark.id }
    }

    func searchAyahs(query: String) -> [Ayah] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count >= 2 else { return [] }
        return Array(allAyahs.filter { $0.text.contains(trimmed) }.prefix(60))
    }

    /// Downloads the complete Uthmani Madinah Mushaf (all 114 surahs, 604 pages, 6236 ayahs) and caches it offline.
    func downloadFullMushaf() async {
        guard !isDownloading else { return }
        isDownloading = true
        downloadError = nil

        do {
            guard let url = URL(string: "https://api.alquran.cloud/v1/quran/quran-uthmani") else {
                throw URLError(.badURL)
            }

            let (data, response) = try await URLSession.shared.data(from: url)
            guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
                throw URLError(.badServerResponse)
            }

            let apiResponse = try JSONDecoder().decode(AlQuranCloudResponse.self, from: data)
            var parsedAyahs: [Ayah] = []
            parsedAyahs.reserveCapacity(6236)

            for surah in apiResponse.data.surahs {
                for ayah in surah.ayahs {
                    parsedAyahs.append(
                        Ayah(
                            number: ayah.number,
                            numberInSurah: ayah.numberInSurah,
                            text: ayah.text,
                            surahNumber: surah.number,
                            surahName: surah.name,
                            page: ayah.page,
                            juz: ayah.juz,
                            hizbQuarter: ayah.hizbQuarter
                        )
                    )
                }
            }

            let encoded = try JSONEncoder().encode(parsedAyahs)
            try encoded.write(to: fullMushafFileURL, options: .atomic)

            indexAyahs(parsedAyahs)
            isFullMushafDownloaded = true
        } catch {
            downloadError = "تعذر تحميل المصحف الكامل: \(error.localizedDescription)"
        }

        isDownloading = false
    }

    private func loadBookmarks() {
        guard let data = UserDefaults.standard.data(forKey: Keys.bookmarks),
              let decoded = try? JSONDecoder().decode([QuranBookmark].self, from: data) else {
            return
        }
        bookmarks = decoded
    }

    private func saveBookmarks() {
        if let encoded = try? JSONEncoder().encode(bookmarks) {
            UserDefaults.standard.set(encoded, forKey: Keys.bookmarks)
        }
    }
}

// MARK: - API Response DTOs
private struct AlQuranCloudResponse: Decodable {
    let data: QuranDataDTO
}

private struct QuranDataDTO: Decodable {
    let surahs: [SurahDTO]
}

private struct SurahDTO: Decodable {
    let number: Int
    let name: String
    let ayahs: [AyahDTO]
}

private struct AyahDTO: Decodable {
    let number: Int
    let text: String
    let numberInSurah: Int
    let juz: Int
    let page: Int
    let hizbQuarter: Int
}
