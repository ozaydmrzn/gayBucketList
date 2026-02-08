import SwiftUI

struct LivedView: View {
    @ObservedObject var state: AppState

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                // Header
                VStack(alignment: .leading, spacing: 3) {
                    Text("Lived It")
                        .font(Theme.serif(30))
                        .foregroundColor(Theme.text)

                    HStack(spacing: 0) {
                        Text("\(state.lived.count)")
                            .font(Theme.sans(13, weight: .semibold))
                            .foregroundColor(Theme.accent)
                        Text(" experience\(state.lived.count != 1 ? "s" : "") lived")
                            .font(Theme.sans(13))
                            .foregroundColor(Theme.textSecondary)
                    }
                }
                .padding(.horizontal, 22)
                .padding(.top, 8)
                .padding(.bottom, 18)

                if state.lived.isEmpty {
                    emptyState
                } else {
                    VStack(spacing: 10) {
                        ForEach(state.lived) { card in
                            LivedCardCell(card: card)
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
                Text("✓")
                    .font(.system(size: 22, weight: .medium))
                    .foregroundColor(Theme.textTertiary)
            }
            .padding(.bottom, 6)
            Text("Nothing yet")
                .font(Theme.serif(20, weight: .medium))
                .foregroundColor(Theme.text)
            Text("Swipe up on cards you've\nalready experienced")
                .font(Theme.sans(13))
                .foregroundColor(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(3)
        }
        .frame(maxWidth: .infinity)
        .padding(60)
    }
}

struct LivedCardCell: View {
    let card: BucketListCard

    var body: some View {
        HStack(spacing: 14) {
            // Stamp
            ZStack {
                Circle()
                    .fill(Theme.sageSoft)
                    .frame(width: 40, height: 40)
                    .overlay(
                        Circle()
                            .stroke(Theme.sage.opacity(0.2), lineWidth: 1.5)
                    )

                Image(systemName: "checkmark")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Theme.sage)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(card.category.label)
                    .font(Theme.sans(8, weight: .semibold))
                    .tracking(1.8)
                    .foregroundColor(Theme.categoryColor(card.category))

                Text(card.title)
                    .font(Theme.serif(16, weight: .medium))
                    .foregroundColor(Theme.text)
                    .lineSpacing(2)

                Text(card.location.uppercased())
                    .font(Theme.sans(9.5, weight: .medium))
                    .tracking(1)
                    .foregroundColor(Theme.textTertiary)
                    .padding(.top, 1)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.black.opacity(0.04), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.02), radius: 4, y: 2)
        .shadow(color: .black.opacity(0.03), radius: 10, y: 6)
    }
}
