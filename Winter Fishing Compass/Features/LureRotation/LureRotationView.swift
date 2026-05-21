import SwiftUI

struct LureRotationView: View {
    @EnvironmentObject var data: DataManager
    @State private var currentBait: BaitType = .mormyshka
    @State private var currentColor: LureColor = .silver
    @State private var currentStyle: RetrieveStyle = .slow
    @State private var isTimerActive = false
    @State private var timerStart: Date = Date()
    @State private var elapsedMinutes: Int = 0
    @State private var contacts: Int = 0
    @State private var catches: Int = 0
    @State private var rotations: [LureRotationEntry] = []
    @State private var currentRotationStart: Date = Date()
    @State private var suggestion = ""
    @State private var showHistory = false
    @State private var activeSessionId: UUID? = nil
    @State private var timer: Timer? = nil
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                if showHistory {
                    historyView
                } else {
                    activeView
                }
            }
            .padding(.bottom, 30)
        }
    }
    
    private var activeView: some View {
        VStack(spacing: 14) {
            if !data.lureSessions.isEmpty && !isTimerActive {
                Button { withAnimation { showHistory = true } } label: {
                    HStack {
                        Image(systemName: "clock.fill").foregroundColor(Color("steelBlue"))
                        Text("History (\(data.lureSessions.count))")
                            .font(.customFont(.customMedium, size: 13)).foregroundColor(Color("steelBlue"))
                        Spacer()
                        Image(systemName: "chevron.right").foregroundColor(Color("steelBlue").opacity(0.5)).font(.system(size: 12))
                    }.padding(12).frostGlass()
                }.padding(.horizontal, AppDimensions.screenPadding)
            }
            
            if isTimerActive {
                timerDisplay
            }
            
            TexturedCard(accent: Color("warmOrange")) {
                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader("Current Lure", icon: "scope")
                    
                    Text("Bait Type")
                        .font(.customFont(.customRegular, size: 12))
                        .foregroundColor(Color("steelBlue"))
                    ChipSelector(items: Array(BaitType.allCases.prefix(4)), selected: $currentBait, label: { "\($0.icon) \($0.title)" }, accent: Color("warmOrange"))
                    ChipSelector(items: Array(BaitType.allCases.dropFirst(4)), selected: $currentBait, label: { "\($0.icon) \($0.title)" }, accent: Color("warmOrange"))
                    
                    Text("Color")
                        .font(.customFont(.customRegular, size: 12))
                        .foregroundColor(Color("steelBlue"))
                    ChipSelector(items: Array(LureColor.allCases.prefix(5)), selected: $currentColor, label: { $0.title }, accent: Color("goldenAmber"))
                    ChipSelector(items: Array(LureColor.allCases.dropFirst(5)), selected: $currentColor, label: { $0.title }, accent: Color("goldenAmber"))
                    
                    Text("Retrieve Style")
                        .font(.customFont(.customRegular, size: 12))
                        .foregroundColor(Color("steelBlue"))
                    ChipSelector(items: RetrieveStyle.allCases, selected: $currentStyle, label: { $0.title }, accent: Color("steelBlue"))
                }
            }
            .padding(.horizontal, AppDimensions.screenPadding)
            
            if isTimerActive {
                TexturedCard(accent: Color("iceTeal")) {
                    VStack(alignment: .leading, spacing: 10) {
                        SectionHeader("Quick Log", icon: "hand.tap.fill")
                        HStack(spacing: 16) {
                            VStack(spacing: 4) {
                                Text("Contacts")
                                    .font(.customFont(.customRegular, size: 11))
                                    .foregroundColor(Color("steelBlue"))
                                HStack(spacing: 10) {
                                    Button { contacts = max(0, contacts - 1) } label: {
                                        Image(systemName: "minus.circle.fill").foregroundColor(Color("warmOrange")).font(.system(size: 24))
                                    }
                                    Text("\(contacts)")
                                        .font(.customFont(.customBlack, size: 24))
                                        .foregroundColor(Color("frostWhite"))
                                    Button { contacts += 1 } label: {
                                        Image(systemName: "plus.circle.fill").foregroundColor(Color("warmOrange")).font(.system(size: 24))
                                    }
                                }
                            }
                            Spacer()
                            VStack(spacing: 4) {
                                Text("Catches")
                                    .font(.customFont(.customRegular, size: 11))
                                    .foregroundColor(Color("steelBlue"))
                                HStack(spacing: 10) {
                                    Button { catches = max(0, catches - 1) } label: {
                                        Image(systemName: "minus.circle.fill").foregroundColor(Color("iceTeal")).font(.system(size: 24))
                                    }
                                    Text("\(catches)")
                                        .font(.customFont(.customBlack, size: 24))
                                        .foregroundColor(Color("frostWhite"))
                                    Button { catches += 1 } label: {
                                        Image(systemName: "plus.circle.fill").foregroundColor(Color("iceTeal")).font(.system(size: 24))
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, AppDimensions.screenPadding)
                
                if !suggestion.isEmpty {
                    TexturedCard(accent: Color("goldenAmber")) {
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "lightbulb.fill")
                                .foregroundColor(Color("goldenAmber"))
                                .font(.system(size: 18))
                            Text(suggestion)
                                .font(.customFont(.customMedium, size: 13))
                                .foregroundColor(Color("frostWhite"))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .padding(.horizontal, AppDimensions.screenPadding)
                }
                
                HStack(spacing: 12) {
                    TexturedButton("Rotate Lure", icon: "arrow.triangle.2.circlepath", accent: Color("warmOrange")) {
                        saveCurrentRotation()
                        contacts = 0; catches = 0; currentRotationStart = Date()
                    }
                    TexturedButton("End Session", icon: "stop.fill", accent: Color("coralRed")) {
                        endSession()
                    }
                }
            } else {
                TexturedButton("Start Timer", icon: "play.fill", accent: Color("warmOrange")) {
                    startSession()
                }
            }
            
            if isTimerActive && !rotations.isEmpty {
                TexturedCard(accent: Color("steelBlue")) {
                    VStack(alignment: .leading, spacing: 8) {
                        SectionHeader("Rotations This Session", icon: "list.bullet")
                        ForEach(rotations) { rot in
                            HStack {
                                Text("\(rot.bait.icon) \(rot.bait.title)")
                                    .font(.customFont(.customMedium, size: 12))
                                    .foregroundColor(Color("frostWhite"))
                                Text("• \(rot.color.title)")
                                    .font(.customFont(.customRegular, size: 12))
                                    .foregroundColor(Color("paleIce"))
                                Spacer()
                                Text("\(rot.catches)/\(rot.contacts)")
                                    .font(.customFont(.customBold, size: 12))
                                    .foregroundColor(Color("goldenAmber"))
                                Text("\(Int(rot.duration / 60))m")
                                    .font(.customFont(.customRegular, size: 11))
                                    .foregroundColor(Color("steelBlue"))
                            }
                        }
                    }
                }
                .padding(.horizontal, AppDimensions.screenPadding)
            }
        }
    }
    
    private var timerDisplay: some View {
        TexturedCard(accent: Color("warmOrange")) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Time on Current Lure")
                        .font(.customFont(.customRegular, size: 11))
                        .foregroundColor(Color("steelBlue"))
                    Text("\(elapsedMinutes) min")
                        .font(.customFont(.customBlack, size: 32))
                        .foregroundColor(elapsedMinutes >= 20 ? Color("coralRed") : elapsedMinutes >= 10 ? Color("warmOrange") : Color("frostWhite"))
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Session")
                        .font(.customFont(.customRegular, size: 10))
                        .foregroundColor(Color("steelBlue"))
                    let totalMin = Int(Date().timeIntervalSince(timerStart) / 60)
                    Text("\(totalMin)m")
                        .font(.customFont(.customBold, size: 18))
                        .foregroundColor(Color("paleIce"))
                    Text("\(rotations.count) rotations")
                        .font(.customFont(.customRegular, size: 11))
                        .foregroundColor(Color("steelBlue"))
                }
            }
        }
        .padding(.horizontal, AppDimensions.screenPadding)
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
            
            ForEach(data.lureSessions.sorted(by: { $0.date > $1.date })) { session in
                TexturedCard(accent: Color("warmOrange")) {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("\(session.rotations.count) rotations")
                                .font(.customFont(.customBold, size: 14))
                                .foregroundColor(Color("frostWhite"))
                            Spacer()
                            Text("\(session.totalCatches) catches")
                                .font(.customFont(.customBlack, size: 16))
                                .foregroundColor(Color("goldenAmber"))
                        }
                        if let best = session.rotations.max(by: { $0.catches < $1.catches }), best.catches > 0 {
                            Text("Best: \(best.bait.title) \(best.color.title) — \(best.catches) fish")
                                .font(.customFont(.customRegular, size: 12))
                                .foregroundColor(Color("iceTeal"))
                        }
                        Text(session.date, style: .date)
                            .font(.customFont(.customRegular, size: 11))
                            .foregroundColor(Color("steelBlue").opacity(0.6))
                    }
                }
                .padding(.horizontal, AppDimensions.screenPadding)
            }
            
            if data.lureSessions.isEmpty {
                EmptyStateView(icon: "arrow.triangle.2.circlepath", title: "No Sessions", subtitle: "Start your first lure rotation session")
            }
        }
    }
    
    private func startSession() {
        timerStart = Date()
        currentRotationStart = Date()
        isTimerActive = true
        elapsedMinutes = 0
        rotations = []
        contacts = 0; catches = 0
        
        let session = LureSession(isActive: true)
        data.addLureSession(session)
        activeSessionId = session.id
        
        timer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { _ in
            elapsedMinutes = Int(Date().timeIntervalSince(currentRotationStart) / 60)
            suggestion = data.suggestRotation(currentBait: currentBait, minutesWithout: contacts > 0 ? 0 : elapsedMinutes)
        }
    }
    
    private func saveCurrentRotation() {
        let entry = LureRotationEntry(
            bait: currentBait, color: currentColor, style: currentStyle,
            startTime: currentRotationStart, duration: Date().timeIntervalSince(currentRotationStart),
            contacts: contacts, catches: catches
        )
        rotations.append(entry)
    }
    
    private func endSession() {
        timer?.invalidate(); timer = nil
        saveCurrentRotation()
        
        let totalC = rotations.map(\.catches).reduce(0, +)
        if let sid = activeSessionId {
            var session = LureSession(id: sid, date: timerStart, rotations: rotations, totalCatches: totalC, isActive: false)
            data.updateLureSession(session)
            _ = session
        }
        
        isTimerActive = false; contacts = 0; catches = 0; rotations = []; suggestion = ""
        activeSessionId = nil; elapsedMinutes = 0
    }
}
