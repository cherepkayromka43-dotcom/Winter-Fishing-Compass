import SwiftUI

struct MainMenuView: View {
    @EnvironmentObject var coordinator: CompassCoordinator
    @EnvironmentObject var data: DataManager
    @State private var logoTapCount = 0
    @State private var showMockFilled = false
    @State private var appeared = false
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                menuHeader
                featureGrid
                Spacer().frame(height: 20)
            }
        }
        .opacity(appeared ? 1 : 0)
        .onAppear {
            withAnimation(.easeOut(duration: 0.4)) { appeared = true }
        }
    }
    
    // MARK: - Header: compass LEFT, Bite Compass RIGHT
    
    private var menuHeader: some View {
        GeometryReader { geo in
            let w = geo.size.width
            HStack(spacing: 0) {
                
                // LEFT — Animated compass with 5-tap mock trigger
                ZStack {
                    CompassAnimationView(size: 82, showTitle: false)
                        .frame(width: w * 0.46, height: 150)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            logoTapCount += 1
                            if logoTapCount >= 5 {
                                logoTapCount = 0
                                data.fillMockData()
                                showMockFilled = true
                                DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) { showMockFilled = false }
                            }
                        }
                    
                    if showMockFilled {
                        Text("Test data loaded!")
                            .font(.customFont(.customBold, size: 11))
                            .foregroundColor(Color("goldenAmber"))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(
                                Capsule()
                                    .fill(Color("deepNavy"))
                                    .overlay(Capsule().strokeBorder(Color("goldenAmber").opacity(0.5), lineWidth: 0.8))
                            )
                            .transition(.scale(scale: 0.7).combined(with: .opacity))
                            .offset(y: 70)
                    }
                }
                .animation(.spring(response: 0.3), value: showMockFilled)
                
                // RIGHT — Bite Compass card (tappable)
                Button { coordinator.openFeature(.biteCompass) } label: {
                    biteCompassPanel
                        .frame(width: w * 0.54, height: 150)
                }
            }
        }
        .frame(height: 150)
        .padding(.top, 6)
        .padding(.horizontal, AppDimensions.screenPadding)
    }
    
    private var biteCompassPanel: some View {
        ZStack(alignment: .topTrailing) {
            RoundedRectangle(cornerRadius: 18)
                .fill(Color("cardBg").opacity(0.78))
            TextureOverlay()
                .clipShape(RoundedRectangle(cornerRadius: 18))
            RoundedRectangle(cornerRadius: 18)
                .fill(
                    LinearGradient(
                        stops: [
                            .init(color: Color("goldenAmber").opacity(0.18), location: 0),
                            .init(color: Color("warmOrange").opacity(0.05), location: 0.6),
                            .init(color: .clear, location: 1)
                        ],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    )
                )
            RoundedRectangle(cornerRadius: 18)
                .strokeBorder(
                    LinearGradient(
                        stops: [
                            .init(color: Color("goldenAmber").opacity(0.55), location: 0),
                            .init(color: Color("goldenAmber").opacity(0.1), location: 1)
                        ],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ),
                    lineWidth: 0.9
                )
            
            // Top-right glow dot
            Circle()
                .fill(Color("goldenAmber").opacity(0.35))
                .frame(width: 40, height: 40)
                .blur(radius: 14)
                .offset(x: -8, y: 8)
            
            VStack(alignment: .leading, spacing: 0) {
                Text("Bite")
                    .font(.customFont(.customBlack, size: 22))
                    .foregroundColor(Color("frostWhite"))
                Text("Compass")
                    .font(.customFont(.customBlack, size: 22))
                    .foregroundColor(Color("goldenAmber"))
                
                Spacer()
                
                if !data.biteSessions.isEmpty {
                    let avg = data.biteSessions.isEmpty ? 0 : data.biteSessions.map(\.score).reduce(0, +) / data.biteSessions.count
                    HStack(spacing: 10) {
                        VStack(alignment: .leading, spacing: 1) {
                            Text("\(data.biteSessions.count)")
                                .font(.customFont(.customBlack, size: 20))
                                .foregroundColor(Color("goldenAmber"))
                            Text("sessions")
                                .font(.customFont(.customRegular, size: 9))
                                .foregroundColor(Color("steelBlue"))
                                .kerning(0.5)
                        }
                        Rectangle()
                            .fill(Color("steelBlue").opacity(0.3))
                            .frame(width: 0.8, height: 24)
                        VStack(alignment: .leading, spacing: 1) {
                            Text("\(avg)")
                                .font(.customFont(.customBlack, size: 20))
                                .foregroundColor(Color("iceTeal"))
                            Text("avg score")
                                .font(.customFont(.customRegular, size: 9))
                                .foregroundColor(Color("steelBlue"))
                                .kerning(0.5)
                        }
                    }
                } else {
                    Text("Start first\nsession →")
                        .font(.customFont(.customMedium, size: 12))
                        .foregroundColor(Color("goldenAmber").opacity(0.75))
                        .lineSpacing(2)
                }
            }
            .padding(14)
        }
    }
    
    // MARK: - Feature Grid
    
    private var featureGrid: some View {
        VStack(spacing: 11) {
            
            HStack(spacing: 11) {
                smallCard(.spotRanker, dynamicValue: spotRankerDynamic)
                smallCard(.iceRisk, dynamicValue: iceRiskDynamic)
            }
            .padding(.horizontal, AppDimensions.screenPadding)
            
            wideCard(.drillPattern, dynamicValue: drillDynamic, compact: true)
            
            HStack(spacing: 11) {
                smallCard(.lureRotation, dynamicValue: lureDynamic)
                smallCard(.sessionTactic, dynamicValue: tacticDynamic)
            }
            .padding(.horizontal, AppDimensions.screenPadding)
            
            wideCard(.catchMemory, dynamicValue: catchDynamic, compact: true)
            
            HStack(spacing: 11) {
                smallCard(.tripReadiness, dynamicValue: tripDynamic)
                smallCard(.debrief, dynamicValue: debriefDynamic)
            }
            .padding(.horizontal, AppDimensions.screenPadding)
        }
    }
    
    // MARK: - Small feature card (2-column)
    
    private func smallCard(_ feature: FeatureScreen, dynamicValue: String) -> some View {
        let accent = Color(feature.accentColorName)
        return Button { coordinator.openFeature(feature) } label: {
            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: AppDimensions.cardCorner)
                    .fill(Color("cardBg").opacity(0.78))
                
                TextureOverlay()
                    .clipShape(RoundedRectangle(cornerRadius: AppDimensions.cardCorner))
                
                RoundedRectangle(cornerRadius: AppDimensions.cardCorner)
                    .fill(LinearGradient(
                        stops: [
                            .init(color: accent.opacity(0.14), location: 0),
                            .init(color: .clear, location: 0.7)
                        ],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ))
                
                RoundedRectangle(cornerRadius: AppDimensions.cardCorner)
                    .strokeBorder(
                        LinearGradient(
                            stops: [
                                .init(color: accent.opacity(0.5), location: 0),
                                .init(color: accent.opacity(0.08), location: 1)
                            ],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ),
                        lineWidth: 0.8
                    )
                
                // Accent glow in top-left corner
                Circle()
                    .fill(accent.opacity(0.25))
                    .frame(width: 44, height: 44)
                    .blur(radius: 16)
                    .offset(x: 4, y: 4)
                
                VStack(alignment: .leading, spacing: 5) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(accent.opacity(0.14))
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .strokeBorder(accent.opacity(0.3), lineWidth: 0.5)
                            )
                            .frame(width: 32, height: 32)
                        Image(systemName: feature.icon)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(accent)
                    }
                    
                    Spacer()
                    
                    Text(feature.title)
                        .font(.customFont(.customBold, size: 13))
                        .foregroundColor(Color("frostWhite"))
                        .lineLimit(1)
                    
                    Text(dynamicValue)
                        .font(.customFont(.customRegular, size: 10))
                        .foregroundColor(Color("paleIce").opacity(0.7))
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(12)
            }
            .frame(height: 115)
        }
    }
    
    // MARK: - Wide feature card (full-width)
    
    private func wideCard(_ feature: FeatureScreen, dynamicValue: String, compact: Bool = false) -> some View {
        let accent = Color(feature.accentColorName)
        let iconBox: CGFloat = compact ? 56 : 46
        let iconFont: CGFloat = compact ? 22 : 20
        let titleSize: CGFloat = 15
        let subtitleSize: CGFloat = 12
        let hPad: CGFloat = compact ? 20 : 14
        let chevronCircle: CGFloat = 28
        let compactRowHeight: CGFloat = 88
        return Button { coordinator.openFeature(feature) } label: {
            ZStack {
                RoundedRectangle(cornerRadius: AppDimensions.cardCorner)
                    .fill(Color("cardBg").opacity(0.78))
                TextureOverlay()
                    .clipShape(RoundedRectangle(cornerRadius: AppDimensions.cardCorner))
                RoundedRectangle(cornerRadius: AppDimensions.cardCorner)
                    .fill(LinearGradient(
                        colors: [accent.opacity(0.1), .clear],
                        startPoint: .leading, endPoint: .trailing
                    ))
                RoundedRectangle(cornerRadius: AppDimensions.cardCorner)
                    .strokeBorder(
                        LinearGradient(
                            stops: [
                                .init(color: accent.opacity(0.45), location: 0),
                                .init(color: accent.opacity(0.1), location: 1)
                            ],
                            startPoint: .leading, endPoint: .trailing
                        ),
                        lineWidth: 0.8
                    )
                
                Group {
                    if compact {
                        HStack(alignment: .center, spacing: 16) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(accent.opacity(0.14))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 14)
                                            .strokeBorder(accent.opacity(0.35), lineWidth: 0.7)
                                    )
                                    .frame(width: iconBox, height: iconBox)
                                Image(systemName: feature.icon)
                                    .font(.system(size: iconFont, weight: .semibold))
                                    .foregroundColor(accent)
                            }
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(feature.title)
                                    .font(.customFont(.customBold, size: titleSize))
                                    .foregroundColor(Color("frostWhite"))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.9)
                                Text(dynamicValue)
                                    .font(.customFont(.customRegular, size: subtitleSize))
                                    .foregroundColor(Color("paleIce").opacity(0.75))
                                    .lineLimit(2)
                                    .multilineTextAlignment(.leading)
                                    .minimumScaleFactor(0.82)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            
                            ZStack {
                                Circle()
                                    .fill(accent.opacity(0.1))
                                    .frame(width: chevronCircle, height: chevronCircle)
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(accent.opacity(0.65))
                            }
                        }
                        .padding(.horizontal, hPad)
                        .padding(.vertical, 8)
                    } else {
                        HStack(spacing: 14) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(accent.opacity(0.14))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .strokeBorder(accent.opacity(0.35), lineWidth: 0.7)
                                    )
                                    .frame(width: iconBox, height: iconBox)
                                Image(systemName: feature.icon)
                                    .font(.system(size: iconFont, weight: .semibold))
                                    .foregroundColor(accent)
                            }
                            
                            VStack(alignment: .leading, spacing: 3) {
                                Text(feature.title)
                                    .font(.customFont(.customBold, size: titleSize))
                                    .foregroundColor(Color("frostWhite"))
                                Text(dynamicValue)
                                    .font(.customFont(.customRegular, size: subtitleSize))
                                    .foregroundColor(Color("paleIce").opacity(0.7))
                                    .lineLimit(1)
                            }
                            
                            Spacer()
                            
                            ZStack {
                                Circle()
                                    .fill(accent.opacity(0.1))
                                    .frame(width: chevronCircle, height: chevronCircle)
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundColor(accent.opacity(0.7))
                            }
                        }
                        .padding(.horizontal, hPad)
                        .padding(.vertical, 13)
                    }
                }
            }
            .frame(height: compact ? compactRowHeight : nil)
            .padding(.horizontal, AppDimensions.screenPadding)
        }
    }
    
    // MARK: - Dynamic content strings
    
    private var spotRankerDynamic: String {
        if data.spots.isEmpty { return "Add your first spot" }
        let top = data.rankedSpots().first
        return top.map { "\(data.spots.count) spots · Top: \($0.name)" } ?? "\(data.spots.count) spots"
    }
    private var iceRiskDynamic: String {
        if let last = data.iceAssessments.last { return "Last: \(last.riskLevel.title)" }
        return "Check ice safety"
    }
    private var drillDynamic: String {
        if data.drillSessions.isEmpty { return "Plan your drilling pattern" }
        let eff = data.drillSessions.filter(\.wasEffective).count
        return "\(data.drillSessions.count) plans · \(eff) effective"
    }
    private var lureDynamic: String {
        if data.lureSessions.isEmpty { return "Track lure rotations" }
        let total = data.lureSessions.map(\.totalCatches).reduce(0, +)
        return "\(data.lureSessions.count) sessions · \(total) catches"
    }
    private var tacticDynamic: String {
        let wins = data.tacticEntries.filter { $0.wasSuccessful == true }.count
        if data.tacticEntries.isEmpty { return "Get smart suggestions" }
        return "\(data.tacticEntries.count) entries · \(wins) wins"
    }
    private var catchDynamic: String {
        if data.catches.isEmpty { return "Log your catches" }
        let w = data.catches.compactMap(\.weight).reduce(0, +)
        return "\(data.catches.count) fish · \(String(format: "%.0f", w))g total"
    }
    private var tripDynamic: String {
        if data.checklists.isEmpty { return "Build your checklist" }
        return "\(data.checklists.count) trips prepared"
    }
    private var debriefDynamic: String {
        if data.debriefs.isEmpty { return "Post-session analysis" }
        return "\(data.debriefs.count) debriefs"
    }
}
