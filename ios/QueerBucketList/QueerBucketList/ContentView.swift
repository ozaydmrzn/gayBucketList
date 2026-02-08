import SwiftUI

struct ContentView: View {
    @StateObject private var state = AppState()
    @State private var showWelcome = true

    var body: some View {
        ZStack {
            Theme.bgColor.ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                headerView

                // Content
                ZStack {
                    DeckView(state: state)
                        .opacity(state.currentTab == .deck ? 1 : 0)
                        .zIndex(state.currentTab == .deck ? 1 : 0)

                    DreamsView(state: state)
                        .opacity(state.currentTab == .dreams ? 1 : 0)
                        .zIndex(state.currentTab == .dreams ? 1 : 0)

                    LivedView(state: state)
                        .opacity(state.currentTab == .lived ? 1 : 0)
                        .zIndex(state.currentTab == .lived ? 1 : 0)

                    LaterView(state: state)
                        .opacity(state.currentTab == .later ? 1 : 0)
                        .zIndex(state.currentTab == .later ? 1 : 0)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .animation(.easeInOut(duration: 0.25), value: state.currentTab)

                // Floating Tab Bar
                floatingTabBar
            }

            // Welcome overlay
            if showWelcome && !state.hasSeenWelcome {
                WelcomeView {
                    withAnimation(.easeOut(duration: 0.5)) {
                        state.hasSeenWelcome = true
                        state.save()
                        showWelcome = false
                    }
                }
                .transition(.opacity.combined(with: .scale(scale: 1.03)))
                .zIndex(100)
            }
        }
        .onAppear {
            showWelcome = !state.hasSeenWelcome
        }
    }

    // MARK: - Header

    private var headerView: some View {
        HStack(spacing: 8) {
            Text("✦")
                .font(.system(size: 12))
                .foregroundColor(Theme.accent)
            Text("QUEER BUCKET LIST")
                .font(Theme.sans(10.5, weight: .semibold))
                .tracking(3.5)
                .foregroundColor(Theme.textSecondary)
        }
        .padding(.vertical, 12)
    }

    // MARK: - Floating Tab Bar

    private var floatingTabBar: some View {
        HStack(spacing: 4) {
            tabButton(tab: .deck, icon: "square.stack.3d.up", label: "Deck")
            tabButton(tab: .dreams, icon: "star", label: "Dreams", badge: state.dreams.count > 0)
            tabButton(tab: .lived, icon: "checkmark.circle", label: "Lived", badge: state.lived.count > 0)
            tabButton(tab: .later, icon: "clock", label: "Later")
        }
        .padding(5)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.04), radius: 16, y: 4)
                .shadow(color: .black.opacity(0.02), radius: 1, y: 0)
        )
        .padding(.horizontal, 20)
        .padding(.bottom, 8)
    }

    private func tabButton(tab: AppTab, icon: String, label: String, badge: Bool = false) -> some View {
        Button {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                state.currentTab = tab
            }
        } label: {
            VStack(spacing: 3) {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: icon)
                        .font(.system(size: 17, weight: .medium))

                    if badge && state.currentTab != tab {
                        Circle()
                            .fill(Theme.accent)
                            .frame(width: 5, height: 5)
                            .offset(x: 3, y: -2)
                    }
                }

                Text(label.uppercased())
                    .font(Theme.sans(9, weight: .semibold))
                    .tracking(0.6)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 9)
            .padding(.horizontal, 4)
            .foregroundColor(state.currentTab == tab ? .white : Theme.textTertiary)
            .background(
                Group {
                    if state.currentTab == tab {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(Theme.accent)
                            .shadow(color: Theme.accent.opacity(0.25), radius: 12, y: 3)
                    }
                }
            )
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.4, dampingFraction: 0.75), value: state.currentTab)
    }
}
