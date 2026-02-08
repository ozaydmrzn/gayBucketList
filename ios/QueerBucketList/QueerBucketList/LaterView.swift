import SwiftUI

struct LaterView: View {
    @ObservedObject var state: AppState

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                // Header
                VStack(alignment: .leading, spacing: 3) {
                    Text("Maybe Later")
                        .font(Theme.serif(30))
                        .foregroundColor(Theme.text)

                    HStack(spacing: 0) {
                        Text("\(state.later.count)")
                            .font(Theme.sans(13, weight: .semibold))
                            .foregroundColor(Theme.accent)
                        Text(" card\(state.later.count != 1 ? "s" : "") skipped")
                            .font(Theme.sans(13))
                            .foregroundColor(Theme.textSecondary)
                    }
                }
                .padding(.horizontal, 22)
                .padding(.top, 8)
                .padding(.bottom, 18)

                if state.later.isEmpty {
                    emptyState
                } else {
                    VStack(spacing: 2) {
                        ForEach(state.later) { card in
                            LaterItemRow(card: card) {
                                withAnimation(.spring(response: 0.35)) {
                                    state.moveCard(id: card.id, from: .later, to: .deck)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(Theme.bgSubtleColor)
                    .frame(width: 56, height: 56)
                Text("↺")
                    .font(.system(size: 22))
                    .foregroundColor(Theme.textTertiary)
            }
            .padding(.bottom, 6)
            Text("Nothing skipped")
                .font(Theme.serif(20, weight: .medium))
                .foregroundColor(Theme.text)
            Text("Cards you skip will appear here")
                .font(Theme.sans(13))
                .foregroundColor(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(3)
        }
        .frame(maxWidth: .infinity)
        .padding(60)
    }
}

struct LaterItemRow: View {
    let card: BucketListCard
    let onRestore: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(Theme.categoryColor(card.category).opacity(0.5))
                .frame(width: 7, height: 7)

            Text(card.title)
                .font(Theme.sans(14))
                .foregroundColor(Theme.textSecondary)
                .lineLimit(2)

            Spacer()

            Button(action: onRestore) {
                Text("Restore")
                    .font(Theme.sans(10, weight: .semibold))
                    .tracking(0.3)
                    .foregroundColor(Theme.textSecondary)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 7)
                    .background(Theme.bgSubtleColor)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 2)
        .overlay(
            Rectangle()
                .fill(Color.black.opacity(0.04))
                .frame(height: 1),
            alignment: .bottom
        )
    }
}
