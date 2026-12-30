import SwiftUI

enum AppTheme {
    // Primary Islamic Palette
    static let emeraldPrimary = Color(red: 0.06, green: 0.35, blue: 0.24)     // #0F593D
    static let emeraldDark = Color(red: 0.04, green: 0.22, blue: 0.15)        // #0A3826
    static let goldAccent = Color(red: 0.78, green: 0.62, blue: 0.27)         // #C79E45
    static let goldSoft = Color(red: 0.95, green: 0.90, blue: 0.76)

    // Mushaf Page Themes
    enum MushafTheme: String, CaseIterable, Identifiable {
        case classic = "كلاسيكي"
        case light = "أبيض"
        case night = "ليلي"

        var id: String { rawValue }

        var backgroundColor: Color {
            switch self {
            case .classic: return Color(red: 0.98, green: 0.95, blue: 0.88) // Warm Madinah parchment
            case .light: return Color.white
            case .night: return Color(red: 0.09, green: 0.10, blue: 0.12)
            }
        }

        var textColor: Color {
            switch self {
            case .classic: return Color(red: 0.13, green: 0.11, blue: 0.09)
            case .light: return Color.black
            case .night: return Color(red: 0.92, green: 0.91, blue: 0.87)
            }
        }

        var borderColor: Color {
            switch self {
            case .classic: return AppTheme.goldAccent.opacity(0.6)
            case .light: return AppTheme.emeraldPrimary.opacity(0.35)
            case .night: return AppTheme.goldAccent.opacity(0.4)
            }
        }

        var secondaryTextColor: Color {
            switch self {
            case .classic: return Color(red: 0.42, green: 0.35, blue: 0.25)
            case .light: return Color.secondary
            case .night: return Color(red: 0.65, green: 0.67, blue: 0.70)
            }
        }
    }

    static let cardBackground = Color(.secondarySystemGroupedBackground)
    static let groupedBackground = Color(.systemGroupedBackground)

    static let headerGradient = LinearGradient(
        colors: [emeraldPrimary, emeraldDark],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

extension Int {
    /// Converts Western digits to Arabic-Indic digits (٠١٢٣٤٥٦٧٨٩) for authentic Mushaf display.
    var arabicNumerals: String {
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "ar_SA")
        return formatter.string(from: NSNumber(value: self)) ?? "\(self)"
    }
}
