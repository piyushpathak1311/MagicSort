import SwiftUI

struct BottleView: View {
    let bottle: Bottle
    let isSelected: Bool
    let isShaking: Bool
    let isCapped: Bool
    var isLocked: Bool = false
    var lockKeyColor: SectionColor?
    var hiddenTopPourCount: Int = 0
    var isPouringSource: Bool = false
    let onTap: () -> Void

    @State private var showCapSparkle = false

    private let sectionHeight = BottleGeometry.sectionHeight

    var body: some View {
        Button(action: onTap) {
            ZStack(alignment: .top) {
                if isSelected || isPouringSource {
                    BottleShape()
                        .fill(
                            RadialGradient(
                                colors: [Color.white.opacity(0.14), Color.clear],
                                center: .center,
                                startRadius: 4,
                                endRadius: 42
                            )
                        )
                        .blur(radius: 4)
                        .allowsHitTesting(false)
                }

                glassShell

                SectionStackView(
                    bottle: bottle,
                    sectionHeight: sectionHeight,
                    hiddenTopCount: hiddenTopPourCount
                )
                .clipShape(BottleLiquidClipShape())

                glassHighlight

                if !isCapped {
                    bottleRim
                }

                capOverlay

                if isPouringSource {
                    pourHighlight
                }

                if isLocked, let lockKeyColor {
                    BottleLockOverlay(keyColor: lockKeyColor)
                }
            }
            .frame(width: BottleGeometry.bottleWidth, height: totalHeight)
        }
        .buttonStyle(.plain)
        .onChange(of: isCapped) { _, capped in
            if capped {
                triggerCapSparkle()
            } else {
                showCapSparkle = false
            }
        }
    }

    private var pourHighlight: some View {
        BottleShape()
            .stroke(Color.white.opacity(0.55), lineWidth: 2)
            .allowsHitTesting(false)
    }

    private var capOverlay: some View {
        ZStack {
            if showCapSparkle {
                CapSparkleBurst()
                    .offset(y: 2)
            }

            BottleCapView(isClosed: isCapped)
        }
        .frame(maxWidth: .infinity, alignment: .top)
    }

    private var totalHeight: CGFloat {
        CGFloat(bottle.capacity) * sectionHeight + BottleGeometry.neckExtraHeight
    }

    private var glassShell: some View {
        BottleShape()
            .fill(
                LinearGradient(
                    colors: [
                        Color.white.opacity(0.14),
                        Color.white.opacity(0.04),
                        Color(red: 0.45, green: 0.72, blue: 0.95).opacity(0.10)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay {
                BottleShape()
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                borderColor.opacity(0.85),
                                Color.white.opacity(0.35),
                                Color(red: 0.45, green: 0.72, blue: 0.95).opacity(0.45)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: isSelected || isPouringSource ? 2.2 : 1.5
                    )
            }
            .overlay(alignment: .bottom) {
                Ellipse()
                    .fill(Color(red: 0.45, green: 0.72, blue: 0.95).opacity(0.18))
                    .frame(width: 40, height: 10)
                    .offset(y: -3)
            }
    }

    private var glassHighlight: some View {
        BottleShape(insetAmount: 4)
            .stroke(
                LinearGradient(
                    colors: [Color.white.opacity(0.42), Color.clear],
                    startPoint: .topLeading,
                    endPoint: .center
                ),
                lineWidth: 1.2
            )
            .allowsHitTesting(false)
    }

    private var bottleRim: some View {
        Capsule()
            .fill(Color.white.opacity(0.42))
            .frame(width: 18, height: 3.5)
            .padding(.top, 1)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .allowsHitTesting(false)
    }

    private var borderColor: Color {
        if isPouringSource || isSelected { return Color.white.opacity(0.95) }
        return Color.white.opacity(0.50)
    }

    private func triggerCapSparkle() {
        showCapSparkle = true
        SoundManagerBridge.cap()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.75) {
            showCapSparkle = false
        }
    }
}

#Preview {
    HStack(spacing: 16) {
        BottleView(
            bottle: Bottle(sections: [
                Section(color: .yellow),
                Section(color: .orange, isHidden: true),
                Section(color: .red)
            ]),
            isSelected: false,
            isShaking: false,
            isCapped: false,
            onTap: {}
        )
        BottleView(
            bottle: Bottle(
                sections: [Section(color: .blue), Section(color: .green)],
                unlockKeyBottleID: UUID()
            ),
            isSelected: false,
            isShaking: false,
            isCapped: false,
            isLocked: true,
            lockKeyColor: .orange,
            onTap: {}
        )
    }
    .padding()
    .background(StarfieldBackground())
}
