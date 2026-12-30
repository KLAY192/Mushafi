import Foundation

struct Ayah: Codable, Identifiable, Hashable {
    let number: Int          // Global ayah number (1..6236)
    let numberInSurah: Int   // Ayah number within surah
    let text: String
    let surahNumber: Int
    let surahName: String
    let page: Int            // Madinah Mushaf page (1..604)
    let juz: Int             // Juz (1..30)
    let hizbQuarter: Int

    var id: Int { number }
}

struct SurahInfo: Identifiable, Hashable, Codable {
    let number: Int
    let name: String
    let englishName: String
    let revelationType: String // "مكية" or "مدنية"
    let ayahCount: Int
    let startPage: Int
    let juz: Int

    var id: Int { number }
}

struct MushafPage: Identifiable {
    let pageNumber: Int
    let ayahs: [Ayah]

    var id: Int { pageNumber }

    var juzNumber: Int {
        ayahs.first?.juz ?? 1
    }

    var primarySurahName: String {
        ayahs.first?.surahName ?? ""
    }
}

struct QuranBookmark: Codable, Identifiable, Equatable {
    let id: UUID
    let page: Int
    let surahName: String
    let ayahNumber: Int?
    let createdAt: Date
    var note: String
}

enum SurahCatalog {
    static let totalPages = 604
    static let totalAyahs = 6236

    static let allSurahs: [SurahInfo] = [
        SurahInfo(number: 1, name: "سُورَةُ ٱلْفَاتِحَةِ", englishName: "Al-Fatihah", revelationType: "مكية", ayahCount: 7, startPage: 1, juz: 1),
        SurahInfo(number: 2, name: "سُورَةُ البَقَرَةِ", englishName: "Al-Baqarah", revelationType: "مدنية", ayahCount: 286, startPage: 2, juz: 1),
        SurahInfo(number: 3, name: "سُورَةُ آلِ عِمۡرَانَ", englishName: "Ali 'Imran", revelationType: "مدنية", ayahCount: 200, startPage: 50, juz: 3),
        SurahInfo(number: 4, name: "سُورَةُ النِّسَاءِ", englishName: "An-Nisa", revelationType: "مدنية", ayahCount: 176, startPage: 77, juz: 4),
        SurahInfo(number: 5, name: "سُورَةُ المَائـِدَةِ", englishName: "Al-Ma'idah", revelationType: "مدنية", ayahCount: 120, startPage: 106, juz: 6),
        SurahInfo(number: 6, name: "سُورَةُ الأَنۡعَامِ", englishName: "Al-An'am", revelationType: "مكية", ayahCount: 165, startPage: 128, juz: 7),
        SurahInfo(number: 7, name: "سُورَةُ الأَعۡرَافِ", englishName: "Al-A'raf", revelationType: "مكية", ayahCount: 206, startPage: 151, juz: 8),
        SurahInfo(number: 8, name: "سُورَةُ الأَنفَالِ", englishName: "Al-Anfal", revelationType: "مدنية", ayahCount: 75, startPage: 177, juz: 9),
        SurahInfo(number: 9, name: "سُورَةُ التَّوۡبَةِ", englishName: "At-Tawbah", revelationType: "مدنية", ayahCount: 129, startPage: 187, juz: 10),
        SurahInfo(number: 10, name: "سُورَةُ يُونُسَ", englishName: "Yunus", revelationType: "مكية", ayahCount: 109, startPage: 208, juz: 11),
        SurahInfo(number: 11, name: "سُورَةُ هُودٍ", englishName: "Hud", revelationType: "مكية", ayahCount: 123, startPage: 221, juz: 11),
        SurahInfo(number: 12, name: "سُورَةُ يُوسُفَ", englishName: "Yusuf", revelationType: "مكية", ayahCount: 111, startPage: 235, juz: 12),
        SurahInfo(number: 13, name: "سُورَةُ الرَّعۡدِ", englishName: "Ar-Ra'd", revelationType: "مدنية", ayahCount: 43, startPage: 249, juz: 13),
        SurahInfo(number: 14, name: "سُورَةُ إِبۡرَاهِيمَ", englishName: "Ibrahim", revelationType: "مكية", ayahCount: 52, startPage: 255, juz: 13),
        SurahInfo(number: 15, name: "سُورَةُ الحِجۡرِ", englishName: "Al-Hijr", revelationType: "مكية", ayahCount: 99, startPage: 262, juz: 14),
        SurahInfo(number: 16, name: "سُورَةُ النَّحۡلِ", englishName: "An-Nahl", revelationType: "مكية", ayahCount: 128, startPage: 267, juz: 14),
        SurahInfo(number: 17, name: "سُورَةُ الإِسۡرَاءِ", englishName: "Al-Isra", revelationType: "مكية", ayahCount: 111, startPage: 282, juz: 15),
        SurahInfo(number: 18, name: "سُورَةُ الكَهۡفِ", englishName: "Al-Kahf", revelationType: "مكية", ayahCount: 110, startPage: 293, juz: 15),
        SurahInfo(number: 19, name: "سُورَةُ مَرۡيَمَ", englishName: "Maryam", revelationType: "مكية", ayahCount: 98, startPage: 305, juz: 16),
        SurahInfo(number: 20, name: "سُورَةُ طه", englishName: "Taha", revelationType: "مكية", ayahCount: 135, startPage: 312, juz: 16),
        SurahInfo(number: 21, name: "سُورَةُ الأَنبِيَاءِ", englishName: "Al-Anbya", revelationType: "مكية", ayahCount: 112, startPage: 322, juz: 17),
        SurahInfo(number: 22, name: "سُورَةُ الحَجِّ", englishName: "Al-Hajj", revelationType: "مدنية", ayahCount: 78, startPage: 332, juz: 17),
        SurahInfo(number: 23, name: "سُورَةُ المُؤۡمِنُونَ", englishName: "Al-Mu'minun", revelationType: "مكية", ayahCount: 118, startPage: 342, juz: 18),
        SurahInfo(number: 24, name: "سُورَةُ النُّورِ", englishName: "An-Nur", revelationType: "مدنية", ayahCount: 64, startPage: 350, juz: 18),
        SurahInfo(number: 25, name: "سُورَةُ الفُرۡقَانِ", englishName: "Al-Furqan", revelationType: "مكية", ayahCount: 77, startPage: 359, juz: 18),
        SurahInfo(number: 26, name: "سُورَةُ الشُّعَرَاءِ", englishName: "Ash-Shu'ara", revelationType: "مكية", ayahCount: 227, startPage: 367, juz: 19),
        SurahInfo(number: 27, name: "سُورَةُ النَّمۡلِ", englishName: "An-Naml", revelationType: "مكية", ayahCount: 93, startPage: 377, juz: 19),
        SurahInfo(number: 28, name: "سُورَةُ القَصَصِ", englishName: "Al-Qasas", revelationType: "مكية", ayahCount: 88, startPage: 385, juz: 20),
        SurahInfo(number: 29, name: "سُورَةُ العَنكَبُوتِ", englishName: "Al-'Ankabut", revelationType: "مكية", ayahCount: 69, startPage: 396, juz: 20),
        SurahInfo(number: 30, name: "سُورَةُ الرُّومِ", englishName: "Ar-Rum", revelationType: "مكية", ayahCount: 60, startPage: 404, juz: 21),
        SurahInfo(number: 31, name: "سُورَةُ لُقۡمَانَ", englishName: "Luqman", revelationType: "مكية", ayahCount: 34, startPage: 411, juz: 21),
        SurahInfo(number: 32, name: "سُورَةُ السَّجۡدَةِ", englishName: "As-Sajdah", revelationType: "مكية", ayahCount: 30, startPage: 415, juz: 21),
        SurahInfo(number: 33, name: "سُورَةُ الأَحۡزَابِ", englishName: "Al-Ahzab", revelationType: "مدنية", ayahCount: 73, startPage: 418, juz: 21),
        SurahInfo(number: 34, name: "سُورَةُ سَبَإٍ", englishName: "Saba", revelationType: "مكية", ayahCount: 54, startPage: 428, juz: 22),
        SurahInfo(number: 35, name: "سُورَةُ فَاطِرٍ", englishName: "Fatir", revelationType: "مكية", ayahCount: 45, startPage: 434, juz: 22),
        SurahInfo(number: 36, name: "سُورَةُ يسٓ", englishName: "Ya-Sin", revelationType: "مكية", ayahCount: 83, startPage: 440, juz: 22),
        SurahInfo(number: 37, name: "سُورَةُ الصَّافَّاتِ", englishName: "As-Saffat", revelationType: "مكية", ayahCount: 182, startPage: 446, juz: 23),
        SurahInfo(number: 38, name: "سُورَةُ صٓ", englishName: "Sad", revelationType: "مكية", ayahCount: 88, startPage: 453, juz: 23),
        SurahInfo(number: 39, name: "سُورَةُ الزُّمَرِ", englishName: "Az-Zumar", revelationType: "مكية", ayahCount: 75, startPage: 458, juz: 23),
        SurahInfo(number: 40, name: "سُورَةُ غَافِرٍ", englishName: "Ghafir", revelationType: "مكية", ayahCount: 85, startPage: 467, juz: 24),
        SurahInfo(number: 41, name: "سُورَةُ فُصِّلَتۡ", englishName: "Fussilat", revelationType: "مكية", ayahCount: 54, startPage: 477, juz: 24),
        SurahInfo(number: 42, name: "سُورَةُ الشُّورَىٰ", englishName: "Ash-Shuraa", revelationType: "مكية", ayahCount: 53, startPage: 483, juz: 25),
        SurahInfo(number: 43, name: "سُورَةُ الزُّخۡرُفِ", englishName: "Az-Zukhruf", revelationType: "مكية", ayahCount: 89, startPage: 489, juz: 25),
        SurahInfo(number: 44, name: "سُورَةُ الدُّخَانِ", englishName: "Ad-Dukhan", revelationType: "مكية", ayahCount: 59, startPage: 496, juz: 25),
        SurahInfo(number: 45, name: "سُورَةُ الجَاثِيَةِ", englishName: "Al-Jathiyah", revelationType: "مكية", ayahCount: 37, startPage: 499, juz: 25),
        SurahInfo(number: 46, name: "سُورَةُ الأَحۡقَافِ", englishName: "Al-Ahqaf", revelationType: "مكية", ayahCount: 35, startPage: 502, juz: 26),
        SurahInfo(number: 47, name: "سُورَةُ مُحَمَّدٍ", englishName: "Muhammad", revelationType: "مدنية", ayahCount: 38, startPage: 507, juz: 26),
        SurahInfo(number: 48, name: "سُورَةُ الفَتۡحِ", englishName: "Al-Fath", revelationType: "مدنية", ayahCount: 29, startPage: 511, juz: 26),
        SurahInfo(number: 49, name: "سُورَةُ الحُجُرَاتِ", englishName: "Al-Hujurat", revelationType: "مدنية", ayahCount: 18, startPage: 515, juz: 26),
        SurahInfo(number: 50, name: "سُورَةُ قٓ", englishName: "Qaf", revelationType: "مكية", ayahCount: 45, startPage: 518, juz: 26),
        SurahInfo(number: 51, name: "سُورَةُ الذَّارِيَاتِ", englishName: "Adh-Dhariyat", revelationType: "مكية", ayahCount: 60, startPage: 520, juz: 26),
        SurahInfo(number: 52, name: "سُورَةُ الطُّورِ", englishName: "At-Tur", revelationType: "مكية", ayahCount: 49, startPage: 523, juz: 27),
        SurahInfo(number: 53, name: "سُورَةُ النَّجۡمِ", englishName: "An-Najm", revelationType: "مكية", ayahCount: 62, startPage: 526, juz: 27),
        SurahInfo(number: 54, name: "سُورَةُ القَمَرِ", englishName: "Al-Qamar", revelationType: "مكية", ayahCount: 55, startPage: 528, juz: 27),
        SurahInfo(number: 55, name: "سُورَةُ الرَّحۡمَٰنِ", englishName: "Ar-Rahman", revelationType: "مدنية", ayahCount: 78, startPage: 531, juz: 27),
        SurahInfo(number: 56, name: "سُورَةُ الوَاقِعَةِ", englishName: "Al-Waqi'ah", revelationType: "مكية", ayahCount: 96, startPage: 534, juz: 27),
        SurahInfo(number: 57, name: "سُورَةُ الحَدِيدِ", englishName: "Al-Hadid", revelationType: "مدنية", ayahCount: 29, startPage: 537, juz: 27),
        SurahInfo(number: 58, name: "سُورَةُ المُجَادَلَةِ", englishName: "Al-Mujadila", revelationType: "مدنية", ayahCount: 22, startPage: 542, juz: 28),
        SurahInfo(number: 59, name: "سُورَةُ الحَشۡرِ", englishName: "Al-Hashr", revelationType: "مدنية", ayahCount: 24, startPage: 545, juz: 28),
        SurahInfo(number: 60, name: "سُورَةُ المُمۡتَحَنَةِ", englishName: "Al-Mumtahanah", revelationType: "مدنية", ayahCount: 13, startPage: 549, juz: 28),
        SurahInfo(number: 61, name: "سُورَةُ الصَّفِّ", englishName: "As-Saf", revelationType: "مدنية", ayahCount: 14, startPage: 551, juz: 28),
        SurahInfo(number: 62, name: "سُورَةُ الجُمُعَةِ", englishName: "Al-Jumu'ah", revelationType: "مدنية", ayahCount: 11, startPage: 553, juz: 28),
        SurahInfo(number: 63, name: "سُورَةُ المُنَافِقُونَ", englishName: "Al-Munafiqun", revelationType: "مدنية", ayahCount: 11, startPage: 554, juz: 28),
        SurahInfo(number: 64, name: "سُورَةُ التَّغَابُنِ", englishName: "At-Taghabun", revelationType: "مدنية", ayahCount: 18, startPage: 556, juz: 28),
        SurahInfo(number: 65, name: "سُورَةُ الطَّلَاقِ", englishName: "At-Talaq", revelationType: "مدنية", ayahCount: 12, startPage: 558, juz: 28),
        SurahInfo(number: 66, name: "سُورَةُ التَّحۡرِيمِ", englishName: "At-Tahrim", revelationType: "مدنية", ayahCount: 12, startPage: 560, juz: 28),
        SurahInfo(number: 67, name: "سُورَةُ المُلۡكِ", englishName: "Al-Mulk", revelationType: "مكية", ayahCount: 30, startPage: 562, juz: 29),
        SurahInfo(number: 68, name: "سُورَةُ القَلَمِ", englishName: "Al-Qalam", revelationType: "مكية", ayahCount: 52, startPage: 564, juz: 29),
        SurahInfo(number: 69, name: "سُورَةُ الحَاقَّةِ", englishName: "Al-Haqqah", revelationType: "مكية", ayahCount: 52, startPage: 566, juz: 29),
        SurahInfo(number: 70, name: "سُورَةُ المَعَارِجِ", englishName: "Al-Ma'arij", revelationType: "مكية", ayahCount: 44, startPage: 568, juz: 29),
        SurahInfo(number: 71, name: "سُورَةُ نُوحٍ", englishName: "Nuh", revelationType: "مكية", ayahCount: 28, startPage: 570, juz: 29),
        SurahInfo(number: 72, name: "سُورَةُ الجِنِّ", englishName: "Al-Jinn", revelationType: "مكية", ayahCount: 28, startPage: 572, juz: 29),
        SurahInfo(number: 73, name: "سُورَةُ المُزَّمِّلِ", englishName: "Al-Muzzammil", revelationType: "مكية", ayahCount: 20, startPage: 574, juz: 29),
        SurahInfo(number: 74, name: "سُورَةُ المُدَّثِّرِ", englishName: "Al-Muddaththir", revelationType: "مكية", ayahCount: 56, startPage: 575, juz: 29),
        SurahInfo(number: 75, name: "سُورَةُ القِيَامَةِ", englishName: "Al-Qiyamah", revelationType: "مكية", ayahCount: 40, startPage: 577, juz: 29),
        SurahInfo(number: 76, name: "سُورَةُ الإِنسَانِ", englishName: "Al-Insan", revelationType: "مدنية", ayahCount: 31, startPage: 578, juz: 29),
        SurahInfo(number: 77, name: "سُورَةُ المُرۡسَلَاتِ", englishName: "Al-Mursalat", revelationType: "مكية", ayahCount: 50, startPage: 580, juz: 29),
        SurahInfo(number: 78, name: "سُورَةُ النَّبَإِ", englishName: "An-Naba", revelationType: "مكية", ayahCount: 40, startPage: 582, juz: 30),
        SurahInfo(number: 79, name: "سُورَةُ النَّازِعَاتِ", englishName: "An-Nazi'at", revelationType: "مكية", ayahCount: 46, startPage: 583, juz: 30),
        SurahInfo(number: 80, name: "سُورَةُ عَبَسَ", englishName: "Abasa", revelationType: "مكية", ayahCount: 42, startPage: 585, juz: 30),
        SurahInfo(number: 81, name: "سُورَةُ التَّكۡوِيرِ", englishName: "At-Takwir", revelationType: "مكية", ayahCount: 29, startPage: 586, juz: 30),
        SurahInfo(number: 82, name: "سُورَةُ الانفِطَارِ", englishName: "Al-Infitar", revelationType: "مكية", ayahCount: 19, startPage: 587, juz: 30),
        SurahInfo(number: 83, name: "سُورَةُ المُطَفِّفِينَ", englishName: "Al-Mutaffifin", revelationType: "مكية", ayahCount: 36, startPage: 587, juz: 30),
        SurahInfo(number: 84, name: "سُورَةُ الانشِقَاقِ", englishName: "Al-Inshiqaq", revelationType: "مكية", ayahCount: 25, startPage: 589, juz: 30),
        SurahInfo(number: 85, name: "سُورَةُ البُرُوجِ", englishName: "Al-Buruj", revelationType: "مكية", ayahCount: 22, startPage: 590, juz: 30),
        SurahInfo(number: 86, name: "سُورَةُ الطَّارِقِ", englishName: "At-Tariq", revelationType: "مكية", ayahCount: 17, startPage: 591, juz: 30),
        SurahInfo(number: 87, name: "سُورَةُ الأَعۡلَىٰ", englishName: "Al-A'la", revelationType: "مكية", ayahCount: 19, startPage: 591, juz: 30),
        SurahInfo(number: 88, name: "سُورَةُ الغَاشِيَةِ", englishName: "Al-Ghashiyah", revelationType: "مكية", ayahCount: 26, startPage: 592, juz: 30),
        SurahInfo(number: 89, name: "سُورَةُ الفَجۡرِ", englishName: "Al-Fajr", revelationType: "مكية", ayahCount: 30, startPage: 593, juz: 30),
        SurahInfo(number: 90, name: "سُورَةُ البَلَدِ", englishName: "Al-Balad", revelationType: "مكية", ayahCount: 20, startPage: 594, juz: 30),
        SurahInfo(number: 91, name: "سُورَةُ الشَّمۡسِ", englishName: "Ash-Shams", revelationType: "مكية", ayahCount: 15, startPage: 595, juz: 30),
        SurahInfo(number: 92, name: "سُورَةُ اللَّيۡلِ", englishName: "Al-Layl", revelationType: "مكية", ayahCount: 21, startPage: 595, juz: 30),
        SurahInfo(number: 93, name: "سُورَةُ الضُّحَىٰ", englishName: "Ad-Duhaa", revelationType: "مكية", ayahCount: 11, startPage: 596, juz: 30),
        SurahInfo(number: 94, name: "سُورَةُ الشَّرۡحِ", englishName: "Ash-Sharh", revelationType: "مكية", ayahCount: 8, startPage: 596, juz: 30),
        SurahInfo(number: 95, name: "سُورَةُ التِّينِ", englishName: "At-Tin", revelationType: "مكية", ayahCount: 8, startPage: 597, juz: 30),
        SurahInfo(number: 96, name: "سُورَةُ العَلَقِ", englishName: "Al-'Alaq", revelationType: "مكية", ayahCount: 19, startPage: 597, juz: 30),
        SurahInfo(number: 97, name: "سُورَةُ القَدۡرِ", englishName: "Al-Qadr", revelationType: "مكية", ayahCount: 5, startPage: 598, juz: 30),
        SurahInfo(number: 98, name: "سُورَةُ البَيِّنَةِ", englishName: "Al-Bayyinah", revelationType: "مدنية", ayahCount: 8, startPage: 598, juz: 30),
        SurahInfo(number: 99, name: "سُورَةُ الزَّلۡزَلَةِ", englishName: "Az-Zalzalah", revelationType: "مدنية", ayahCount: 8, startPage: 599, juz: 30),
        SurahInfo(number: 100, name: "سُورَةُ العَادِيَاتِ", englishName: "Al-'Adiyat", revelationType: "مكية", ayahCount: 11, startPage: 599, juz: 30),
        SurahInfo(number: 101, name: "سُورَةُ القَارِعَةِ", englishName: "Al-Qari'ah", revelationType: "مكية", ayahCount: 11, startPage: 600, juz: 30),
        SurahInfo(number: 102, name: "سُورَةُ التَّكَاثُرِ", englishName: "At-Takathur", revelationType: "مكية", ayahCount: 8, startPage: 600, juz: 30),
        SurahInfo(number: 103, name: "سُورَةُ العَصۡرِ", englishName: "Al-'Asr", revelationType: "مكية", ayahCount: 3, startPage: 601, juz: 30),
        SurahInfo(number: 104, name: "سُورَةُ الهُمَزَةِ", englishName: "Al-Humazah", revelationType: "مكية", ayahCount: 9, startPage: 601, juz: 30),
        SurahInfo(number: 105, name: "سُورَةُ الفِيلِ", englishName: "Al-Fil", revelationType: "مكية", ayahCount: 5, startPage: 601, juz: 30),
        SurahInfo(number: 106, name: "سُورَةُ قُرَيۡشٍ", englishName: "Quraysh", revelationType: "مكية", ayahCount: 4, startPage: 602, juz: 30),
        SurahInfo(number: 107, name: "سُورَةُ المَاعُونِ", englishName: "Al-Ma'un", revelationType: "مكية", ayahCount: 7, startPage: 602, juz: 30),
        SurahInfo(number: 108, name: "سُورَةُ الكَوۡثَرِ", englishName: "Al-Kawthar", revelationType: "مكية", ayahCount: 3, startPage: 602, juz: 30),
        SurahInfo(number: 109, name: "سُورَةُ الكَافِرُونَ", englishName: "Al-Kafirun", revelationType: "مكية", ayahCount: 6, startPage: 603, juz: 30),
        SurahInfo(number: 110, name: "سُورَةُ النَّصۡرِ", englishName: "An-Nasr", revelationType: "مدنية", ayahCount: 3, startPage: 603, juz: 30),
        SurahInfo(number: 111, name: "سُورَةُ المَسَدِ", englishName: "Al-Masad", revelationType: "مكية", ayahCount: 5, startPage: 603, juz: 30),
        SurahInfo(number: 112, name: "سُورَةُ الإِخۡلَاصِ", englishName: "Al-Ikhlas", revelationType: "مكية", ayahCount: 4, startPage: 604, juz: 30),
        SurahInfo(number: 113, name: "سُورَةُ الفَلَقِ", englishName: "Al-Falaq", revelationType: "مكية", ayahCount: 5, startPage: 604, juz: 30),
        SurahInfo(number: 114, name: "سُورَةُ النَّاسِ", englishName: "An-Nas", revelationType: "مكية", ayahCount: 6, startPage: 604, juz: 30)
    ]

    static let juzStartPages: [(juz: Int, title: String, startPage: Int)] = [
        (1, "الجزء الأول", 1),
        (2, "الجزء الثاني", 22),
        (3, "الجزء الثالث", 42),
        (4, "الجزء الرابع", 62),
        (5, "الجزء الخامس", 82),
        (6, "الجزء السادس", 102),
        (7, "الجزء السابع", 121),
        (8, "الجزء الثامن", 142),
        (9, "الجزء التاسع", 162),
        (10, "الجزء العاشر", 182),
        (11, "الجزء الحادي عشر", 201),
        (12, "الجزء الثاني عشر", 222),
        (13, "الجزء الثالث عشر", 242),
        (14, "الجزء الرابع عشر", 262),
        (15, "الجزء الخامس عشر", 282),
        (16, "الجزء السادس عشر", 302),
        (17, "الجزء السابع عشر", 322),
        (18, "الجزء الثامن عشر", 342),
        (19, "الجزء التاسع عشر", 362),
        (20, "الجزء العشرون", 382),
        (21, "الجزء الحادي والعشرون", 402),
        (22, "الجزء الثاني والعشرون", 422),
        (23, "الجزء الثالث والعشرون", 442),
        (24, "الجزء الرابع والعشرون", 462),
        (25, "الجزء الخامس والعشرون", 482),
        (26, "الجزء السادس والعشرون", 502),
        (27, "الجزء السابع والعشرون", 522),
        (28, "الجزء الثامن والعشرون", 542),
        (29, "الجزء التاسع والعشرون", 562),
        (30, "الجزء الثلاثون", 582)
    ]
}
