import SwiftUI

struct LevelSelectView: View {
    @Environment(ProgressStore.self) private var progressStore

    private let columns = [GridItem(.adaptive(minimum: 72), spacing: 12)]
    private let totalLevels = 30

    var body: some View {
        NavigationStack {
            ZStack {
                StarfieldBackground()

                ScrollView {
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(1...totalLevels, id: \.self) { level in
                            levelButton(level)
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Magic Sort")
            .navigationBarTitleDisplayMode(.large)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }

    @ViewBuilder
    private func levelButton(_ level: Int) -> some View {
        let unlocked = level <= progressStore.highestUnlockedLevel
        let best = progressStore.bestMoves(for: level)
        let difficulty = GameTheme.difficulty(for: level)

        if unlocked {
            NavigationLink {
                GameView(levelIndex: level)
            } label: {
                levelCell(level: level, unlocked: true, best: best, difficulty: difficulty)
            }
        } else {
            levelCell(level: level, unlocked: false, best: best, difficulty: difficulty)
        }
    }

    private func levelCell(
        level: Int,
        unlocked: Bool,
        best: Int?,
        difficulty: LevelDifficulty
    ) -> some View {
        VStack(spacing: 4) {
            if difficulty.skullCount > 0 {
                HStack(spacing: 2) {
                    ForEach(0..<difficulty.skullCount, id: \.self) { _ in
                        Text("💀").font(.system(size: 9))
                    }
                }
            }

            Text("\(level)")
                .font(.title2.bold())

            if let best {
                Text("\(best) moves")
                    .font(.caption2)
            } else if unlocked {
                Text("New")
                    .font(.caption2)
            } else {
                Image(systemName: "lock.fill")
                    .font(.caption)
            }
        }
        .frame(maxWidth: .infinity, minHeight: 72)
        .foregroundStyle(unlocked ? .white : .white.opacity(0.35))
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(GameTheme.panelBlue.opacity(unlocked ? 0.75 : 0.35))
                .overlay {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(
                            best != nil ? Color.green.opacity(0.55) : GameTheme.panelBorder.opacity(0.4),
                            lineWidth: 1
                        )
                }
        )
    }
}

#Preview {
    LevelSelectView()
        .environment(ProgressStore())
}
