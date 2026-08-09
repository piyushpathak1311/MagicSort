import SwiftUI

struct GameView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(ProgressStore.self) private var progressStore

    @State private var viewModel: GameViewModel
    @State private var shakingBottleIndex: Int?
    @State private var showWinAlert = false
    @State private var showStuckAlert = false
    @State private var cappedBottleIDs: Set<UUID> = []
    @State private var activePour: PourTransaction?
    @State private var pourProgress: CGFloat = 0
    @State private var bottleFrames: [UUID: CGRect] = [:]
    @State private var frozenPourFrames: [UUID: CGRect] = [:]
    @State private var isAnimatingPour = false

    private let pourAnimationDuration: TimeInterval = 0.55
    private let gameSpace = "gameSpace"
    private let maxLevel = 30

    @State private var currentLevelIndex: Int

    init(levelIndex: Int) {
        self._currentLevelIndex = State(initialValue: levelIndex)
        _viewModel = State(initialValue: GameViewModel(levelIndex: levelIndex))
    }

    var body: some View {
        ZStack {
            StarfieldBackground()

            VStack(spacing: 0) {
                HUDView(
                    levelIndex: currentLevelIndex,
                    moveCount: viewModel.state.moveCount,
                    onBack: { dismiss() }
                )

                Spacer(minLength: 8)

                bottleGrid
                    .coordinateSpace(name: gameSpace)

                Spacer(minLength: 8)

                GameActionBar(
                    canUndo: viewModel.canUndo,
                    canAddBottle: viewModel.canAddBottle,
                    onUndo: {
                        if viewModel.undo() {
                            HapticsManager.selection()
                            SoundManagerBridge.selection()
                            showStuckAlert = false
                            syncCappedBottles(animated: true)
                        }
                    },
                    onRestart: {
                        viewModel.restart()
                        HapticsManager.selection()
                        SoundManagerBridge.selection()
                        showStuckAlert = false
                        syncCappedBottles(animated: false)
                    },
                    onAddBottle: {
                        guard !isAnimatingPour else { return }
                        if viewModel.addEmptyBottle() {
                            HapticsManager.selection()
                            SoundManagerBridge.cap()
                            showStuckAlert = false
                        }
                    }
                )
            }

            if let pour = activePour, let pose = sourcePourPose, let endpoints = pourStreamEndpoints(for: pour, pose: pose) {
                PourAnimationOverlay(
                    transaction: pour,
                    sourcePourPose: pose,
                    from: endpoints.from,
                    to: endpoints.to
                )
                .drawingGroup()
            }
        }
        .navigationBarBackButtonHidden(true)
        .onAppear {
            SoundManager.shared.prepare()
            syncCappedBottles(animated: false)
        }
        .onChange(of: viewModel.state.status) { _, status in
            switch status {
            case .won:
                HapticsManager.win()
                SoundManagerBridge.win()
                progressStore.recordWin(level: currentLevelIndex, moves: viewModel.state.moveCount)
                showWinAlert = true
            case .stuck:
                HapticsManager.error()
                SoundManagerBridge.error()
                showStuckAlert = true
            case .playing:
                break
            }
        }
        .alert("Level Complete!", isPresented: $showWinAlert) {
            if currentLevelIndex < maxLevel {
                Button("Next Level") {
                    loadLevel(currentLevelIndex + 1)
                }
            }
            Button("Replay") {
                viewModel.restart()
                syncCappedBottles(animated: false)
            }
            Button("OK", role: .cancel) {}
        } message: {
            Text("Every bottle holds a single color. You finished in \(viewModel.state.moveCount) moves.")
        }
        .alert("No Moves Left", isPresented: $showStuckAlert) {
            if viewModel.canUndo {
                Button("Undo") {
                    if viewModel.undo() {
                        HapticsManager.selection()
                        syncCappedBottles(animated: true)
                    }
                }
            }
            Button("Restart Level") {
                viewModel.restart()
                syncCappedBottles(animated: false)
            }
            Button("Keep Trying", role: .cancel) {}
        } message: {
            Text("No valid pours remain. Use Undo to step back or Restart to try again.")
        }
    }

    private var bottleGrid: some View {
        ScrollView {
            LazyVGrid(
                columns: Array(
                    repeating: GridItem(.flexible(minimum: 52, maximum: 68), spacing: 8),
                    count: 6
                ),
                spacing: 18
            ) {
                ForEach(Array(viewModel.state.bottles.enumerated()), id: \.element.id) { index, bottle in
                    bottleCell(at: index, bottle: bottle)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 28)
            .onPreferenceChange(BottleFrameKey.self) { frames in
                guard !isAnimatingPour else { return }
                bottleFrames = frames
            }
        }
        .scrollIndicators(.hidden)
    }

    @ViewBuilder
    private func bottleCell(at index: Int, bottle: Bottle) -> some View {
        if activePour?.fromIndex == index {
            pouringBottleCell(at: index, bottle: bottle)
        } else {
            staticBottleCell(at: index, bottle: bottle)
        }
    }

    @ViewBuilder
    private func staticBottleCell(at index: Int, bottle: Bottle) -> some View {
        let isSelected = viewModel.selectedBottleIndex == index
        let isShaking = shakingBottleIndex == index
        let bottles = viewModel.state.bottles

        bottleContent(
            bottle: bottle,
            index: index,
            isSelected: isSelected,
            isShaking: isShaking,
            isLocked: bottle.isLocked(in: bottles),
            hiddenTopPourCount: 0,
            isPouringSource: false
        )
        .offset(x: isShaking ? 4 : 0, y: isSelected ? -14 : 0)
        .scaleEffect(isSelected ? 1.06 : 1.0)
        .animation(.spring(response: 0.34, dampingFraction: 0.72), value: isSelected)
        .animation(.default, value: isShaking)
        .disabled(isAnimatingPour)
    }

    @ViewBuilder
    private func pouringBottleCell(at index: Int, bottle: Bottle) -> some View {
        let pose = sourcePourPose ?? BottlePourPose(lift: 0, tiltDegrees: 0, horizontalOffset: 0, streamProgress: 0)
        let hideLiquid = pose.streamProgress > 0

        bottleContent(
            bottle: bottle,
            index: index,
            isSelected: false,
            isShaking: false,
            isLocked: false,
            hiddenTopPourCount: hideLiquid ? (activePour?.sectionCount ?? 0) : 0,
            isPouringSource: true
        )
        .rotationEffect(.degrees(pose.tiltDegrees), anchor: .bottom)
        .offset(x: pose.horizontalOffset, y: pose.lift)
        .scaleEffect(1.04)
        .shadow(color: Color.black.opacity(0.38), radius: 14, y: 12)
        .zIndex(20)
        .disabled(true)
    }

    @ViewBuilder
    private func bottleContent(
        bottle: Bottle,
        index: Int,
        isSelected: Bool,
        isShaking: Bool,
        isLocked: Bool,
        hiddenTopPourCount: Int,
        isPouringSource: Bool
    ) -> some View {
        BottleView(
            bottle: bottle,
            isSelected: isSelected,
            isShaking: isShaking,
            isCapped: cappedBottleIDs.contains(bottle.id),
            isLocked: isLocked,
            lockKeyColor: lockKeyColor(for: bottle),
            hiddenTopPourCount: hiddenTopPourCount,
            isPouringSource: isPouringSource,
            onTap: { handleBottleTap(at: index) }
        )
        .reportBottleFrame(id: bottle.id, in: .named(gameSpace))
        .animation(nil, value: bottle.sectionCount)
    }

    private var sourcePourPose: BottlePourPose? {
        guard let pour = activePour else { return nil }
        let frames = isAnimatingPour ? frozenPourFrames : bottleFrames
        guard let fromFrame = frames[viewModel.state.bottles[pour.fromIndex].id],
              let toFrame = frames[viewModel.state.bottles[pour.toIndex].id] else { return nil }
        return BottleTransform.buildPourPose(
            progress: pourProgress,
            fromFrame: fromFrame,
            toFrame: toFrame
        )
    }

    private func pourStreamEndpoints(for pour: PourTransaction, pose: BottlePourPose) -> (from: CGPoint, to: CGPoint)? {
        let frames = frozenPourFrames
        guard let fromFrame = frames[viewModel.state.bottles[pour.fromIndex].id],
              let toFrame = frames[viewModel.state.bottles[pour.toIndex].id] else { return nil }

        let from = BottleTransform.transformedMouth(in: fromFrame, pose: pose)
        let toBottle = viewModel.state.bottles[pour.toIndex]
        let layerHeight = BottleGeometry.sectionHeight + 1.5
        let surfaceIndex = toBottle.sectionCount + pour.sectionCount - 1
        let surfaceY = toFrame.maxY - 12 - CGFloat(surfaceIndex) * layerHeight - BottleGeometry.sectionHeight / 2
        let to = CGPoint(x: toFrame.midX, y: surfaceY)
        return (from, to)
    }

    private func lockKeyColor(for bottle: Bottle) -> SectionColor? {
        guard let keyID = bottle.unlockKeyBottleID else { return nil }
        guard let keyBottle = viewModel.state.bottles.first(where: { $0.id == keyID }) else { return nil }
        return keyBottle.topColor ?? keyBottle.sections.first?.color
    }

    private func handleBottleTap(at index: Int) {
        guard !isAnimatingPour else { return }

        let result = viewModel.selectBottle(at: index)

        switch result {
        case .selected:
            HapticsManager.selection()
            SoundManagerBridge.selection()
        case .pour(let transaction):
            runPourAnimation(transaction)
        case .invalid:
            HapticsManager.error()
            SoundManagerBridge.error()
            triggerShake(at: index)
        case .ignored, .deselected:
            break
        }
    }

    private func runPourAnimation(_ transaction: PourTransaction) {
        frozenPourFrames = bottleFrames
        isAnimatingPour = true
        activePour = transaction
        pourProgress = 0
        SoundManagerBridge.pour()

        withAnimation(.easeInOut(duration: pourAnimationDuration)) {
            pourProgress = 1
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + pourAnimationDuration) {
            let bottlesBefore = viewModel.state.bottles
            let result = viewModel.commitPour(transaction)
            let unlocked = viewModel.unlockedBottleIDs(comparedTo: bottlesBefore)
            activePour = nil
            pourProgress = 0
            frozenPourFrames = [:]
            isAnimatingPour = false

            switch result {
            case .poured, .stuck:
                HapticsManager.pour()
            case .won:
                HapticsManager.pour()
            case .invalid:
                HapticsManager.error()
                SoundManagerBridge.error()
            }

            if !unlocked.isEmpty {
                HapticsManager.unlock()
                SoundManagerBridge.unlock()
            }

            syncCappedBottles(animated: true)
        }
    }

    private func loadLevel(_ index: Int) {
        currentLevelIndex = index
        viewModel = GameViewModel(levelIndex: index)
        shakingBottleIndex = nil
        showWinAlert = false
        showStuckAlert = false
        cappedBottleIDs = []
        activePour = nil
        pourProgress = 0
        bottleFrames = [:]
        frozenPourFrames = [:]
        isAnimatingPour = false
        syncCappedBottles(animated: false)
    }

    private func syncCappedBottles(animated: Bool) {
        let newCapped = viewModel.cappedBottleIDs()
        if animated {
            withAnimation(.spring(response: 0.55, dampingFraction: 0.72)) {
                cappedBottleIDs = newCapped
            }
        } else {
            cappedBottleIDs = newCapped
        }
    }

    private func triggerShake(at index: Int) {
        shakingBottleIndex = index
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            if shakingBottleIndex == index {
                shakingBottleIndex = nil
            }
        }
    }
}

#Preview {
    NavigationStack {
        GameView(levelIndex: 16)
            .environment(ProgressStore())
    }
}
