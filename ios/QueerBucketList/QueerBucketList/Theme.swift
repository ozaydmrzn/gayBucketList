import SwiftUI

enum Theme {
    // MARK: - Core Colors
    static let bg = Color("bg", bundle: nil)
    static let bgSubtle = Color("bgSubtle", bundle: nil)

    static let bgColor = Color(hex: "FAF6F1")
    static let bgSubtleColor = Color(hex: "F5EFE6")
    static let surface = Color.white
    static let text = Color(hex: "1D1B18")
    static let textSecondary = Color(hex: "8C8377")
    static let textTertiary = Color(hex: "B8AFA4")
    static let accent = Color(hex: "D96A4B")
    static let accentLight = Color(hex: "F2A48B")
    static let accentSoft = Color(hex: "D96A4B").opacity(0.08)
    static let gold = Color(hex: "D4A24C")
    static let goldSoft = Color(hex: "D4A24C").opacity(0.10)
    static let sage = Color(hex: "6EAE8A")
    static let sageSoft = Color(hex: "6EAE8A").opacity(0.08)

    // MARK: - Category Colors
    static let travel = Color(hex: "4A8EC9")
    static let travelSoft = Color(hex: "EEF4FB")
    static let travelSofter = Color(hex: "F5F8FC")

    static let romance = Color(hex: "D4728A")
    static let romanceSoft = Color(hex: "FDF0F3")
    static let romanceSofter = Color(hex: "FFF6F8")

    static let nightlife = Color(hex: "8E6CC9")
    static let nightlifeSoft = Color(hex: "F3EFF8")
    static let nightlifeSofter = Color(hex: "F8F5FC")

    static let milestones = Color(hex: "D4A24C")
    static let milestonesSoft = Color(hex: "FFF5E5")
    static let milestonesSofter = Color(hex: "FFFAF0")

    static let culture = Color(hex: "4CA88E")
    static let cultureSoft = Color(hex: "EFF8F4")
    static let cultureSofter = Color(hex: "F5FCF9")

    // MARK: - Category Helpers
    static func categoryColor(_ cat: CardCategory) -> Color {
        switch cat {
        case .travel: return travel
        case .romance: return romance
        case .nightlife: return nightlife
        case .milestones: return milestones
        case .culture: return culture
        }
    }

    static func categorySoft(_ cat: CardCategory) -> Color {
        switch cat {
        case .travel: return travelSoft
        case .romance: return romanceSoft
        case .nightlife: return nightlifeSoft
        case .milestones: return milestonesSoft
        case .culture: return cultureSoft
        }
    }

    static func categorySofter(_ cat: CardCategory) -> Color {
        switch cat {
        case .travel: return travelSofter
        case .romance: return romanceSofter
        case .nightlife: return nightlifeSofter
        case .milestones: return milestonesSofter
        case .culture: return cultureSofter
        }
    }

    // MARK: - Typography
    static let serifFont = "Playfair Display"
    static let sansFont = "Outfit"

    static func serif(_ size: CGFloat, weight: Font.Weight = .semibold) -> Font {
        .custom(serifFont, size: size).weight(weight)
    }

    static func sans(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .custom(sansFont, size: size).weight(weight)
    }

    // MARK: - Shadows
    static let cardShadow: some View = EmptyView()

    // MARK: - Particle Colors
    static let particleColors: [Color] = [
        accent, gold, romance, sage, nightlife, travel
    ]
}

// MARK: - Color Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6:
            (a, r, g, b) = (255, (int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = ((int >> 24) & 0xFF, (int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Card Shadow Modifier
struct CardShadowModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .shadow(color: .black.opacity(0.03), radius: 2, y: 1)
            .shadow(color: .black.opacity(0.03), radius: 8, y: 4)
            .shadow(color: .black.opacity(0.05), radius: 16, y: 12)
            .shadow(color: .black.opacity(0.03), radius: 32, y: 20)
    }
}

extension View {
    func cardShadow() -> some View {
        modifier(CardShadowModifier())
    }
}
