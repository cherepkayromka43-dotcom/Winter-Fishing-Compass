import SwiftUI

struct DrillPatternView: View {
    @EnvironmentObject var data: DataManager
    @State private var scenario: DrillScenario = .activePerch
    @State private var targetFish: FishSpecies = .perch
    @State private var depth: Double = 3.0
    @State private var showPlan = false
    @State private var generatedPattern: PatternType = .line
    @State private var holeCount: Int = 8
    @State private var spacing: Double = 5
    @State private var order = ""
    @State private var showLog = false
    @State private var logCatches: Int = 0
    @State private var logEffective = false
    @State private var activeDrillId: UUID? = nil
    @State private var showHistory = false
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                if showPlan {
                    planView
                } else if showLog {
                    logView
                } else if showHistory {
                    historyListView
                } else {
                    setupView
                }
            }
            .padding(.bottom, 30)
        }
    }
    
    private var setupView: some View {
        VStack(spacing: 14) {
            if !data.drillSessions.isEmpty {
                Button { withAnimation { showHistory = true } } label: {
                    HStack {
                        Image(systemName: "clock.fill").foregroundColor(Color("steelBlue"))
                        Text("History (\(data.drillSessions.count))")
                            .font(.customFont(.customMedium, size: 13)).foregroundColor(Color("steelBlue"))
                        Spacer()
                        Image(systemName: "chevron.right").foregroundColor(Color("steelBlue").opacity(0.5)).font(.system(size: 12))
                    }.padding(12).frostGlass()
                }.padding(.horizontal, AppDimensions.screenPadding)
            }
            
            TexturedCard(accent: Color("steelBlue")) {
                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader("Drilling Scenario", icon: "circle.grid.3x3.fill")
                    ForEach(DrillScenario.allCases) { sc in
                        Button {
                            scenario = sc
                            switch sc {
                            case .activePerch: targetFish = .perch
                            case .staticWalleye: targetFish = .walleye
                            case .pikeSearch: targetFish = .pike
                            case .breamDeep: targetFish = .bream
                            case .mixedSearch: targetFish = .perch
                            }
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(sc.title)
                                        .font(.customFont(.customBold, size: 14))
                                        .foregroundColor(scenario == sc ? Color("frostWhite") : Color("paleIce"))
                                    Text(sc.description)
                                        .font(.customFont(.customRegular, size: 11))
                                        .foregroundColor(Color("steelBlue"))
                                        .lineLimit(2)
                                }
                                Spacer()
                                if scenario == sc {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(Color("iceTeal"))
                                }
                            }
                            .padding(10)
                            .background(
                                RoundedRectangle(cornerRadius: AppDimensions.smallCorner)
                                    .fill(scenario == sc ? Color("iceTeal").opacity(0.1) : Color.clear)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: AppDimensions.smallCorner)
                                            .stroke(scenario == sc ? Color("iceTeal").opacity(0.3) : Color.clear, lineWidth: 0.5)
                                    )
                            )
                        }
                    }
                }
            }
            .padding(.horizontal, AppDimensions.screenPadding)
            
            TexturedCard(accent: Color("iceTeal")) {
                VStack(alignment: .leading, spacing: 10) {
                    SectionHeader("Parameters", icon: "slider.horizontal.3")
                    StepperRow("Depth", value: $depth, range: 0.5...20, step: 0.5, unit: "m", accent: Color("iceTeal"))
                }
            }
            .padding(.horizontal, AppDimensions.screenPadding)
            
            TexturedButton("Generate Plan", icon: "wand.and.stars", accent: Color("steelBlue")) {
                let plan = data.generateDrillPlan(scenario: scenario, depth: depth)
                generatedPattern = plan.pattern
                holeCount = plan.holes
                spacing = plan.spacing
                order = plan.order
                
                let session = DrillSession(scenario: scenario, pattern: plan.pattern, holeCount: plan.holes, spacing: plan.spacing, targetFish: targetFish, depth: depth)
                data.addDrillSession(session)
                activeDrillId = session.id
                
                withAnimation { showPlan = true }
            }
        }
    }
    
    private var planView: some View {
        VStack(spacing: 14) {
            patternVisualization
            
            TexturedCard(accent: Color("steelBlue")) {
                VStack(alignment: .leading, spacing: 8) {
                    SectionHeader("Drill Plan", icon: "doc.text.fill")
                    InfoRow("Pattern", value: generatedPattern.title, accent: Color("iceTeal"))
                    InfoRow("Holes to Drill", value: "\(holeCount)")
                    InfoRow("Spacing", value: "\(String(format: "%.0f", spacing))m")
                    InfoRow("Target", value: "\(targetFish.icon) \(targetFish.title)")
                    InfoRow("Depth", value: "\(String(format: "%.1f", depth))m")
                }
            }
            .padding(.horizontal, AppDimensions.screenPadding)
            
            TexturedCard(accent: Color("goldenAmber")) {
                VStack(alignment: .leading, spacing: 6) {
                    SectionHeader("Checking Order", icon: "arrow.triangle.swap")
                    Text(order)
                        .font(.customFont(.customMedium, size: 13))
                        .foregroundColor(Color("frostWhite"))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.horizontal, AppDimensions.screenPadding)
            
            HStack(spacing: 12) {
                TexturedButton("Log Results", icon: "checkmark.circle", accent: Color("iceTeal")) {
                    withAnimation { showPlan = false; showLog = true }
                }
                OutlineButton("New Plan", icon: "arrow.counterclockwise") {
                    withAnimation { showPlan = false; activeDrillId = nil }
                }
            }
        }
    }
    
    private var patternVisualization: some View {
        ZStack {
            RoundedRectangle(cornerRadius: AppDimensions.cardCorner)
                .fill(Color("deepNavy").opacity(0.5))
                .overlay(TextureOverlay().clipShape(RoundedRectangle(cornerRadius: AppDimensions.cardCorner)))
                .overlay(
                    RoundedRectangle(cornerRadius: AppDimensions.cardCorner)
                        .stroke(Color("steelBlue").opacity(0.2), lineWidth: 0.5)
                )
            
            Canvas { context, size in
                let cx = size.width / 2
                let cy = size.height / 2
                let radius: CGFloat = min(size.width, size.height) * 0.35
                
                let points: [CGPoint]
                switch generatedPattern {
                case .line:
                    let step = radius * 2 / CGFloat(holeCount - 1)
                    points = (0..<holeCount).map { CGPoint(x: cx - radius + step * CGFloat($0), y: cy) }
                case .fan:
                    let startAngle = -CGFloat.pi * 0.7
                    let arcStep = CGFloat.pi * 0.4 / CGFloat(holeCount - 1)
                    points = (0..<holeCount).map { i in
                        let a = startAngle + arcStep * CGFloat(i)
                        return CGPoint(x: cx + radius * cos(a), y: cy + radius * sin(a))
                    }
                case .grid:
                    let side = Int(ceil(sqrt(Double(holeCount))))
                    let step = radius * 2 / CGFloat(side)
                    var pts: [CGPoint] = []
                    for r in 0..<side {
                        for c in 0..<side {
                            if pts.count < holeCount {
                                pts.append(CGPoint(x: cx - radius + step * CGFloat(c) + step/2, y: cy - radius + step * CGFloat(r) + step/2))
                            }
                        }
                    }
                    points = pts
                case .arc:
                    let startA = -CGFloat.pi * 0.8
                    let endA = -CGFloat.pi * 0.2
                    let step = (endA - startA) / CGFloat(holeCount - 1)
                    points = (0..<holeCount).map { i in
                        let a = startA + step * CGFloat(i)
                        return CGPoint(x: cx + radius * cos(a), y: cy + radius * sin(a))
                    }
                case .zigzag:
                    let stepX = radius * 2 / CGFloat(holeCount - 1)
                    points = (0..<holeCount).map { i in
                        let yOff: CGFloat = i % 2 == 0 ? -20 : 20
                        return CGPoint(x: cx - radius + stepX * CGFloat(i), y: cy + yOff)
                    }
                }
                
                if points.count > 1 {
                    var path = Path()
                    path.move(to: points[0])
                    for i in 1..<points.count { path.addLine(to: points[i]) }
                    context.stroke(path, with: .color(Color("steelBlue").opacity(0.3)), lineWidth: 1)
                }
                
                for (i, pt) in points.enumerated() {
                    let isFirst = i == 0
                    let rect = CGRect(x: pt.x - 8, y: pt.y - 8, width: 16, height: 16)
                    context.fill(Circle().path(in: rect), with: .color(isFirst ? Color("goldenAmber") : Color("iceTeal")))
                    let numText = Text("\(i + 1)").font(.system(size: 8, weight: .bold))
                    context.draw(numText, at: pt)
                }
            }
            .frame(height: 180)
            .padding(10)
        }
        .frame(height: 200)
        .padding(.horizontal, AppDimensions.screenPadding)
    }
    
    private var logView: some View {
        VStack(spacing: 14) {
            TexturedCard(accent: Color("iceTeal")) {
                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader("Results", icon: "checkmark.circle.fill")
                    IntStepperRow("Fish Caught", value: $logCatches, range: 0...50, accent: Color("iceTeal"))
                    ToggleRow("Was this pattern effective?", isOn: $logEffective, icon: "hand.thumbsup.fill", accent: Color("goldenAmber"))
                }
            }
            .padding(.horizontal, AppDimensions.screenPadding)
            
            TexturedButton("Save", icon: "checkmark", accent: Color("goldenAmber")) {
                if let did = activeDrillId {
                    data.completeDrill(did, catches: logCatches, effective: logEffective)
                }
                withAnimation { showLog = false; showPlan = false; activeDrillId = nil; logCatches = 0; logEffective = false }
            }
        }
    }
    
    private var historyListView: some View {
        VStack(spacing: 12) {
            HStack {
                Button { withAnimation { showHistory = false } } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left").font(.system(size: 13, weight: .semibold))
                        Text("Back").font(.customFont(.customMedium, size: 13))
                    }.foregroundColor(Color("iceTeal"))
                }
                Spacer()
            }.padding(.horizontal, AppDimensions.screenPadding)
            
            ForEach(data.drillSessions.sorted(by: { $0.date > $1.date })) { session in
                TexturedCard(accent: session.wasEffective ? Color("iceTeal") : Color("steelBlue")) {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(session.scenario.title)
                                .font(.customFont(.customBold, size: 14))
                                .foregroundColor(Color("frostWhite"))
                            Spacer()
                            if session.wasEffective {
                                Text("Effective ✓")
                                    .font(.customFont(.customBold, size: 12))
                                    .foregroundColor(Color("iceTeal"))
                            }
                        }
                        Text("\(session.pattern.title) • \(session.holeCount) holes • \(String(format: "%.0f", session.spacing))m spacing")
                            .font(.customFont(.customRegular, size: 12))
                            .foregroundColor(Color("paleIce"))
                        HStack {
                            Text("\(session.targetFish.icon) \(session.targetFish.title) at \(String(format: "%.1f", session.depth))m")
                                .font(.customFont(.customRegular, size: 12))
                                .foregroundColor(Color("steelBlue"))
                            Spacer()
                            Text("\(session.catches) catches")
                                .font(.customFont(.customMedium, size: 12))
                                .foregroundColor(Color("goldenAmber"))
                        }
                        Text(session.date, style: .date)
                            .font(.customFont(.customRegular, size: 11))
                            .foregroundColor(Color("steelBlue").opacity(0.5))
                    }
                }
                .padding(.horizontal, AppDimensions.screenPadding)
            }
        }
    }
}
