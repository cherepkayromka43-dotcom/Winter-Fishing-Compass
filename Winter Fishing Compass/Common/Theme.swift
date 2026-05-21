import SwiftUI

struct AppDimensions {
    static let cardCorner: CGFloat = 16
    static let buttonCorner: CGFloat = 12
    static let smallCorner: CGFloat = 8
    static let cardPadding: CGFloat = 14
    static let screenPadding: CGFloat = 16
    static let tabBarHeight: CGFloat = 60
    static let iconSize: CGFloat = 22
    static let smallIcon: CGFloat = 16
}

extension View {
    func frostGlass(opacity: Double = 0.12) -> some View {
        modifier(FrostGlass(opacity: opacity))
    }
}
