import SwiftUI

struct IceRiskView: View {
    @EnvironmentObject var data: DataManager
    @State private var thickness: Double = 10
    @State private var iceColor: IceColor = .white
    @State private var hasSnow = false
    @State private var hasCurrent = false
    @State private var hasCracks = false
    @State private var isThawing = false
    @State private var waterType: WaterBodyType = .lake
    @State private var showResult = false
    @State private var riskLevel: RiskLevel = .moderate
    @State private var recommendations: [String] = []
    @State private var showHistory = false
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                if showResult {
                    resultView
                } else if showHistory {
                    historyView
                } else {
                    inputForm
                }
            }
            .padding(.bottom, 30)
        }
    }
    
    private var inputForm: some View {
        VStack(spacing: 14) {
            if !data.iceAssessments.isEmpty {
                Button { withAnimation { showHistory = true } } label: {
                    HStack {
                        Image(systemName: "clock.fill").foregroundColor(Color("steelBlue"))
                        Text("Assessment History (\(data.iceAssessments.count))")
                            .font(.customFont(.customMedium, size: 13))
                            .foregroundColor(Color("steelBlue"))
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundColor(Color("steelBlue").opacity(0.5))
                            .font(.system(size: 12))
                    }
                    .padding(12)
                    .frostGlass()
                }
                .padding(.horizontal, AppDimensions.screenPadding)
            }
            
            TexturedCard(accent: Color("coralRed")) {
                VStack(alignment: .leading, spacing: 14) {
                    SectionHeader("Ice Parameters", icon: "thermometer.snowflake")
                    
                    StepperRow("Ice Thickness", value: $thickness, range: 1...50, step: 1, unit: "cm", accent: Color("coralRed"))
                    
                    thicknessBar
                    
                    Text("Ice Color")
                        .font(.customFont(.customRegular, size: 12))
                        .foregroundColor(Color("steelBlue"))
                    ChipSelector(items: IceColor.allCases, selected: $iceColor, label: { $0.title }, accent: Color("coralRed"))
                    
                    Text("Water Body Type")
                        .font(.customFont(.customRegular, size: 12))
                        .foregroundColor(Color("steelBlue"))
                    ChipSelector(items: WaterBodyType.allCases, selected: $waterType, label: { $0.title }, accent: Color("steelBlue"))
                }
            }
            .padding(.horizontal, AppDimensions.screenPadding)
            
            TexturedCard(accent: Color("warmOrange")) {
                VStack(alignment: .leading, spacing: 10) {
                    SectionHeader("Conditions", icon: "exclamationmark.triangle.fill")
                    ToggleRow("Snow Cover on Ice", isOn: $hasSnow, icon: "cloud.snow.fill", accent: Color("paleIce"))
                    ToggleRow("Visible Current", isOn: $hasCurrent, icon: "water.waves", accent: Color("steelBlue"))
                    ToggleRow("Cracks Present", isOn: $hasCracks, icon: "bolt.fill", accent: Color("coralRed"))
                    ToggleRow("Thawing Conditions", isOn: $isThawing, icon: "sun.max.fill", accent: Color("warmOrange"))
                }
            }
            .padding(.horizontal, AppDimensions.screenPadding)
            
            TexturedButton("Assess Risk", icon: "shield.fill", accent: Color("coralRed")) {
                let result = data.calculateIceRisk(thickness: thickness, color: iceColor, hasSnow: hasSnow, hasCurrent: hasCurrent, hasCracks: hasCracks, isThawing: isThawing, waterType: waterType)
                riskLevel = result.risk
                recommendations = result.recommendations
                
                let assessment = IceAssessment(thickness: thickness, color: iceColor, hasSnow: hasSnow, hasCurrent: hasCurrent, hasCracks: hasCracks, isThawing: isThawing, waterType: waterType, riskLevel: result.risk, recommendations: result.recommendations)
                data.addIceAssessment(assessment)
                
                withAnimation { showResult = true }
            }
            .padding(.top, 4)
        }
    }
    
    private var thicknessBar: some View {
        VStack(spacing: 4) {
            GeometryReader { geo in
                let w = geo.size.width
                ZStack(alignment: .leading) {
                    HStack(spacing: 0) {
                        Rectangle().fill(Color("coralRed")).frame(width: w * 0.2)
                        Rectangle().fill(Color("warmOrange")).frame(width: w * 0.15)
                        Rectangle().fill(Color("goldenAmber")).frame(width: w * 0.25)
                        Rectangle().fill(Color("iceTeal")).frame(width: w * 0.4)
                    }
                    .frame(height: 8)
                    .clipShape(Capsule())
                    
                    let pos = min(max((thickness - 1) / 49.0, 0), 1)
                    Circle()
                        .fill(Color("frostWhite"))
                        .frame(width: 14, height: 14)
                        .shadow(color: .black.opacity(0.3), radius: 2, y: 1)
                        .offset(x: w * CGFloat(pos) - 7)
                }
            }
            .frame(height: 14)
            
            HStack {
                Text("Danger").font(.customFont(.customRegular, size: 9)).foregroundColor(Color("coralRed"))
                Spacer()
                Text("Risky").font(.customFont(.customRegular, size: 9)).foregroundColor(Color("warmOrange"))
                Spacer()
                Text("Caution").font(.customFont(.customRegular, size: 9)).foregroundColor(Color("goldenAmber"))
                Spacer()
                Text("Safe").font(.customFont(.customRegular, size: 9)).foregroundColor(Color("iceTeal"))
            }
        }
    }
    
    private var resultView: some View {
        VStack(spacing: 14) {
            riskBadge
            
            TexturedCard(accent: riskAccent) {
                VStack(alignment: .leading, spacing: 10) {
                    SectionHeader("Assessment Details", icon: "list.bullet")
                    InfoRow("Thickness", value: "\(Int(thickness)) cm", accent: Color("frostWhite"))
                    InfoRow("Ice Color", value: iceColor.title)
                    InfoRow("Water Type", value: waterType.title)
                    InfoRow("Snow", value: hasSnow ? "Yes" : "No", accent: hasSnow ? Color("warmOrange") : Color("iceTeal"))
                    InfoRow("Current", value: hasCurrent ? "Yes" : "No", accent: hasCurrent ? Color("coralRed") : Color("iceTeal"))
                    InfoRow("Cracks", value: hasCracks ? "Yes" : "No", accent: hasCracks ? Color("coralRed") : Color("iceTeal"))
                    InfoRow("Thawing", value: isThawing ? "Yes" : "No", accent: isThawing ? Color("warmOrange") : Color("iceTeal"))
                }
            }
            .padding(.horizontal, AppDimensions.screenPadding)
            
            TexturedCard(accent: Color("steelBlue")) {
                VStack(alignment: .leading, spacing: 8) {
                    SectionHeader("Action Plan", icon: "checklist")
                    ForEach(Array(recommendations.enumerated()), id: \.offset) { idx, rec in
                        HStack(alignment: .top, spacing: 8) {
                            Text("•")
                                .font(.customFont(.customBold, size: 14))
                                .foregroundColor(riskAccent)
                            Text(rec)
                                .font(.customFont(.customRegular, size: 13))
                                .foregroundColor(Color("frostWhite"))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }
            .padding(.horizontal, AppDimensions.screenPadding)
            
            OutlineButton("New Assessment", icon: "arrow.counterclockwise", accent: Color("steelBlue")) {
                withAnimation { showResult = false }
            }
        }
    }
    
    private var riskBadge: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(riskAccent.opacity(0.15))
                    .frame(width: 100, height: 100)
                Image(systemName: riskLevel.icon)
                    .font(.system(size: 44))
                    .foregroundColor(riskAccent)
            }
            Text(riskLevel.title)
                .font(.customFont(.customBlack, size: 22))
                .foregroundColor(riskAccent)
        }
        .padding(.top, 10)
    }
    
    private var riskAccent: Color {
        switch riskLevel {
        case .low: return Color("iceTeal")
        case .moderate: return Color("goldenAmber")
        case .high: return Color("warmOrange")
        case .extreme: return Color("coralRed")
        }
    }
    
    private var historyView: some View {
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
            
            ForEach(data.iceAssessments.sorted(by: { $0.date > $1.date })) { assessment in
                let accent: Color = {
                    switch assessment.riskLevel {
                    case .low: return Color("iceTeal")
                    case .moderate: return Color("goldenAmber")
                    case .high: return Color("warmOrange")
                    case .extreme: return Color("coralRed")
                    }
                }()
                TexturedCard(accent: accent) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(assessment.riskLevel.title)
                                .font(.customFont(.customBold, size: 15))
                                .foregroundColor(accent)
                            Text("\(Int(assessment.thickness))cm • \(assessment.color.title) • \(assessment.waterType.title)")
                                .font(.customFont(.customRegular, size: 12))
                                .foregroundColor(Color("paleIce"))
                            Text(assessment.date, style: .date)
                                .font(.customFont(.customRegular, size: 11))
                                .foregroundColor(Color("steelBlue").opacity(0.6))
                        }
                        Spacer()
                        Image(systemName: assessment.riskLevel.icon)
                            .font(.system(size: 24))
                            .foregroundColor(accent)
                    }
                }
                .padding(.horizontal, AppDimensions.screenPadding)
            }
        }
    }
}
