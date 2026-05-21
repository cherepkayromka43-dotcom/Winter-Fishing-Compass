import SwiftUI
internal import Combine

enum Screens {
    case launch
    case welcome
    case main
}

final class CompassCoordinator: ObservableObject {
    @Published var actualScreen: Screens
    @Published var selectedTab: TabItem = .home
    @Published var activeFeature: FeatureScreen? = nil
    @Published var showFeature: Bool = false
    
    init() {
        actualScreen = .launch
    }
    
    func navigate(to screen: Screens) {
        if actualScreen != screen {
            withAnimation(.spring(response: 0.42, dampingFraction: 0.75)) {
                actualScreen = screen
            }
        }
    }
    
    func openFeature(_ feature: FeatureScreen) {
        activeFeature = feature
        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
            showFeature = true
        }
    }
    
    func closeFeature() {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
            showFeature = false
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [weak self] in
            self?.activeFeature = nil
        }
    }
}


struct CompassCoordinatorView: View {
    @StateObject private var coordinator = CompassCoordinator()
    @StateObject private var dataManager = DataManager.shared
    
    var body: some View {
        ZStack {
            hfgkj
            
            Group {
                switch coordinator.actualScreen {
                case .launch:
                    LaunchView()
                        .transition(.opacity)
                case .welcome:
                    WelcomeView()
                        .transition(.opacity)
                case .main:
                    mainContentView
                        .transition(.opacity)
                }
            }
            
            if coordinator.showFeature, let feature = coordinator.activeFeature {
                featureView(for: feature)
                    .transition(.move(edge: .trailing))
                    .zIndex(10)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .environmentObject(coordinator)
        .environmentObject(dataManager)
    }
    
    private var mainContentView: some View {
        VStack(spacing: 0) {
            ZStack {
                switch coordinator.selectedTab {
                case .home:
                    MainMenuView()
                case .session:
                    SessionTabView()
                case .journal:
                    JournalTabView()
                case .profile:
                    ProfileView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            CustomTabBar(selectedTab: $coordinator.selectedTab)
        }
        .ignoresSafeArea(edges: .bottom)
    }
    
    @ViewBuilder
    private func featureView(for feature: FeatureScreen) -> some View {
        ZStack {
            hfgkj
            VStack(spacing: 0) {
                featureHeader(feature)
                switch feature {
                case .biteCompass: BiteCompassView()
                case .spotRanker: SpotRankerView()
                case .iceRisk: IceRiskView()
                case .drillPattern: DrillPatternView()
                case .lureRotation: LureRotationView()
                case .sessionTactic: SessionTacticView()
                case .catchMemory: CatchMemoryView()
                case .tripReadiness: TripReadinessView()
                case .debrief: DebriefView()
                }
            }
        }
    }
    
    private func featureHeader(_ feature: FeatureScreen) -> some View {
        ZStack {
            Text(feature.title)
                .font(.customFont(.customBold, size: 17))
                .foregroundColor(Color("frostWhite"))
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, alignment: .center)
            HStack {
                BackButton { coordinator.closeFeature() }
                Spacer(minLength: 0)
            }
        }
        .padding(.horizontal, AppDimensions.screenPadding)
        .padding(.vertical, 10)
    }
}

struct SessionTabView: View {
    @EnvironmentObject var coordinator: CompassCoordinator
    @EnvironmentObject var data: DataManager
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                Text("Active Session")
                    .font(.customFont(.customBold, size: 24))
                    .foregroundColor(Color("frostWhite"))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, AppDimensions.screenPadding)
                    .padding(.top, 8)
                
                sessionCard("Bite Compass", desc: lastBiteInfo, icon: "safari.fill", accent: Color("goldenAmber")) {
                    coordinator.openFeature(.biteCompass)
                }
                sessionCard("Lure Coach", desc: lureInfo, icon: "arrow.triangle.2.circlepath", accent: Color("warmOrange")) {
                    coordinator.openFeature(.lureRotation)
                }
                sessionCard("Tactic Engine", desc: tacticInfo, icon: "lightbulb.fill", accent: Color("softLavender")) {
                    coordinator.openFeature(.sessionTactic)
                }
                sessionCard("Drill Planner", desc: "Plan your hole pattern", icon: "circle.grid.3x3.fill", accent: Color("steelBlue")) {
                    coordinator.openFeature(.drillPattern)
                }
                sessionCard("Quick Catch", desc: "Log a catch now", icon: "plus.circle.fill", accent: Color("iceTeal")) {
                    coordinator.openFeature(.catchMemory)
                }
            }
            .padding(.bottom, 20)
        }
    }
    
    private var lastBiteInfo: String {
        if let last = data.biteSessions.last { return "Last: \(last.targetFish.title), score \(last.score)" }
        return "Start your first session"
    }
    
    private var lureInfo: String {
        if let last = data.lureSessions.last { return "\(last.rotations.count) rotations, \(last.totalCatches) catches" }
        return "Track your lure changes"
    }
    
    private var tacticInfo: String {
        let successful = data.tacticEntries.filter { $0.wasSuccessful == true }.count
        if successful > 0 { return "\(successful) successful tactics logged" }
        return "Get smart suggestions"
    }
    
    private func sessionCard(_ title: String, desc: String, icon: String, accent: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            TexturedCard(accent: accent) {
                HStack(spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(accent.opacity(0.15))
                            .frame(width: 48, height: 48)
                        Image(systemName: icon)
                            .font(.system(size: 22))
                            .foregroundColor(accent)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text(title)
                            .font(.customFont(.customBold, size: 16))
                            .foregroundColor(Color("frostWhite"))
                        Text(desc)
                            .font(.customFont(.customRegular, size: 12))
                            .foregroundColor(Color("paleIce"))
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .foregroundColor(accent.opacity(0.6))
                        .font(.system(size: 14, weight: .semibold))
                }
            }
        }
        .padding(.horizontal, AppDimensions.screenPadding)
    }
}

struct JournalTabView: View {
    @EnvironmentObject var coordinator: CompassCoordinator
    @EnvironmentObject var data: DataManager
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                Text("Journal")
                    .font(.customFont(.customBold, size: 24))
                    .foregroundColor(Color("frostWhite"))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, AppDimensions.screenPadding)
                    .padding(.top, 8)
                
                if !data.catches.isEmpty {
                    TexturedCard(accent: Color("goldenAmber")) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Total Catches")
                                    .font(.customFont(.customRegular, size: 12))
                                    .foregroundColor(Color("steelBlue"))
                                Text("\(data.catches.count)")
                                    .font(.customFont(.customBlack, size: 28))
                                    .foregroundColor(Color("goldenAmber"))
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 4) {
                                Text("Total Weight")
                                    .font(.customFont(.customRegular, size: 12))
                                    .foregroundColor(Color("steelBlue"))
                                let totalW = data.catches.compactMap(\.weight).reduce(0, +)
                                Text("\(String(format: "%.0f", totalW))g")
                                    .font(.customFont(.customBlack, size: 28))
                                    .foregroundColor(Color("iceTeal"))
                            }
                        }
                    }
                    .padding(.horizontal, AppDimensions.screenPadding)
                }
                
                journalButton("Catch Memory", count: data.catches.count, icon: "tray.full.fill", accent: Color("goldenAmber")) {
                    coordinator.openFeature(.catchMemory)
                }
                journalButton("My Spots", count: data.spots.count, icon: "mappin.and.ellipse", accent: Color("iceTeal")) {
                    coordinator.openFeature(.spotRanker)
                }
                journalButton("Session Debriefs", count: data.debriefs.count, icon: "doc.text.magnifyingglass", accent: Color("paleIce")) {
                    coordinator.openFeature(.debrief)
                }
                journalButton("Ice Assessments", count: data.iceAssessments.count, icon: "shield.fill", accent: Color("coralRed")) {
                    coordinator.openFeature(.iceRisk)
                }
                journalButton("Trip Checklists", count: data.checklists.count, icon: "checklist", accent: Color("iceTeal")) {
                    coordinator.openFeature(.tripReadiness)
                }
            }
            .padding(.bottom, 20)
        }
    }
    
    private func journalButton(_ title: String, count: Int, icon: String, accent: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            TexturedCard(accent: accent) {
                HStack {
                    Image(systemName: icon)
                        .font(.system(size: 20))
                        .foregroundColor(accent)
                        .frame(width: 36)
                    Text(title)
                        .font(.customFont(.customBold, size: 15))
                        .foregroundColor(Color("frostWhite"))
                    Spacer()
                    if count > 0 {
                        Text("\(count)")
                            .font(.customFont(.customBlack, size: 18))
                            .foregroundColor(accent)
                    }
                    Image(systemName: "chevron.right")
                        .foregroundColor(accent.opacity(0.5))
                        .font(.system(size: 13))
                }
            }
        }
        .padding(.horizontal, AppDimensions.screenPadding)
    }
}

private var hfgkj: some View {
    ZStack{
        Color.black
            .ignoresSafeArea()
        
        Image("dlk")
            .resizable()
            .ignoresSafeArea()
            .blur(radius: 2)
        
        Color.black.opacity(0.4)
            .ignoresSafeArea()
    }
}

@main
struct Winter_Fishing_CompassApp: App {
    var body: some Scene {
        WindowGroup {
            CompassCoordinatorView()
                .preferredColorScheme(.dark)
        }
    }
}
