import SwiftUI

// MARK: - Bottle frame reporting

struct BottleFrameKey: PreferenceKey {
    static var defaultValue: [UUID: CGRect] = [:]

    static func reduce(value: inout [UUID: CGRect], nextValue: () -> [UUID: CGRect]) {
        value.merge(nextValue()) { _, new in new }
    }
}

extension View {
    func reportBottleFrame(id: UUID, in space: CoordinateSpace) -> some View {
        background {
            GeometryReader { geometry in
                Color.clear.preference(
                    key: BottleFrameKey.self,
                    value: [id: geometry.frame(in: space)]
                )
            }
        }
    }
}

// MARK: - Pour stream (lightweight — single path, no blur)

struct PourStreamView: View {
    let color: SectionColor
    let from: CGPoint
    let to: CGPoint
    let progress: CGFloat

    var body: some View {
        Path { path in
            path.move(to: from)
            path.addLine(to: streamTip)
        }
        .stroke(
            color.swiftUIColor,
            style: StrokeStyle(lineWidth: 7, lineCap: .round)
        )
        .overlay {
            Path { path in
                path.move(to: from)
                path.addLine(to: streamTip)
            }
            .stroke(
                Color.white.opacity(0.35),
                style: StrokeStyle(lineWidth: 2, lineCap: .round)
            )
        }
    }

    private var streamTip: CGPoint {
        CGPoint(
            x: from.x + (to.x - from.x) * progress,
            y: from.y + (to.y - from.y) * progress
        )
    }
}

// MARK: - Bottle cap

struct BottleCapView: View {
    let isClosed: Bool

    var body: some View {
        VStack(spacing: 0) {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color(white: 0.60), Color(white: 0.34)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 13, height: 13)

            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(white: 0.54), Color(white: 0.26)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 26, height: 9)
        }
        .offset(y: isClosed ? 0 : -36)
        .opacity(isClosed ? 1 : 0)
        .scaleEffect(isClosed ? 1 : 0.65)
        .animation(.spring(response: 0.55, dampingFraction: 0.66), value: isClosed)
        .allowsHitTesting(false)
    }
}

struct CapSparkleBurst: View {
    private let particleCount = 10

    var body: some View {
        ZStack {
            ForEach(0..<particleCount, id: \.self) { index in
                CapSparkleParticle(index: index, total: particleCount)
            }
        }
        .frame(width: 56, height: 56)
        .allowsHitTesting(false)
    }
}

private struct CapSparkleParticle: View {
    let index: Int
    let total: Int
    @State private var expanded = false

    private var angle: Double { Double(index) / Double(total) * 360 }

    var body: some View {
        Image(systemName: index.isMultiple(of: 2) ? "sparkle" : "circle.fill")
            .font(index.isMultiple(of: 2) ? .caption : .system(size: 4))
            .foregroundStyle(index.isMultiple(of: 3) ? Color.yellow : Color.white)
            .offset(y: expanded ? -26 : -4)
            .scaleEffect(expanded ? 0.15 : 1.0)
            .opacity(expanded ? 0 : 1)
            .rotationEffect(.degrees(angle))
            .onAppear {
                withAnimation(.easeOut(duration: 0.7).delay(Double(index) * 0.025)) {
                    expanded = true
                }
            }
    }
}

// MARK: - Pour animation overlay

struct PourAnimationOverlay: View {
    let transaction: PourTransaction
    let sourcePourPose: BottlePourPose
    let from: CGPoint
    let to: CGPoint

    var body: some View {
        PourStreamView(
            color: transaction.color,
            from: from,
            to: to,
            progress: sourcePourPose.streamProgress
        )
        .allowsHitTesting(false)
    }
}
