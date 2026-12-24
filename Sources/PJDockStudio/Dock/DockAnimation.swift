import SwiftUI

enum DockAnimation {
    static let hoverSpring = Animation.spring(response: 0.24, dampingFraction: 0.74)
    static let launchBounceSpring = Animation.spring(response: 0.28, dampingFraction: 0.56)
    static let layoutSpring = Animation.spring(response: 0.30, dampingFraction: 0.84)
    static let tooltipTransition = Animation.easeOut(duration: 0.14)
}
