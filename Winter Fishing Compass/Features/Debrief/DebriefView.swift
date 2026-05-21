import SwiftUI

struct DebriefView: View {
    @EnvironmentObject var data: DataManager
    @State private var showCreate = false
    @State private var selectedSpots: [UUID] = []
    @State private var sessionDuration: Double = 4
    @State private var sessionCatchIds: [UUID] = []
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                if showCreate {
                    createView
                } else {
                    listView
                }
            }
            .padding(.bottom, 30)
        }
    }
    
    private var listView: some View {
        VStack(spacing: 14) {
            HStack {
                Spacer()
                CompactTexturedButton("New Debrief", icon: "plus", accent: Color("paleIce")) {
                    withAnimation { showCreate = true }
                }
            }
            .padding(.horizontal, AppDimensions.screenPadding)
            
            if data.debriefs.isEmpty {
                EmptyStateView(icon: "doc.text.magnifyingglass", title: "No Debriefs", subtitle: "Complete a session and generate your first debrief")
                    .padding(.top, 20)
            } else {
                ForEach(data.debriefs.sorted(by: { $0.sessionDate > $1.sessionDate })) { debrief in
                    debriefCard(debrief)
                }
            }
        }
    }
    
    private func debriefCard(_ debrief: SessionDebrief) -> some View {
        TexturedCard(accent: Color("paleIce")) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(debrief.sessionDate, style: .date)
                            .font(.customFont(.customBold, size: 15))
                            .foregroundColor(Color("frostWhite"))
                        let hrs = Int(debrief.duration / 3600)
                        let mins = (Int(debrief.duration) % 3600) / 60
                        Text("\(hrs)h \(mins)m session")
                            .font(.customFont(.customRegular, size: 12))
                            .foregroundColor(Color("steelBlue"))
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("\(debrief.totalCatches)")
                            .font(.customFont(.customBlack, size: 24))
                            .foregroundColor(Color("goldenAmber"))
                        Text("catches")
                            .font(.customFont(.customRegular, size: 10))
                            .foregroundColor(Color("steelBlue"))
                    }
                }
                
                Divider().background(Color("steelBlue").opacity(0.15))
                
                Text(debrief.summary)
                    .font(.customFont(.customMedium, size: 13))
                    .foregroundColor(Color("frostWhite"))
                    .fixedSize(horizontal: false, vertical: true)
                
                if let bs = debrief.bestSpot {
                    HStack(spacing: 6) {
                        Image(systemName: "mappin.circle.fill").foregroundColor(Color("iceTeal")).font(.system(size: 14))
                        Text("Best Spot: \(bs)")
                            .font(.customFont(.customRegular, size: 12)).foregroundColor(Color("iceTeal"))
                    }
                }
                if let bt = debrief.bestTimeWindow {
                    HStack(spacing: 6) {
                        Image(systemName: "clock.fill").foregroundColor(Color("goldenAmber")).font(.system(size: 14))
                        Text("Peak Time: \(bt)")
                            .font(.customFont(.customRegular, size: 12)).foregroundColor(Color("goldenAmber"))
                    }
                }
                if let bb = debrief.bestBait {
                    HStack(spacing: 6) {
                        Image(systemName: "scope").foregroundColor(Color("warmOrange")).font(.system(size: 14))
                        Text("Best Bait: \(bb)")
                            .font(.customFont(.customRegular, size: 12)).foregroundColor(Color("warmOrange"))
                    }
                }
                if let w = debrief.totalWeight, w > 0 {
                    HStack(spacing: 6) {
                        Image(systemName: "scalemass.fill").foregroundColor(Color("softLavender")).font(.system(size: 14))
                        Text("Total Weight: \(String(format: "%.0f", w))g")
                            .font(.customFont(.customRegular, size: 12)).foregroundColor(Color("softLavender"))
                    }
                }
                
                if !debrief.recommendations.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Recommendations")
                            .font(.customFont(.customBold, size: 13))
                            .foregroundColor(Color("goldenAmber"))
                            .padding(.top, 4)
                        ForEach(Array(debrief.recommendations.enumerated()), id: \.offset) { idx, rec in
                            HStack(alignment: .top, spacing: 8) {
                                Text("\(idx + 1).")
                                    .font(.customFont(.customBold, size: 12))
                                    .foregroundColor(Color("goldenAmber"))
                                    .frame(width: 16, alignment: .trailing)
                                Text(rec)
                                    .font(.customFont(.customRegular, size: 12))
                                    .foregroundColor(Color("paleIce"))
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                }
            }
        }
        .padding(.horizontal, AppDimensions.screenPadding)
    }
    
    private var createView: some View {
        VStack(spacing: 14) {
            HStack {
                Button { withAnimation { showCreate = false } } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left").font(.system(size: 13, weight: .semibold))
                        Text("Back").font(.customFont(.customMedium, size: 13))
                    }.foregroundColor(Color("iceTeal"))
                }
                Spacer()
            }.padding(.horizontal, AppDimensions.screenPadding)
            
            TexturedCard(accent: Color("paleIce")) {
                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader("Session Duration", icon: "clock.fill")
                    StepperRow("Hours", value: $sessionDuration, range: 0.5...24, step: 0.5, unit: "h", accent: Color("paleIce"))
                }
            }
            .padding(.horizontal, AppDimensions.screenPadding)
            
            if !data.catches.isEmpty {
                TexturedCard(accent: Color("goldenAmber")) {
                    VStack(alignment: .leading, spacing: 10) {
                        SectionHeader("Select Catches", icon: "tray.full.fill")
                        Text("Pick catches from this session:")
                            .font(.customFont(.customRegular, size: 12))
                            .foregroundColor(Color("steelBlue"))
                        
                        let today = data.catches.filter { Calendar.current.isDateInToday($0.date) }
                        let recentCatches = today.isEmpty ? Array(data.catches.suffix(10)) : today
                        
                        ForEach(recentCatches) { c in
                            Button {
                                if sessionCatchIds.contains(c.id) {
                                    sessionCatchIds.removeAll { $0 == c.id }
                                } else {
                                    sessionCatchIds.append(c.id)
                                }
                            } label: {
                                HStack {
                                    Image(systemName: sessionCatchIds.contains(c.id) ? "checkmark.circle.fill" : "circle")
                                        .foregroundColor(sessionCatchIds.contains(c.id) ? Color("goldenAmber") : Color("steelBlue"))
                                    Text("\(c.fish.icon) \(c.fish.title)")
                                        .font(.customFont(.customMedium, size: 13))
                                        .foregroundColor(Color("frostWhite"))
                                    if let w = c.weight {
                                        Text("\(String(format: "%.0f", w))g")
                                            .font(.customFont(.customRegular, size: 12))
                                            .foregroundColor(Color("paleIce"))
                                    }
                                    Spacer()
                                    Text(c.time, style: .time)
                                        .font(.customFont(.customRegular, size: 11))
                                        .foregroundColor(Color("steelBlue"))
                                }
                            }
                        }
                        
                        Button {
                            let recentCatches = data.catches.filter { Calendar.current.isDateInToday($0.date) }
                            let targets = recentCatches.isEmpty ? Array(data.catches.suffix(10)) : recentCatches
                            sessionCatchIds = targets.map(\.id)
                        } label: {
                            Text("Select All")
                                .font(.customFont(.customMedium, size: 12))
                                .foregroundColor(Color("iceTeal"))
                        }
                    }
                }
                .padding(.horizontal, AppDimensions.screenPadding)
            }
            
            TexturedButton("Generate Debrief", icon: "doc.text.magnifyingglass", accent: Color("paleIce")) {
                let selectedCatches = data.catches.filter { sessionCatchIds.contains($0.id) }
                let debrief = data.generateDebrief(sessionCatches: selectedCatches, spots: data.spots, duration: sessionDuration * 3600, sessionId: nil)
                data.addDebrief(debrief)
                withAnimation { showCreate = false; sessionCatchIds = [] }
            }
        }
    }
}
