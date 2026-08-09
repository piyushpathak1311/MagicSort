import SwiftUI

struct BottlePourPose: Equatable {
    let lift: CGFloat
    let tiltDegrees: Double
    let horizontalOffset: CGFloat
    let streamProgress: CGFloat
}

enum BottleTransform {
    static func pivot(in frame: CGRect) -> CGPoint {
        CGPoint(x: frame.midX, y: frame.minY + frame.height * BottleGeometry.pivotYFraction)
    }

    static func mouth(in frame: CGRect) -> CGPoint {
        CGPoint(x: frame.midX, y: frame.minY + frame.height * BottleGeometry.mouthYFraction)
    }

    static func transformedMouth(in restFrame: CGRect, pose: BottlePourPose) -> CGPoint {
        let pivot = pivot(in: restFrame)
        let mouth = mouth(in: restFrame)
        let rotated = rotate(point: mouth, around: pivot, degrees: pose.tiltDegrees)
        return CGPoint(x: rotated.x + pose.horizontalOffset, y: rotated.y + pose.lift)
    }

    static func rotate(point: CGPoint, around pivot: CGPoint, degrees: Double) -> CGPoint {
        let radians = degrees * .pi / 180
        let dx = point.x - pivot.x
        let dy = point.y - pivot.y
        let cosR = cos(radians)
        let sinR = sin(radians)
        return CGPoint(
            x: pivot.x + dx * cosR - dy * sinR,
            y: pivot.y + dx * sinR + dy * cosR
        )
    }

    /// Fast 3-phase curve: prep → pour → return
    static func buildPourPose(
        progress: CGFloat,
        fromFrame: CGRect,
        toFrame: CGRect
    ) -> BottlePourPose {
        let t = max(0, min(1, progress))

        let prep = min(1, t / 0.22)
        let pour = max(0, min(1, (t - 0.20) / 0.52))
        let settle = max(0, min(1, (t - 0.78) / 0.22))
        let active = 1 - settle

        let lift = (-14 - 64 * prep) * active
        let travel = prep * active
        let tiltAmount = min(1, prep * 1.15) * active

        let dx = toFrame.midX - fromFrame.midX
        let horizontalOffset = dx * 0.58 * travel

        let pivot = pivot(in: fromFrame)
        let target = mouth(in: toFrame)
        let rawTilt = atan2(target.x - pivot.x, pivot.y - target.y) * 180 / .pi
        let tiltDegrees = min(102, max(-102, rawTilt)) * tiltAmount

        return BottlePourPose(
            lift: lift,
            tiltDegrees: tiltDegrees,
            horizontalOffset: horizontalOffset,
            streamProgress: pour * active
        )
    }
}
