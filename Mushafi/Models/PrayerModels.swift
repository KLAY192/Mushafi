import Foundation

enum PrayerName: String, CaseIterable, Identifiable, Codable {
    case fajr = "الفجر"
    case sunrise = "الشروق"
    case dhuhr = "الظهر"
    case asr = "العصر"
    case maghrib = "المغرب"
    case isha = "العشاء"

    var id: String { rawValue }

    var iconName: String {
        switch self {
        case .fajr: return "sun.horizon.fill"
        case .sunrise: return "sunrise.fill"
        case .dhuhr: return "sun.max.fill"
        case .asr: return "sun.min.fill"
        case .maghrib: return "sunset.fill"
        case .isha: return "moon.stars.fill"
        }
    }

    var isObligatoryPrayer: Bool {
        self != .sunrise
    }
}

struct PrayerTimeItem: Identifiable {
    let name: PrayerName
    let time: Date

    var id: String { name.id }

    var formattedTime: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ar_SA")
        formatter.timeStyle = .short
        return formatter.string(from: time)
    }
}

enum CalculationMethod: String, CaseIterable, Identifiable, Codable {
    case ummAlQura = "أم القرى (مكة المكرمة)"
    case muslimWorldLeague = "رابطة العالم الإسلامي"
    case egyptian = "الهيئة المصرية العامة للمساحة"
    case karachi = "جامعة العلوم الإسلامية بكراتشي"
    case isna = "أمريكا الشمالية (ISNA)"

    var id: String { rawValue }

    var fajrAngle: Double {
        switch self {
        case .ummAlQura: return 18.5
        case .muslimWorldLeague: return 18.0
        case .egyptian: return 19.5
        case .karachi: return 18.0
        case .isna: return 15.0
        }
    }

    var ishaAngle: Double? {
        switch self {
        case .ummAlQura: return nil // 90 minutes after Maghrib (120 in Ramadan)
        case .muslimWorldLeague: return 17.0
        case .egyptian: return 17.5
        case .karachi: return 18.0
        case .isna: return 15.0
        }
    }

    var ishaIntervalMinutes: Int? {
        switch self {
        case .ummAlQura: return 90
        default: return nil
        }
    }
}

struct CityPreset: Identifiable, Hashable, Codable {
    let id: String
    let name: String
    let latitude: Double
    let longitude: Double
    let timeZoneIdentifier: String

    static let presets: [CityPreset] = [
        CityPreset(id: "makkah", name: "مكة المكرمة", latitude: 21.3891, longitude: 39.8579, timeZoneIdentifier: "Asia/Riyadh"),
        CityPreset(id: "madinah", name: "المدينة المنورة", latitude: 24.5247, longitude: 39.5692, timeZoneIdentifier: "Asia/Riyadh"),
        CityPreset(id: "riyadh", name: "الرياض", latitude: 24.7136, longitude: 46.6753, timeZoneIdentifier: "Asia/Riyadh"),
        CityPreset(id: "jeddah", name: "جدة", latitude: 21.4858, longitude: 39.1925, timeZoneIdentifier: "Asia/Riyadh"),
        CityPreset(id: "dammam", name: "الدمام", latitude: 26.4207, longitude: 50.0888, timeZoneIdentifier: "Asia/Riyadh"),
        CityPreset(id: "dubai", name: "دبي", latitude: 25.2048, longitude: 55.2708, timeZoneIdentifier: "Asia/Dubai"),
        CityPreset(id: "kuwait", name: "الكويت", latitude: 29.3759, longitude: 47.9774, timeZoneIdentifier: "Asia/Kuwait"),
        CityPreset(id: "doha", name: "الدوحة", latitude: 25.2854, longitude: 51.5310, timeZoneIdentifier: "Asia/Qatar"),
        CityPreset(id: "cairo", name: "القاهرة", latitude: 30.0444, longitude: 31.2357, timeZoneIdentifier: "Africa/Cairo"),
        CityPreset(id: "amman", name: "عمّان", latitude: 31.9454, longitude: 35.9284, timeZoneIdentifier: "Asia/Amman")
    ]
}
