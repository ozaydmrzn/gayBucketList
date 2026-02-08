import SwiftUI

struct WelcomeView: View {
    let onBegin: () -> Void
    @State private var appear = false

    var body: some View {
        ZStack {
            // Background with soft gradient
            LinearGradient(
                colors: [
                    Color(hex: "FAF6F1"),
                    Color(hex: "FFF5EE"),
                    Color(hex: "F5F0FA"),
                    Color(hex: "FAF6F1")
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            // Floating orbs
            Circle()
                .fill(Theme.accent.opacity(0.06))
                .frame(width: 200, height: 200)
                .blur(radius: 40)
                .offset(x: -80, y: -180)
                .scaleEffect(appear ? 1.05 : 1.0)
                .animation(.easeInOut(duration: 4).repeatForever(autoreverses: true), value: appear)

            Circle()
                .fill(Theme.sage.opacity(0.05))
                .frame(width: 160, height: 160)
                .blur(radius: 35)
                .offset(x: 90, y: 120)
                .scaleEffect(appear ? 0.95 : 1.0)
                .animation(.easeInOut(duration: 5).repeatForever(autoreverses: true).delay(1), value: appear)

            Circle()
                .fill(Theme.gold.opacity(0.04))
                .frame(width: 120, height: 120)
                .blur(radius: 30)
                .offset(x: 30, y: -40)
                .scaleEffect(appear ? 1.08 : 1.0)
                .animation(.easeInOut(duration: 6).repeatForever(autoreverses: true).delay(2), value: appear)

            // Content
            VStack(spacing: 0) {
                Spacer()

                // Icon
                ZStack {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 72, height: 72)
                        .shadow(color: Theme.accent.opacity(0.15), radius: 24, y: 4)
                        .shadow(color: Color.black.opacity(0.03), radius: 1, y: 0)

                    Text("✦")
                        .font(.system(size: 26))
                        .foregroundColor(Theme.accent)
                }
                .padding(.bottom, 32)
                .scaleEffect(appear ? 1 : 0.8)
                .opacity(appear ? 1 : 0)
                .animation(.spring(response: 0.7, dampingFraction: 0.7).delay(0.1), value: appear)

                // Label
                Text("QUEER BUCKET LIST")
                    .font(Theme.sans(10.5, weight: .semibold))
                    .tracking(4)
                    .foregroundColor(Theme.textSecondary)
                    .padding(.bottom, 14)
                    .opacity(appear ? 1 : 0)
                    .offset(y: appear ? 0 : 10)
                    .animation(.easeOut(duration: 0.6).delay(0.3), value: appear)

                // Heading
                Text("Your dreams,\none card at a time")
                    .font(Theme.serif(28, weight: .medium))
                    .italic()
                    .foregroundColor(Theme.text)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.bottom, 10)
                    .opacity(appear ? 1 : 0)
                    .offset(y: appear ? 0 : 12)
                    .animation(.easeOut(duration: 0.6).delay(0.45), value: appear)

                // Subtitle
                Text("Swipe through experiences you\nnever knew you needed")
                    .font(Theme.sans(14))
                    .foregroundColor(Theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
                    .padding(.bottom, 44)
                    .opacity(appear ? 1 : 0)
                    .offset(y: appear ? 0 : 10)
                    .animation(.easeOut(duration: 0.6).delay(0.6), value: appear)

                // Begin button
                Button(action: onBegin) {
                    Text("BEGIN")
                        .font(Theme.sans(13, weight: .semibold))
                        .tracking(2)
                        .foregroundColor(.white)
                        .padding(.horizontal, 44)
                        .padding(.vertical, 16)
                        .background(
                            Capsule()
                                .fill(Theme.accent)
                                .shadow(color: Theme.accent.opacity(0.3), radius: 20, y: 6)
                        )
                }
                .buttonStyle(.plain)
                .scaleEffect(appear ? 1 : 0.9)
                .opacity(appear ? 1 : 0)
                .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.8), value: appear)

                Spacer()
            }
            .padding(36)
        }
        .onAppear {
            appear = true
        }
    }
}
