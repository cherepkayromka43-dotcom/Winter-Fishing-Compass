import SwiftUI

enum FontVesperLibre: String {
    case customMedium = "VesperLibre-Medium"
    case customBold = "VesperLibre-Bold"
    case customRegular = "VesperLibre-Regular"
    case customBlack = "VesperLibre-Black"
    
    func size(_ size: CGFloat) -> Font {
        return .custom(self.rawValue, size: size)
    }
}

extension Font {
    static func customFont(_ style: FontVesperLibre, size: CGFloat) -> Font {
        return style.size(size)
    }
}
