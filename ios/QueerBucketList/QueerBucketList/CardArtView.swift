import SwiftUI

struct CardArtView: View {
    let card: BucketListCard
    var compact: Bool = false

    var body: some View {
        ZStack {
            // Base gradient layer
            Canvas { context, size in
                drawArt(context: context, size: size, card: card)
            }

            // Category symbol
            if !compact {
                Text(card.category.symbol)
                    .font(.system(size: compact ? 28 : 48, weight: .light))
                    .foregroundColor(.white.opacity(0.18))
            }
        }
    }

    private func drawArt(context: GraphicsContext, size: CGSize, card: BucketListCard) {
        let w = size.width
        let h = size.height
        let id = card.id

        let palette = artPalette(for: card.category)

        // Background base
        let baseRect = CGRect(origin: .zero, size: size)
        let baseGradient = Gradient(colors: [palette.bg1, palette.bg2])
        _ = Angle.degrees(110 + sr(id, 13) * 80)
        context.fill(
            Path(baseRect),
            with: .linearGradient(baseGradient, startPoint: .zero, endPoint: CGPoint(x: w, y: h))
        )

        // Blob 1
        let r1x = (0.15 + sr(id, 3) * 0.55) * w
        let r1y = (0.15 + sr(id, 4) * 0.55) * h
        let r1w = (0.35 + sr(id, 1) * 0.30) * w
        let r1h = (0.35 + sr(id, 2) * 0.30) * h
        drawBlob(context: context, center: CGPoint(x: r1x, y: r1y), radiusX: r1w, radiusY: r1h, color: palette.c1)

        // Blob 2
        let r2x = (0.35 + sr(id, 7) * 0.45) * w
        let r2y = (0.25 + sr(id, 8) * 0.50) * h
        let r2w = (0.28 + sr(id, 5) * 0.35) * w
        let r2h = (0.28 + sr(id, 6) * 0.35) * h
        drawBlob(context: context, center: CGPoint(x: r2x, y: r2y), radiusX: r2w, radiusY: r2h, color: palette.c2)

        // Blob 3
        let r3x = (0.55 + sr(id, 11) * 0.35) * w
        let r3y = (0.45 + sr(id, 12) * 0.35) * h
        let r3w = (0.30 + sr(id, 9) * 0.25) * w
        let r3h = (0.30 + sr(id, 10) * 0.25) * h
        drawBlob(context: context, center: CGPoint(x: r3x, y: r3y), radiusX: r3w, radiusY: r3h, color: palette.c3)
    }

    private func drawBlob(context: GraphicsContext, center: CGPoint, radiusX: CGFloat, radiusY: CGFloat, color: Color) {
        let rect = CGRect(
            x: center.x - radiusX,
            y: center.y - radiusY,
            width: radiusX * 2,
            height: radiusY * 2
        )
        let path = Path(ellipseIn: rect)
        let gradient = Gradient(colors: [color, color.opacity(0)])
        context.fill(path, with: .radialGradient(gradient, center: center, startRadius: 0, endRadius: max(radiusX, radiusY)))
    }

    // Seeded pseudo-random
    private func sr(_ seed: Int, _ n: Int) -> CGFloat {
        let x = sin(Double(seed) * 127.1 + Double(n) * 311.7) * 43758.5453
        return CGFloat(x - x.rounded(.down))
    }

    // Category art palettes
    struct ArtPalette {
        let c1, c2, c3, bg1, bg2: Color
    }

    private func artPalette(for category: CardCategory) -> ArtPalette {
        switch category {
        case .travel:
            return ArtPalette(
                c1: Color(hex: "4A8EC9").opacity(0.45),
                c2: Color(hex: "6BB5E0").opacity(0.35),
                c3: Color(hex: "F4B078").opacity(0.25),
                bg1: Color(hex: "E3EEF8"),
                bg2: Color(hex: "FFF2E4")
            )
        case .romance:
            return ArtPalette(
                c1: Color(hex: "D4728A").opacity(0.42),
                c2: Color(hex: "F0A0B0").opacity(0.32),
                c3: Color(hex: "FDDCDE").opacity(0.22),
                bg1: Color(hex: "FFF0F4"),
                bg2: Color(hex: "FDE8E0")
            )
        case .nightlife:
            return ArtPalette(
                c1: Color(hex: "8E6CC9").opacity(0.42),
                c2: Color(hex: "B894E6").opacity(0.32),
                c3: Color(hex: "D4B8F0").opacity(0.22),
                bg1: Color(hex: "F0EAF8"),
                bg2: Color(hex: "FDE8F0")
            )
        case .milestones:
            return ArtPalette(
                c1: Color(hex: "D4A24C").opacity(0.42),
                c2: Color(hex: "F4C17A").opacity(0.32),
                c3: Color(hex: "FDE088").opacity(0.22),
                bg1: Color(hex: "FFF8EA"),
                bg2: Color(hex: "FFFAEE")
            )
        case .culture:
            return ArtPalette(
                c1: Color(hex: "4CA88E").opacity(0.42),
                c2: Color(hex: "7DD4BD").opacity(0.32),
                c3: Color(hex: "A0E8D0").opacity(0.22),
                bg1: Color(hex: "ECF8F3"),
                bg2: Color(hex: "E5F5F0")
            )
        }
    }
}

// Curved separator shape
struct CurvedSeparator: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: -rect.width * 0.05, y: 0))
        path.addQuadCurve(
            to: CGPoint(x: rect.width * 1.05, y: 0),
            control: CGPoint(x: rect.width / 2, y: rect.height)
        )
        path.addLine(to: CGPoint(x: rect.width * 1.05, y: rect.height))
        path.addLine(to: CGPoint(x: -rect.width * 0.05, y: rect.height))
        path.closeSubpath()
        return path
    }
}
