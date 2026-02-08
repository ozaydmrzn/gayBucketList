import SwiftUI

struct CardView: View {
    let card: BucketListCard
    @Binding var isFlipped: Bool
    var onAction: ((SwipeDirection) -> Void)?
    var interactive: Bool = true

    var body: some View {
        ZStack {
            // Front face
            CardFrontView(card: card)
                .opacity(isFlipped ? 0 : 1)

            // Back face (mirrored so text reads correctly when rotated)
            CardBackView(card: card, onAction: onAction)
                .scaleEffect(x: -1, y: 1)
                .opacity(isFlipped ? 1 : 0)
        }
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(Color.white)
                .cardShadow()
        )
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(Color.black.opacity(0.04), lineWidth: 1)
        )
        .rotation3DEffect(
            .degrees(isFlipped ? 180 : 0),
            axis: (x: 0.0, y: 1.0, z: 0.0),
            perspective: 0.4
        )
        .animation(.spring(response: 0.55, dampingFraction: 0.78), value: isFlipped)
    }
}

// MARK: - Card Front

struct CardFrontView: View {
    let card: BucketListCard

    var body: some View {
        VStack(spacing: 0) {
            // Art area
            ZStack(alignment: .bottom) {
                CardArtView(card: card)

                // Curved white separator
                CurvedSeparator()
                    .fill(Color.white)
                    .frame(height: 28)
                    .offset(y: 2)
            }
            .frame(maxHeight: .infinity)
            .layoutPriority(1.15)

            // Text area
            VStack(alignment: .leading, spacing: 0) {
                // Category tag
                CategoryTag(category: card.category)
                    .padding(.bottom, 10)

                // Title
                Text(card.title)
                    .font(Theme.serif(23))
                    .foregroundColor(Theme.text)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 8)

                Spacer(minLength: 4)

                // Location
                Text(card.location.uppercased())
                    .font(Theme.sans(11, weight: .medium))
                    .tracking(1.5)
                    .foregroundColor(Theme.textTertiary)

                // Flip hint
                HStack {
                    Spacer()
                    Text("tap to flip →")
                        .font(Theme.sans(10))
                        .foregroundColor(Theme.textTertiary.opacity(0.5))
                }
                .padding(.top, 8)
            }
            .padding(.horizontal, 24)
            .padding(.top, 2)
            .padding(.bottom, 18)
            .frame(maxHeight: .infinity)
            .layoutPriority(0.85)
        }
        .background(Color.white)
    }
}

// MARK: - Card Back

struct CardBackView: View {
    let card: BucketListCard
    var onAction: ((SwipeDirection) -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            CategoryTag(category: card.category)
                .padding(.bottom, 14)

            Text(card.title)
                .font(Theme.serif(20))
                .foregroundColor(Theme.text)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 14)

            Text(card.description)
                .font(Theme.sans(14.5))
                .foregroundColor(Theme.textSecondary)
                .lineSpacing(5)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 12)

            // Divider
            Rectangle()
                .fill(Color.black.opacity(0.06))
                .frame(width: 28, height: 2)
                .cornerRadius(1)
                .padding(.vertical, 10)

            // Tip
            HStack(alignment: .top, spacing: 4) {
                Text("✦")
                    .font(.system(size: 12))
                    .foregroundColor(Theme.accent)
                Text(card.tip)
                    .font(Theme.sans(12.5).italic())
                    .foregroundColor(Theme.textTertiary)
                    .lineSpacing(3)
            }

            // Location
            Text(card.location.uppercased())
                .font(Theme.sans(10, weight: .semibold))
                .tracking(2)
                .foregroundColor(Theme.textTertiary)
                .padding(.top, 12)

            // Action buttons
            if let onAction = onAction {
                HStack(spacing: 8) {
                    ActionButton(label: "Later", style: .skip) {
                        onAction(.later)
                    }
                    ActionButton(label: "Dream ✦", style: .dream) {
                        onAction(.dream)
                    }
                    ActionButton(label: "Lived It", style: .lived) {
                        onAction(.lived)
                    }
                }
                .padding(.top, 14)
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Theme.categorySofter(card.category))
    }
}

// MARK: - Reusable Components

struct CategoryTag: View {
    let category: CardCategory

    var body: some View {
        HStack(spacing: 5) {
            Circle()
                .fill(Theme.categoryColor(category))
                .frame(width: 5, height: 5)
            Text(category.label)
                .font(Theme.sans(9.5, weight: .semibold))
                .tracking(2)
                .foregroundColor(Theme.categoryColor(category))
        }
        .padding(.horizontal, 11)
        .padding(.vertical, 5)
        .background(Theme.categorySoft(category))
        .clipShape(Capsule())
    }
}

enum ActionButtonStyle {
    case skip, dream, lived
}

struct ActionButton: View {
    let label: String
    let style: ActionButtonStyle
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(Theme.sans(12, weight: .semibold))
                .tracking(0.3)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(background)
                .foregroundColor(foreground)
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(borderColor, lineWidth: style == .dream ? 1 : 0)
                )
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var background: Color {
        switch style {
        case .skip: return Theme.bgSubtleColor
        case .dream: return Theme.accent.opacity(0.08)
        case .lived: return Theme.accent
        }
    }

    private var foreground: Color {
        switch style {
        case .skip: return Theme.textSecondary
        case .dream: return Theme.accent
        case .lived: return .white
        }
    }

    private var borderColor: Color {
        style == .dream ? Theme.accent.opacity(0.15) : .clear
    }
}
