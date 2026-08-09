import SwiftUI

struct StarfieldBackground: View {
    private let stars: [Star] = (0..<90).map { _ in Star.random() }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [GameTheme.spaceTop, GameTheme.spaceBottom],
                startPoint: .top,
                endPoint: .bottom
            )

            RadialGradient(
                colors: [
                    Color(red: 0.42, green: 0.18, blue: 0.52).opacity(0.18),
                    Color.clear
                ],
                center: .topLeading,
                startRadius: 20,
                endRadius: 280
            )

            RadialGradient(
                colors: [
                    Color(red: 0.18, green: 0.28, blue: 0.62).opacity(0.16),
                    Color.clear
                ],
                center: .bottomTrailing,
                startRadius: 10,
                endRadius: 260
            )

            Canvas { context, size in
                for star in stars {
                    let point = CGPoint(x: star.x * size.width, y: star.y * size.height)
                    let diameter = star.size
                    let rect = CGRect(
                        x: point.x - diameter / 2,
                        y: point.y - diameter / 2,
                        width: diameter,
                        height: diameter
                    )
                    context.fill(
                        Path(ellipseIn: rect),
                        with: .color(.white.opacity(star.opacity))
                    )
                }
            }
        }
        .ignoresSafeArea()
    }

    private struct Star {
        let x: CGFloat
        let y: CGFloat
        let size: CGFloat
        let opacity: Double

        static func random() -> Star {
            Star(
                x: .random(in: 0...1),
                y: .random(in: 0...1),
                size: .random(in: 1...2.8),
                opacity: .random(in: 0.25...0.9)
            )
        }
    }
}
