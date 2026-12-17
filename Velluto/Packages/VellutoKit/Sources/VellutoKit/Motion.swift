import SwiftUI

public enum VMotion {
    public static let toastDismiss: Duration = .seconds(5)

    public static let standard = Animation.spring(response: 0.42, dampingFraction: 0.86)
    public static let launch = Animation.spring(response: 0.5, dampingFraction: 0.9)
    public static let counter = Animation.spring(response: 0.4, dampingFraction: 0.88)
    public static let reactionBarItem = Animation.spring(response: 0.4, dampingFraction: 0.82)

    public static let pageIndicator = Animation.spring(response: 0.4, dampingFraction: 0.86)

    public static let reactionStagger = 0.03
    public static let reactionStartScale: CGFloat = 0.5

    public static let shakeOffset: CGFloat = 8
    public static let shakeStep = 0.06

    public static let launchHold = 1.1
    public static let launchWordmarkFade = 0.3
    public static let reducedFade = 0.25
    
    public static let launchReducedFade = 0.3
    public static let launchRise: CGFloat = 8
    public static let launchScale: CGFloat = 1.04

    public static let glowDriftPeriod = 16.0
    public static let glowDriftX: CGFloat = 1
    public static let glowDriftY: CGFloat = 1

    public static let float = Animation.easeInOut(duration: 6)
    public static let floatOffset: CGFloat = 4

    public static let skeletonPulse = Animation.easeInOut(duration: 1.6)
    public static let skeletonDim = 0.6
    
    public static func resolved(_ animation: Animation, reduce: Bool) -> Animation {
        reduce ? .easeInOut(duration: reducedFade) : animation
    }
    public static let lift = Animation.spring(response: 0.38, dampingFraction: 0.84)
    public static let liftScale: CGFloat = 1.03

    public static let listGlide = Animation.spring(response: 0.45, dampingFraction: 0.9)

    public static let highlightHold: Duration = .seconds(1.5)

    public static let swipeRelease = Animation.spring(response: 0.4, dampingFraction: 0.86)
    public static let swipeMinimum: CGFloat = 12
    public static let swipeThreshold: CGFloat = 56
    /// the bubble follows slower the further the finger goes
    public static func swipeOffset(_ distance: CGFloat) -> CGFloat {
        80 * (1 - 1 / (distance / 160 + 1))
    }
}
