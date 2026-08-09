import SwiftUI

struct SectionStackView: View {
    let bottle: Bottle
    let sectionHeight: CGFloat
    var hiddenTopCount: Int = 0

    private let layerSpacing: CGFloat = 1.5

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .bottom) {
                ForEach(Array(visibleSections.enumerated()), id: \.element.id) { index, section in
                    let isTopLayer = index == visibleSections.count - 1
                    LiquidLayerView(section: section, isTopLayer: isTopLayer)
                        .frame(height: sectionHeight)
                        .offset(y: -layerOffset(for: index))
                        .zIndex(Double(index))
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height, alignment: .bottom)
        }
        .padding(.horizontal, 11)
        .padding(.bottom, 12)
        .padding(.top, 2)
        .animation(nil, value: stackSignature)
    }

    private var visibleSections: [Section] {
        guard hiddenTopCount > 0, hiddenTopCount < bottle.sectionCount else {
            return bottle.sections
        }
        return Array(bottle.sections.dropLast(hiddenTopCount))
    }

    private func layerOffset(for index: Int) -> CGFloat {
        CGFloat(index) * (sectionHeight + layerSpacing)
    }

    private var stackSignature: String {
        visibleSections.map { "\($0.id.uuidString)-\($0.color.rawValue)" }.joined(separator: ",")
    }
}

struct LiquidLayerView: View {
    let section: Section
    let isTopLayer: Bool

    var body: some View {
        ZStack {
            if showsQuestionMark {
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [GameTheme.hiddenLayerTop, GameTheme.hiddenLayerBottom],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                Text("?")
                    .font(.subheadline.bold())
                    .foregroundStyle(.white.opacity(0.88))
            } else {
                RoundedRectangle(cornerRadius: isTopLayer ? 3 : 1.5, style: .continuous)
                    .fill(section.color.liquidGradient(isTopLayer: isTopLayer))
                    .overlay(alignment: .top) {
                        if isTopLayer {
                            Capsule()
                                .fill(Color.white.opacity(0.34))
                                .frame(height: 3)
                                .padding(.horizontal, 3)
                                .padding(.top, 2)
                        }
                    }
                    .overlay(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 1, style: .continuous)
                            .fill(Color.white.opacity(isTopLayer ? 0.18 : 0.08))
                            .frame(width: 3)
                            .padding(.vertical, 2)
                            .padding(.leading, 3)
                    }
            }
        }
    }

    private var showsQuestionMark: Bool {
        section.isHidden && !isTopLayer
    }
}
