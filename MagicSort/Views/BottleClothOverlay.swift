import SwiftUI

struct MiniBottleIcon: View {
    let color: SectionColor

    var body: some View {
        ZStack(alignment: .bottom) {
            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(Color.white.opacity(0.25))
                .frame(width: 16, height: 28)
                .overlay(alignment: .top) {
                    RoundedRectangle(cornerRadius: 1, style: .continuous)
                        .fill(Color.white.opacity(0.35))
                        .frame(width: 7, height: 5)
                        .offset(y: -3)
                }

            RoundedRectangle(cornerRadius: 1, style: .continuous)
                .fill(color.swiftUIColor)
                .frame(width: 12, height: 16)
                .padding(.bottom, 2)
        }
        .shadow(color: .black.opacity(0.25), radius: 2, y: 1)
    }
}

struct BottleClothOverlay: View {
    let keyColor: SectionColor

    var body: some View {
        ZStack {
            BottleClothCoverShape()
                .fill(
                    LinearGradient(
                        colors: [GameTheme.clothPinkTop, GameTheme.clothPinkBottom],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay {
                    BottleClothCoverShape()
                        .stroke(Color.white.opacity(0.22), lineWidth: 0.8)
                }

            MiniBottleIcon(color: keyColor)
                .offset(y: -8)

            VStack {
                Spacer()
                Ellipse()
                    .fill(Color.black.opacity(0.12))
                    .frame(height: 8)
                    .padding(.horizontal, 8)
                    .padding(.bottom, 2)
            }
        }
        .allowsHitTesting(false)
    }
}

struct BottleLockOverlay: View {
    let keyColor: SectionColor

    var body: some View {
        BottleClothOverlay(keyColor: keyColor)
    }
}
