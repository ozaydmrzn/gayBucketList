import Foundation

enum CardCategory: String, Codable, CaseIterable {
    case travel, romance, nightlife, milestones, culture

    var label: String { rawValue.uppercased() }

    var symbol: String {
        switch self {
        case .travel: return "✈"
        case .romance: return "♡"
        case .nightlife: return "☽"
        case .milestones: return "✦"
        case .culture: return "◈"
        }
    }
}

struct BucketListCard: Identifiable, Codable, Equatable {
    let id: Int
    let category: CardCategory
    let title: String
    let location: String
    let description: String
    let tip: String

    static func == (lhs: BucketListCard, rhs: BucketListCard) -> Bool {
        lhs.id == rhs.id
    }
}

enum SwipeDirection {
    case dream, later, lived
}
