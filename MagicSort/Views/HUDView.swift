import SwiftUI

struct HUDView: View {
    let levelIndex: Int
    let moveCount: Int
    let onBack: () -> Void

    @State private var soundEnabled = SoundManager.shared.isEnabled

    private var difficulty: LevelDifficulty {
        GameTheme.difficulty(for: levelIndex)
    }

    var body: some View {
        ZStack {
            HStack {
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.9))
                        .padding(10)
                        .background(Circle().fill(Color.white.opacity(0.08)))
                }
                .buttonStyle(.plain)

                Spacer()
            }

            levelBadge

            HStack {
                Spacer()

                Button {
                    soundEnabled.toggle()
                    SoundManager.shared.isEnabled = soundEnabled
                    if soundEnabled { SoundManagerBridge.selection() }
                } label: {
                    Image(systemName: soundEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(.white)
                        .padding(11)
                        .background(
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color(red: 0.48, green: 0.28, blue: 0.82),
                                            Color(red: 0.32, green: 0.16, blue: 0.62)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .overlay {
                                    Circle()
                                        .strokeBorder(Color.white.opacity(0.25), lineWidth: 1)
                                }
                        )
                        .shadow(color: Color.purple.opacity(0.35), radius: 8, y: 3)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 4)
        .padding(.bottom, 8)
    }

    private var levelBadge: some View {
        VStack(spacing: 4) {
            if difficulty.skullCount > 0 {
                HStack(spacing: 4) {
                    ForEach(0..<difficulty.skullCount, id: \.self) { _ in
                        Text("💀")
                            .font(.caption)
                    }
                }
            }

            HStack(spacing: 0) {
                Text("Level \(levelIndex)")
                    .font(.headline.bold())
                    .foregroundStyle(.white)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 8)
                    .background(GameTheme.levelRed)

                Text("\(moveCount)")
                    .font(.caption.bold())
                    .foregroundStyle(.white.opacity(0.92))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(GameTheme.levelBlue)
            }
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.28), lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.3), radius: 8, y: 4)

            if let label = difficulty.label {
                Text(label)
                    .font(.caption2.bold())
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 3)
                    .background(Capsule().fill(GameTheme.superHardRed))
            }
        }
    }
}
