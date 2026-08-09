import SwiftUI

/// Slim test-tube bottle matching classic water-sort proportions.
struct BottleShape: InsettableShape {
    var insetAmount: CGFloat = 0

    func path(in rect: CGRect) -> Path {
        let r = rect.insetBy(dx: insetAmount, dy: insetAmount)
        let cx = r.midX
        let w = r.width
        let h = r.height

        let neckHalf = w * 0.11
        let neckTop = r.minY + h * 0.04
        let neckBase = r.minY + h * 0.11
        let shoulderY = r.minY + h * 0.20
        let bodyHalf = w * 0.34
        let cylinderTop = shoulderY + h * 0.02
        let bottomCenterY = r.maxY - bodyHalf * 0.92

        var path = Path()
        path.move(to: CGPoint(x: cx, y: r.maxY - w * 0.015))

        path.addCurve(
            to: CGPoint(x: cx + bodyHalf, y: cylinderTop),
            control1: CGPoint(x: cx + bodyHalf, y: r.maxY - w * 0.02),
            control2: CGPoint(x: cx + bodyHalf, y: bottomCenterY + h * 0.015)
        )

        path.addCurve(
            to: CGPoint(x: cx + neckHalf, y: neckBase),
            control1: CGPoint(x: cx + bodyHalf, y: shoulderY),
            control2: CGPoint(x: cx + neckHalf + w * 0.04, y: neckBase + h * 0.02)
        )

        path.addLine(to: CGPoint(x: cx + neckHalf, y: neckTop))

        path.addCurve(
            to: CGPoint(x: cx - neckHalf, y: neckTop),
            control1: CGPoint(x: cx, y: r.minY - w * 0.008),
            control2: CGPoint(x: cx, y: r.minY - w * 0.008)
        )

        path.addLine(to: CGPoint(x: cx - neckHalf, y: neckBase))

        path.addCurve(
            to: CGPoint(x: cx - bodyHalf, y: cylinderTop),
            control1: CGPoint(x: cx - neckHalf - w * 0.04, y: neckBase + h * 0.02),
            control2: CGPoint(x: cx - bodyHalf, y: shoulderY)
        )

        path.addCurve(
            to: CGPoint(x: cx, y: r.maxY - w * 0.015),
            control1: CGPoint(x: cx - bodyHalf, y: bottomCenterY + h * 0.015),
            control2: CGPoint(x: cx - bodyHalf, y: r.maxY - w * 0.02)
        )

        path.closeSubpath()
        return path
    }

    func inset(by amount: CGFloat) -> BottleShape {
        var shape = self
        shape.insetAmount += amount
        return shape
    }
}

/// Covers the upper body of a bottle — leaves a liquid sliver visible at the base.
struct BottleClothCoverShape: Shape {
    func path(in rect: CGRect) -> Path {
        let coverHeight = rect.height * 0.78
        var path = Path()
        path.addRoundedRect(
            in: CGRect(x: rect.minX + 2, y: rect.minY + 4, width: rect.width - 4, height: coverHeight),
            cornerSize: CGSize(width: 10, height: 10)
        )

        let waveY = rect.minY + coverHeight
        path.move(to: CGPoint(x: rect.minX + 2, y: waveY))
        path.addCurve(
            to: CGPoint(x: rect.maxX - 2, y: waveY),
            control1: CGPoint(x: rect.midX - 14, y: waveY + 10),
            control2: CGPoint(x: rect.midX + 14, y: waveY - 6)
        )
        path.addLine(to: CGPoint(x: rect.maxX - 2, y: rect.minY + 4))
        path.closeSubpath()
        return path
    }
}

struct BottleLiquidClipShape: Shape {
    func path(in rect: CGRect) -> Path {
        BottleShape(insetAmount: rect.width * 0.15).path(in: rect)
    }
}

enum BottleGeometry {
    static let mouthYFraction: CGFloat = 0.065
    static let pivotYFraction: CGFloat = 0.985
    static let bottleWidth: CGFloat = 58
    static let sectionHeight: CGFloat = 22
    static let neckExtraHeight: CGFloat = 48
}
