import SwiftUI

struct BiteCompassView: View {
    @EnvironmentObject var data: DataManager
    @State private var waterBody = ""
    @State private var waterType: WaterBodyType = .lake
    @State private var targetFish: FishSpecies = .perch
    @State private var depth: Double = 3.0
    @State private var bait: BaitType = .mormyshka
    @State private var weather: WeatherCondition = .cloudy
    @State private var temperature: Int = -5
    @State private var wind: WindLevel = .calm
    @State private var pressure: PressureLevel = .normal
    @State private var showResult = false
    @State private var score: Int = 0
    @State private var recommendation = ""
    @State private var showLog = false
    @State private var catchCount: Int = 0
    @State private var sessionNotes = ""
    @State private var activeSessionId: UUID? = nil
    @State private var showHistory = false
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                if showResult {
                    resultView
                } else if showLog {
                    logResultView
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
            if !data.biteSessions.isEmpty {
                Button { withAnimation { showHistory = true } } label: {
                    HStack {
                        Image(systemName: "clock.fill")
                            .foregroundColor(Color("steelBlue"))
                        Text("View History (\(data.biteSessions.count))")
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
            
            TexturedCard(accent: Color("goldenAmber")) {
                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader("Location", icon: "location.fill")
                    FieldInput(title: "Water Body", text: $waterBody, placeholder: "e.g. Lake Mirror")
                    
                    Text("Water Type")
                        .font(.customFont(.customRegular, size: 12))
                        .foregroundColor(Color("steelBlue"))
                    ChipSelector(items: WaterBodyType.allCases, selected: $waterType, label: { $0.title }, accent: Color("goldenAmber"))
                }
            }
            .padding(.horizontal, AppDimensions.screenPadding)
            
            TexturedCard(accent: Color("iceTeal")) {
                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader("Target & Setup", icon: "scope")
                    
                    Text("Target Fish")
                        .font(.customFont(.customRegular, size: 12))
                        .foregroundColor(Color("steelBlue"))
                    ChipSelector(items: Array(FishSpecies.allCases.prefix(6)), selected: $targetFish, label: { "\($0.icon) \($0.title)" }, accent: Color("iceTeal"))
                    ChipSelector(items: Array(FishSpecies.allCases.dropFirst(6)), selected: $targetFish, label: { "\($0.icon) \($0.title)" }, accent: Color("iceTeal"))
                    
                    StepperRow("Depth", value: $depth, range: 0.5...20, step: 0.5, unit: "m", accent: Color("iceTeal"))
                    
                    Text("Bait")
                        .font(.customFont(.customRegular, size: 12))
                        .foregroundColor(Color("steelBlue"))
                    ChipSelector(items: Array(BaitType.allCases.prefix(4)), selected: $bait, label: { "\($0.icon) \($0.title)" }, accent: Color("warmOrange"))
                    ChipSelector(items: Array(BaitType.allCases.dropFirst(4)), selected: $bait, label: { "\($0.icon) \($0.title)" }, accent: Color("warmOrange"))
                }
            }
            .padding(.horizontal, AppDimensions.screenPadding)
            
            TexturedCard(accent: Color("steelBlue")) {
                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader("Conditions", icon: "cloud.fill")
                    
                    Text("Weather")
                        .font(.customFont(.customRegular, size: 12))
                        .foregroundColor(Color("steelBlue"))
                    ChipSelector(items: Array(WeatherCondition.allCases.prefix(4)), selected: $weather, label: { "\($0.icon) \($0.title)" }, accent: Color("steelBlue"))
                    ChipSelector(items: Array(WeatherCondition.allCases.dropFirst(4)), selected: $weather, label: { "\($0.icon) \($0.title)" }, accent: Color("steelBlue"))
                    
                    IntStepperRow("Temperature", value: $temperature, range: -30...10, step: 1, unit: "°C", accent: Color("steelBlue"))
                    
                    Text("Wind")
                        .font(.customFont(.customRegular, size: 12))
                        .foregroundColor(Color("steelBlue"))
                    ChipSelector(items: WindLevel.allCases, selected: $wind, label: { $0.title }, accent: Color("paleIce"))
                    
                    Text("Pressure")
                        .font(.customFont(.customRegular, size: 12))
                        .foregroundColor(Color("steelBlue"))
                    ChipSelector(items: PressureLevel.allCases, selected: $pressure, label: { $0.title }, accent: Color("softLavender"))
                }
            }
            .padding(.horizontal, AppDimensions.screenPadding)
            
            TexturedButton("Calculate Bite Score", icon: "safari.fill", accent: Color("goldenAmber")) {
                let result = data.calculateBiteScore(fish: targetFish, depth: depth, bait: bait, weather: weather, pressure: pressure, waterType: waterType)
                score = result.score
                recommendation = result.recommendation
                
                let session = BiteSession(waterBody: waterBody.isEmpty ? "Unknown" : waterBody, waterType: waterType, targetFish: targetFish, depth: depth, bait: bait, weather: weather, temperature: temperature, wind: wind, pressure: pressure, score: result.score)
                data.addBiteSession(session)
                activeSessionId = session.id
                
                withAnimation { showResult = true }
            }
            .padding(.top, 4)
        }
    }
    
    private var resultView: some View {
        VStack(spacing: 16) {
            ScoreGauge(score: score, accent: score > 60 ? Color("goldenAmber") : score > 35 ? Color("warmOrange") : Color("coralRed"), label: "Bite Score")
                .padding(.top, 10)
            
            TexturedCard(accent: Color("goldenAmber")) {
                VStack(alignment: .leading, spacing: 8) {
                    SectionHeader("Recommendation", icon: "lightbulb.fill")
                    Text(recommendation)
                        .font(.customFont(.customMedium, size: 14))
                        .foregroundColor(Color("frostWhite"))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.horizontal, AppDimensions.screenPadding)
            
            TexturedCard(accent: Color("steelBlue")) {
                VStack(spacing: 8) {
                    InfoRow("Fish", value: "\(targetFish.icon) \(targetFish.title)")
                    InfoRow("Depth", value: "\(String(format: "%.1f", depth))m")
                    InfoRow("Bait", value: "\(bait.icon) \(bait.title)")
                    InfoRow("Weather", value: "\(weather.icon) \(weather.title)")
                    InfoRow("Pressure", value: pressure.title)
                }
            }
            .padding(.horizontal, AppDimensions.screenPadding)
            
            if let bestBait = data.findBestBait(for: targetFish), bestBait != bait {
                TexturedCard(accent: Color("warmOrange")) {
                    HStack {
                        Image(systemName: "star.fill")
                            .foregroundColor(Color("warmOrange"))
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Pro Tip")
                                .font(.customFont(.customBold, size: 13))
                                .foregroundColor(Color("warmOrange"))
                            Text("Your best bait for \(targetFish.title) is \(bestBait.title) based on past catches.")
                                .font(.customFont(.customRegular, size: 12))
                                .foregroundColor(Color("paleIce"))
                        }
                        Spacer()
                    }
                }
                .padding(.horizontal, AppDimensions.screenPadding)
            }
            
            HStack(spacing: 12) {
                TexturedButton("Log Result", icon: "checkmark.circle", accent: Color("iceTeal")) {
                    withAnimation { showResult = false; showLog = true }
                }
                OutlineButton("New Session", icon: "arrow.counterclockwise", accent: Color("steelBlue")) {
                    withAnimation { showResult = false; activeSessionId = nil }
                }
            }
        }
    }
    
    private var logResultView: some View {
        VStack(spacing: 14) {
            TexturedCard(accent: Color("iceTeal")) {
                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader("Session Results", icon: "checkmark.circle.fill")
                    IntStepperRow("Catches", value: $catchCount, range: 0...100, step: 1, accent: Color("iceTeal"))
                    FieldInput(title: "Notes", text: $sessionNotes, placeholder: "What worked? What didn't?")
                }
            }
            .padding(.horizontal, AppDimensions.screenPadding)
            
            TexturedButton("Save & Complete", icon: "checkmark", accent: Color("goldenAmber")) {
                if let sid = activeSessionId {
                    data.completeBiteSession(sid, catches: catchCount, notes: sessionNotes)
                }
                withAnimation { showLog = false; showResult = false; activeSessionId = nil; catchCount = 0; sessionNotes = "" }
            }
        }
    }
    
    private var historyView: some View {
        VStack(spacing: 12) {
            HStack {
                Button { withAnimation { showHistory = false } } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left").font(.system(size: 13, weight: .semibold))
                        Text("Back to Setup")
                            .font(.customFont(.customMedium, size: 13))
                    }
                    .foregroundColor(Color("iceTeal"))
                }
                Spacer()
            }
            .padding(.horizontal, AppDimensions.screenPadding)
            
            ForEach(data.biteSessions.sorted(by: { $0.date > $1.date })) { session in
                TexturedCard(accent: session.score > 60 ? Color("goldenAmber") : Color("steelBlue")) {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("\(session.targetFish.icon) \(session.targetFish.title)")
                                .font(.customFont(.customBold, size: 14))
                                .foregroundColor(Color("frostWhite"))
                            Spacer()
                            Text("Score: \(session.score)")
                                .font(.customFont(.customBlack, size: 16))
                                .foregroundColor(session.score > 60 ? Color("goldenAmber") : Color("steelBlue"))
                        }
                        HStack(spacing: 16) {
                            Text(session.waterBody)
                                .font(.customFont(.customRegular, size: 12))
                                .foregroundColor(Color("paleIce"))
                            Text("\(session.bait.title) • \(String(format: "%.1f", session.depth))m")
                                .font(.customFont(.customRegular, size: 12))
                                .foregroundColor(Color("steelBlue"))
                        }
                        if session.isComplete {
                            Text("Catches: \(session.catches)")
                                .font(.customFont(.customMedium, size: 12))
                                .foregroundColor(Color("iceTeal"))
                        }
                        Text(session.date, style: .date)
                            .font(.customFont(.customRegular, size: 11))
                            .foregroundColor(Color("steelBlue").opacity(0.6))
                    }
                }
                .padding(.horizontal, AppDimensions.screenPadding)
            }
            
            if data.biteSessions.isEmpty {
                EmptyStateView(icon: "safari", title: "No Sessions Yet", subtitle: "Complete your first bite compass session to see history")
            }
        }
    }
}
