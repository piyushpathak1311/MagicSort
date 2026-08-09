import SwiftUI

enum SectionColor: Int, CaseIterable, Codable, Hashable, Identifiable {
    case red, orange, yellow, green, blue, purple, pink, teal

    var id: Int { rawValue }

    var swiftUIColor: Color {
        switch self {
        case .red: Color(red: 0.92, green: 0.28, blue: 0.32)
        case .orange: Color(red: 0.98, green: 0.55, blue: 0.18)
        case .yellow: Color(red: 0.98, green: 0.82, blue: 0.20)
        case .green: Color(red: 0.28, green: 0.78, blue: 0.45)
        case .blue: Color(red: 0.28, green: 0.52, blue: 0.95)
        case .purple: Color(red: 0.62, green: 0.35, blue: 0.92)
        case .pink: Color(red: 0.95, green: 0.38, blue: 0.68)
        case .teal: Color(red: 0.22, green: 0.78, blue: 0.82)
        }
    }

    func liquidGradient(isTopLayer: Bool) -> LinearGradient {
        let base = swiftUIColor
        return LinearGradient(
            colors: [
                base.opacity(isTopLayer ? 0.95 : 0.85),
                base,
                base.opacity(0.72)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    static func palette(count: Int) -> [SectionColor] {
        Array(allCases.prefix(count))
    }
}
