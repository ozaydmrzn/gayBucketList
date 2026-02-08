import SwiftUI

struct Particle: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var targetX: CGFloat
    var targetY: CGFloat
    var size: CGFloat
    var color: Color
    var opacity: Double
    var duration: Double
}

struct ParticleEffectView: View {
    let origin: CGPoint
    @State private var particles: [Particle] = []
    @State private var animate = false

    var body: some View {
        ZStack {
            ForEach(particles) { particle in
                Circle()
                    .fill(particle.color)
                    .frame(width: particle.size, height: particle.size)
                    .position(
                        x: animate ? particle.targetX : particle.x,
                        y: animate ? particle.targetY : particle.y
                    )
                    .opacity(animate ? 0 : particle.opacity)
                    .scaleEffect(animate ? 0.3 : 1)
            }
        }
        .allowsHitTesting(false)
        .onAppear {
            generateParticles()
            withAnimation(.easeOut(duration: 1.0)) {
                animate = true
            }
        }
    }

    private func generateParticles() {
        let colors = Theme.particleColors
        particles = (0..<30).map { _ in
            Particle(
                x: origin.x + CGFloat.random(in: -60...60),
                y: origin.y + CGFloat.random(in: -30...30),
                targetX: origin.x + CGFloat.random(in: -120...120),
                targetY: origin.y + CGFloat.random(in: -200 ... -60),
                size: CGFloat.random(in: 4...8),
                color: colors.randomElement() ?? Theme.accent,
                opacity: Double.random(in: 0.5...1.0),
                duration: Double.random(in: 0.6...1.2)
            )
        }
    }
}

// Reusable particle overlay modifier
struct ParticleOverlay: ViewModifier {
    let isActive: Bool
    let origin: CGPoint

    @State private var showParticles = false

    func body(content: Content) -> some View {
        content
            .overlay {
                if showParticles {
                    ParticleEffectView(origin: origin)
                        .onAppear {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                                showParticles = false
                            }
                        }
                }
            }
            .onChange(of: isActive) { newValue in
                if newValue {
                    showParticles = true
                }
            }
    }
}
