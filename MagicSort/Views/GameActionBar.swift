import SwiftUI

struct GameActionBar: View {
    let canUndo: Bool
    let canAddBottle: Bool
    let onUndo: () -> Void
    let onRestart: () -> Void
    let onAddBottle: () -> Void

    var body: some View {
        HStack(spacing: 24) {
            actionButton(
                icon: "arrow.uturn.backward",
                badge: canUndo ? "∞" : nil,
                isEnabled: canUndo,
                action: onUndo
            )

            actionButton(
                icon: "arrow.triangle.2.circlepath",
                badge: nil,
                isEnabled: true,
                action: onRestart
            )

            addBottleButton
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(GameTheme.panelBlue.opacity(0.94))
                .overlay {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                colors: [
                                    GameTheme.panelBorder.opacity(0.65),
                                    GameTheme.panelBorder.opacity(0.25)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            ),
                            lineWidth: 1.5
                        )
                }
                .shadow(color: .black.opacity(0.35), radius: 12, y: 6)
        )
        .padding(.horizontal, 20)
        .padding(.bottom, 8)
    }

    @ViewBuilder
    private func actionButton(
        icon: String,
        badge: String?,
        isEnabled: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            ZStack(alignment: .topTrailing) {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.34, green: 0.22, blue: 0.58),
                                Color(red: 0.22, green: 0.14, blue: 0.42)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 58, height: 58)
                    .overlay {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(GameTheme.panelBorder.opacity(isEnabled ? 0.85 : 0.35), lineWidth: 2)
                    }
                    .overlay {
                        Image(systemName: icon)
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(isEnabled ? .white : .white.opacity(0.35))
                    }
                    .shadow(color: GameTheme.panelBorder.opacity(0.25), radius: 6, y: 3)

                if let badge {
                    Text(badge)
                        .font(.caption2.bold())
                        .foregroundStyle(.white)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 2)
                        .background(Capsule().fill(Color.red))
                        .offset(x: 6, y: -4)
                }
            }
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
    }

    private var addBottleButton: some View {
        Button(action: onAddBottle) {
            ZStack(alignment: .topTrailing) {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.34, green: 0.22, blue: 0.58),
                                Color(red: 0.22, green: 0.14, blue: 0.42)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 58, height: 58)
                    .overlay {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(GameTheme.panelBorder.opacity(canAddBottle ? 0.85 : 0.35), lineWidth: 2)
                    }
                    .overlay {
                        ZStack {
                            Image(systemName: "waterbottle.fill")
                                .font(.title3.weight(.semibold))
                                .foregroundStyle(canAddBottle ? .white : .white.opacity(0.35))
                            Image(systemName: "plus")
                                .font(.caption2.bold())
                                .foregroundStyle(canAddBottle ? .yellow : .white.opacity(0.35))
                                .offset(x: 10, y: -10)
                        }
                    }
                    .shadow(color: GameTheme.panelBorder.opacity(0.25), radius: 6, y: 3)

                if canAddBottle {
                    Text("+1")
                        .font(.caption2.bold())
                        .foregroundStyle(.white)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 2)
                        .background(Capsule().fill(Color.red))
                        .offset(x: 6, y: -4)
                }
            }
        }
        .buttonStyle(.plain)
        .disabled(!canAddBottle)
    }
}
