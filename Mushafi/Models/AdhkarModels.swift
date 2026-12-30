import Foundation

struct DhikrItem: Identifiable, Hashable, Codable {
    let id: String
    let text: String
    let targetCount: Int
    let reference: String
    let virtue: String
}

struct DhikrCategory: Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let iconName: String
    let items: [DhikrItem]

    var totalRequiredRepetitions: Int {
        items.reduce(0) { $0 + $1.targetCount }
    }
}
