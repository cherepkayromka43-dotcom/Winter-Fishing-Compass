import SwiftUI

final class TextureCache {
    static let shared = TextureCache()
    private(set) var cachedImage: UIImage?
    
    private init() {
        cachedImage = generateTexture()
    }
    
    private func generateTexture() -> UIImage {
        let size = CGSize(width: 256, height: 256)
        let renderer = UIGraphicsImageRenderer(size: size)
        
        var seed: UInt32 = 0xDEADBEEF
        let lcg: () -> CGFloat = {
            seed = seed &* 1664525 &+ 1013904223
            return CGFloat(seed & 0xFFFF) / 65535.0
        }
        
        return renderer.image { ctx in
            let cg = ctx.cgContext
            
            // 50% gray base — neutral for .overlay blend mode
            // pixels lighter than this lighten target; darker darken target
            cg.setFillColor(UIColor(white: 0.5, alpha: 1.0).cgColor)
            cg.fill(CGRect(origin: .zero, size: size))
            
            // ── Grain noise (both light & dark marks) ────────────────────
            for _ in 0..<1200 {
                let x = lcg() * size.width
                let y = lcg() * size.height
                let t = lcg()
                let gray: CGFloat = t > 0.5 ? (0.72 + lcg() * 0.2) : (0.18 + lcg() * 0.18)
                let alpha: CGFloat = 0.30 + lcg() * 0.45
                let radius: CGFloat = 0.6 + lcg() * 2.2
                cg.setFillColor(UIColor(white: gray, alpha: alpha).cgColor)
                cg.fillEllipse(in: CGRect(x: x - radius, y: y - radius,
                                          width: radius * 2, height: radius * 2))
            }
            
            // ── Directional scratch lines ─────────────────────────────────
            for _ in 0..<28 {
                let x1 = lcg() * size.width
                let y1 = lcg() * size.height
                let len: CGFloat = 15 + lcg() * 55
                let angle: CGFloat = .pi * 0.22 + lcg() * .pi * 0.56
                let isLight = lcg() > 0.45
                let gray: CGFloat = isLight ? (0.78 + lcg() * 0.18) : (0.15 + lcg() * 0.2)
                let alpha: CGFloat = 0.18 + lcg() * 0.28
                cg.setStrokeColor(UIColor(white: gray, alpha: alpha).cgColor)
                cg.setLineWidth(0.35 + lcg() * 0.9)
                cg.move(to: CGPoint(x: x1, y: y1))
                cg.addLine(to: CGPoint(x: x1 + len * cos(angle),
                                       y: y1 + len * sin(angle)))
                cg.strokePath()
            }
            
            // ── Frost crystal micro-details ───────────────────────────────
            for _ in 0..<9 {
                let cx = lcg() * size.width
                let cy = lcg() * size.height
                let radius: CGFloat = 5 + lcg() * 14
                let isLight = lcg() > 0.4
                let gray: CGFloat = isLight ? 0.82 : 0.24
                cg.setStrokeColor(UIColor(white: gray, alpha: 0.22 + lcg() * 0.18).cgColor)
                cg.setLineWidth(0.4)
                for arm in 0..<6 {
                    let a = CGFloat(arm) / 6.0 * .pi * 2
                    cg.move(to: CGPoint(x: cx, y: cy))
                    cg.addLine(to: CGPoint(x: cx + radius * cos(a),
                                           y: cy + radius * sin(a)))
                    let mp = CGPoint(x: cx + radius * 0.55 * cos(a),
                                     y: cy + radius * 0.55 * sin(a))
                    let b = radius * 0.32
                    for sign: CGFloat in [-1, 1] {
                        let ba = a + sign * (.pi / 4)
                        cg.move(to: mp)
                        cg.addLine(to: CGPoint(x: mp.x + b * cos(ba),
                                               y: mp.y + b * sin(ba)))
                    }
                }
                cg.strokePath()
            }
            
            // ── Irregular micro-dashes (material wear) ────────────────────
            for _ in 0..<60 {
                let x = lcg() * size.width
                let y = lcg() * size.height
                let len: CGFloat = 2 + lcg() * 7
                let angle = lcg() * .pi * 2
                let gray: CGFloat = lcg() > 0.5 ? 0.85 : 0.2
                cg.setStrokeColor(UIColor(white: gray, alpha: 0.12 + lcg() * 0.22).cgColor)
                cg.setLineWidth(0.5)
                cg.move(to: CGPoint(x: x, y: y))
                cg.addLine(to: CGPoint(x: x + len * cos(angle),
                                       y: y + len * sin(angle)))
                cg.strokePath()
            }
        }
    }
}

// Single overlay view — renders once from cache, tiled
struct TextureOverlay: View {
    private let image: UIImage?
    init() { image = TextureCache.shared.cachedImage }
    
    var body: some View {
        if let img = image {
            Image(uiImage: img)
                .resizable(resizingMode: .tile)
                .blendMode(.overlay)
                .opacity(0.45)
                .allowsHitTesting(false)
        }
    }
}

// Stronger variant for buttons (more apparent grain)
struct ButtonTextureOverlay: View {
    private let image: UIImage?
    init() { image = TextureCache.shared.cachedImage }
    
    var body: some View {
        if let img = image {
            Image(uiImage: img)
                .resizable(resizingMode: .tile)
                .blendMode(.overlay)
                .opacity(0.65)
                .allowsHitTesting(false)
        }
    }
}

struct TexturedCard<Content: View>: View {
    let accentColor: Color
    let content: Content
    
    init(accent: Color = Color("steelBlue"), @ViewBuilder content: () -> Content) {
        self.accentColor = accent
        self.content = content()
    }
    
    var body: some View {
        content
            .padding(AppDimensions.cardPadding)
            .background(cardBackground)
    }
    
    private var cardBackground: some View {
        ZStack {
            RoundedRectangle(cornerRadius: AppDimensions.cardCorner)
                .fill(Color("cardBg").opacity(0.82))
            
            TextureOverlay()
                .clipShape(RoundedRectangle(cornerRadius: AppDimensions.cardCorner))
            
            RoundedRectangle(cornerRadius: AppDimensions.cardCorner)
                .fill(LinearGradient(
                    stops: [
                        .init(color: accentColor.opacity(0.13), location: 0),
                        .init(color: accentColor.opacity(0.03), location: 0.55),
                        .init(color: .clear, location: 1)
                    ],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                ))
            
            RoundedRectangle(cornerRadius: AppDimensions.cardCorner)
                .fill(LinearGradient(
                    colors: [.white.opacity(0.06), .clear, .black.opacity(0.08)],
                    startPoint: .top, endPoint: .bottom
                ))
            
            RoundedRectangle(cornerRadius: AppDimensions.cardCorner)
                .strokeBorder(
                    LinearGradient(
                        stops: [
                            .init(color: accentColor.opacity(0.55), location: 0),
                            .init(color: accentColor.opacity(0.12), location: 0.6),
                            .init(color: .black.opacity(0.25), location: 1)
                        ],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ),
                    lineWidth: 0.9
                )
        }
    }
}
