import SwiftUI

struct DreamsView: View {
    @ObservedObject var state: AppState
    @State private var showParticles = false
    @State private var particleOrigin: CGPoint = .zero

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                // Header
                VStack(alignment: .leading, spacing: 3) {
                    Text("My Dreams")
                        .font(Theme.serif(30))
                        .foregroundColor(Theme.text)

                    HStack(spacing: 0) {
                        Text("\(state.dreams.count)")
                            .font(Theme.sans(13, weight: .semibold))
                            .foregroundColor(Theme.accent)
                        Text(" dream\(state.dreams.count != 1 ? "s" : "") waiting for you")
                            .font(Theme.sans(13))
                            .foregroundColor(Theme.textSecondary)
                    }
                }
                .padding(.horizontal, 22)
                .padding(.top, 8)
                .padding(.bottom, 18)

                if state.dreams.isEmpty {
                    emptyState
                } else {
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(state.dreams) { card in
                            DreamCardCell(card: card) { action in
                                handleAction(card: card, action: action)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                }
            }
        }
        .overlay {
            if showParticles {
                ParticleEffectView(origin: particleOrigin)
                    .allowsHitTesting(false)
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.3) {
                            showParticles = false
                        }
                    }
            }
        }
    }

    private func handleAction(card: BucketListCard, action: DreamAction) {
        switch action {
        case .complete:
            particleOrigin = CGPoint(x: UIScreen.main.bounds.width / 2, y: UIScreen.main.bounds.height / 2)
            showParticles = true
            withAnimation(.spring(response: 0.35)) {
                state.moveCard(id: card.id, from: .dreams, to: .lived)
            }
        case .remove:
            withAnimation(.spring(response: 0.35)) {
                state.moveCard(id: card.id, from: .dreams, to: .later)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(Theme.bgSubtleColor)
                    .frame(width: 56, height: 56)
                Text("◇")
                    .font(.system(size: 22))
                    .foregroundColor(Theme.textTertiary)
            }
            .padding(.bottom, 6)
            Text("No dreams yet")
                .font(Theme.serif(20, weight: .medium))
                .foregroundColor(Theme.text)
            Text("Swipe right on cards to\nadd your dreams")
                .font(Theme.sans(13))
                .foregroundColor(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(3)
        }
        .frame(maxWidth: .infinity)
        .padding(60)
    }
}

enum DreamAction {
    case complete, remove
}

struct DreamCardCell: View {
    let card: BucketListCard
    let onAction: (DreamAction) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Art area
            CardArtView(card: card, compact: true)
                .frame(height: 80)
                .clipShape(UnevenRoundedRectangle(topLeadingRadius: 20, bottomLeadingRadius: 0, bottomTrailingRadius: 0, topTrailingRadius: 20))

            VStack(alignment: .leading, spacing: 6) {
                Text(card.category.label)
                    .font(Theme.sans(8, weight: .semibold))
                    .tracking(1.8)
                    .foregroundColor(Theme.categoryColor(card.category))

                Text(card.title)
                    .font(Theme.serif(14, weight: .medium))
                    .foregroundColor(Theme.text)
                    .lineLimit(3)
                    .lineSpacing(2)

                Text(card.location.uppercased())
                    .font(Theme.sans(9, weight: .medium))
                    .tracking(1)
                    .foregroundColor(Theme.textTertiary)

                HStack(spacing: 6) {
                    Button {
                        onAction(.complete)
                    } label: {
                        Text("Done ✓")
                            .font(Theme.sans(10, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 7)
                            .background(Theme.sage)
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    }
                    .buttonStyle(.plain)

                    Button {
                        onAction(.remove)
                    } label: {
                        Text("Skip")
                            .font(Theme.sans(10, weight: .semibold))
                            .foregroundColor(Theme.textSecondary)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 7)
                            .background(Theme.bgSubtleColor)
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 4)
            }
            .padding(.horizontal, 14)
            .padding(.top, 6)
            .padding(.bottom, 14)
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color.black.opacity(0.04), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.03), radius: 4, y: 2)
        .shadow(color: .black.opacity(0.03), radius: 10, y: 6)
    }
}
