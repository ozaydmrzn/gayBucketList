import SwiftUI

struct DeckView: View {
    @ObservedObject var state: AppState
    @State private var dragOffset: CGSize = .zero
    @State private var isFlipped = false
    @State private var isDragging = false
    @State private var showParticles = false
    @State private var particleOrigin: CGPoint = .zero
    @State private var isAnimating = false
    @State private var dealAnimationDone = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 8)

            // Card counter
            if !state.deck.isEmpty {
                Text("\(state.deck.count) card\(state.deck.count != 1 ? "s" : "") remaining")
                    .font(Theme.sans(12, weight: .medium))
                    .foregroundColor(Theme.textTertiary)
                    .tracking(0.8)
                    .padding(.bottom, 14)
            }

            // Card stack
            ZStack {
                if state.deck.isEmpty {
                    emptyState
                } else {
                    cardStack
                }
            }
            .frame(maxWidth: 320)
            .aspectRatio(2.8 / 4.2, contentMode: .fit)
            .frame(maxHeight: 480)

            Spacer(minLength: 8)

            // Swipe hints
            if !state.deck.isEmpty {
                swipeHints
                    .padding(.bottom, 8)
            }

            Spacer(minLength: 8)
        }
        .frame(maxWidth: .infinity)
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

    // MARK: - Card Stack

    private var cardStack: some View {
        ZStack {
            // Background cards
            ForEach(Array(state.deck.prefix(3).enumerated().reversed()), id: \.element.id) { index, card in
                if index > 0 {
                    CardView(card: card, isFlipped: .constant(false), interactive: false)
                        .scaleEffect(1.0 - CGFloat(index) * 0.06)
                        .offset(y: CGFloat(index) * 12)
                        .rotationEffect(.degrees(index == 1 ? -1.5 : 1.0))
                        .allowsHitTesting(false)
                }
            }

            // Top card (interactive)
            if let topCard = state.deck.first {
                ZStack {
                    CardView(card: topCard, isFlipped: $isFlipped, onAction: handleAction)

                    // Swipe overlays
                    swipeOverlays
                }
                .offset(dragOffset)
                .rotationEffect(.degrees(Double(dragOffset.width) * 0.07))
                .scaleEffect(isDragging ? 1.02 : 1.0)
                .animation(.interactiveSpring(), value: isDragging)
                .gesture(dragGesture)
                .onTapGesture {
                    guard !isDragging else { return }
                    withAnimation {
                        isFlipped.toggle()
                    }
                }
                .id(topCard.id) // Force view recreation on card change
                .transition(.asymmetric(
                    insertion: .scale(scale: 0.95).combined(with: .opacity).animation(.spring(response: 0.4, dampingFraction: 0.8)),
                    removal: .identity
                ))
            }
        }
    }

    // MARK: - Swipe Overlays

    private var swipeOverlays: some View {
        ZStack {
            // Dream (right)
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(Theme.accent, lineWidth: 2.5)
                .background(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .fill(Theme.accent.opacity(0.06))
                )
                .overlay(
                    Text("DREAM ✦")
                        .font(Theme.sans(14, weight: .bold))
                        .tracking(3)
                        .foregroundColor(Theme.accent)
                )
                .opacity(dreamOverlayOpacity)

            // Later (left)
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(Theme.textTertiary, lineWidth: 2.5)
                .background(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .fill(Color.black.opacity(0.03))
                )
                .overlay(
                    Text("LATER")
                        .font(Theme.sans(14, weight: .bold))
                        .tracking(3)
                        .foregroundColor(Theme.textTertiary)
                )
                .opacity(laterOverlayOpacity)

            // Lived (up)
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(Theme.sage, lineWidth: 2.5)
                .background(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .fill(Theme.sage.opacity(0.06))
                )
                .overlay(
                    Text("LIVED IT ✓")
                        .font(Theme.sans(14, weight: .bold))
                        .tracking(3)
                        .foregroundColor(Theme.sage)
                )
                .opacity(livedOverlayOpacity)
        }
        .allowsHitTesting(false)
    }

    // MARK: - Overlay Opacities

    private var dreamOverlayOpacity: Double {
        let r = max(dragOffset.width / 100, 0)
        let l = max(-dragOffset.width / 100, 0)
        let u = max(-dragOffset.height / 60, 0)
        return (r > l && r > u) ? min(r, 1) : 0
    }

    private var laterOverlayOpacity: Double {
        let r = max(dragOffset.width / 100, 0)
        let l = max(-dragOffset.width / 100, 0)
        let u = max(-dragOffset.height / 60, 0)
        return (l > r && l > u) ? min(l, 1) : 0
    }

    private var livedOverlayOpacity: Double {
        let r = max(dragOffset.width / 100, 0)
        let l = max(-dragOffset.width / 100, 0)
        let u = max(-dragOffset.height / 60, 0)
        return (u > 0.1 && u >= r && u >= l) ? min(u, 1) : 0
    }

    // MARK: - Drag Gesture

    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 15)
            .onChanged { value in
                isDragging = true
                dragOffset = CGSize(
                    width: value.translation.width,
                    height: min(value.translation.height, 10)
                )
            }
            .onEnded { value in
                let dx = value.translation.width
                let dy = value.translation.height

                if dx > 90 {
                    completeSwipe(.dream)
                } else if dx < -90 {
                    completeSwipe(.later)
                } else if dy < -55 {
                    completeSwipe(.lived)
                } else {
                    withAnimation(.spring(response: 0.45, dampingFraction: 0.65)) {
                        dragOffset = .zero
                    }
                }
                isDragging = false
            }
    }

    // MARK: - Actions

    private func handleAction(_ direction: SwipeDirection) {
        completeSwipe(direction)
    }

    private func completeSwipe(_ direction: SwipeDirection) {
        guard !isAnimating else { return }
        isAnimating = true

        let tx: CGFloat
        let ty: CGFloat

        switch direction {
        case .dream:
            tx = UIScreen.main.bounds.width
            ty = -30
        case .later:
            tx = -UIScreen.main.bounds.width
            ty = -30
        case .lived:
            tx = 0
            ty = -UIScreen.main.bounds.height
            // Get the card position for particles
            particleOrigin = CGPoint(
                x: UIScreen.main.bounds.width / 2,
                y: UIScreen.main.bounds.height / 2 - 40
            )
            showParticles = true
        }

        withAnimation(.easeOut(duration: 0.35)) {
            dragOffset = CGSize(width: tx, height: ty)
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            dragOffset = .zero
            isFlipped = false
            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                state.swipeCard(direction)
            }
            isAnimating = false
        }
    }

    // MARK: - Swipe Hints

    private var swipeHints: some View {
        HStack {
            Text("← later")
                .font(Theme.sans(10, weight: .medium))
                .tracking(1.5)
                .foregroundColor(Theme.textTertiary.opacity(0.5))
            Spacer()
            Text("↑ lived it")
                .font(Theme.sans(10, weight: .medium))
                .tracking(1.5)
                .foregroundColor(Theme.sage.opacity(0.5))
            Spacer()
            Text("dream →")
                .font(Theme.sans(10, weight: .medium))
                .tracking(1.5)
                .foregroundColor(Theme.textTertiary.opacity(0.5))
        }
        .padding(.horizontal, 36)
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(Theme.bgSubtleColor)
                    .frame(width: 56, height: 56)
                Text("✦")
                    .font(.system(size: 22))
                    .foregroundColor(Theme.textTertiary)
            }
            .padding(.bottom, 6)

            Text("You've seen them all")
                .font(Theme.serif(20, weight: .medium))
                .foregroundColor(Theme.text)

            Text("New dreams coming soon.\nCheck your lists — your journey awaits.")
                .font(Theme.sans(13))
                .foregroundColor(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(3)
        }
        .padding(40)
    }
}
