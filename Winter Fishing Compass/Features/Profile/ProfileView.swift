import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var data: DataManager
    @State private var showResetConfirm = false
    @State private var isEditing = false
    @State private var editName = ""
    @State private var editExperience: ExperienceLevel = .beginner
    @State private var editFish: FishSpecies = .perch
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                Text("Profile")
                    .font(.customFont(.customBold, size: 24))
                    .foregroundColor(Color("frostWhite"))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, AppDimensions.screenPadding)
                    .padding(.top, 8)
                
                profileHeader
                statsGrid
                achievementsSection
                catchBreakdown
                activitySection
                
                editSection
                dangerZone
                
                Spacer().frame(height: 20)
            }
        }
        .alert(isPresented: $showResetConfirm) {
            Alert(
                title: Text("Reset All Data?"),
                message: Text("This will permanently delete all your catches, spots, sessions, and settings. This action cannot be undone."),
                primaryButton: .destructive(Text("Reset Everything")) {
                    data.resetAll()
                },
                secondaryButton: .cancel()
            )
        }
    }
    
    private var profileHeader: some View {
        TexturedCard(accent: Color("goldenAmber")) {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(colors: [Color("goldenAmber"), Color("warmOrange")], startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                        .frame(width: 64, height: 64)
                    TextureOverlay()
                        .clipShape(Circle())
                        .frame(width: 64, height: 64)
                        .opacity(0.3)
                    Text(String(data.profile.name.prefix(1)).uppercased())
                        .font(.customFont(.customBlack, size: 28))
                        .foregroundColor(Color("deepNavy"))
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(data.profile.name.isEmpty ? "Angler" : data.profile.name)
                        .font(.customFont(.customBlack, size: 20))
                        .foregroundColor(Color("frostWhite"))
                    Text(data.profile.experienceLevel.title)
                        .font(.customFont(.customMedium, size: 13))
                        .foregroundColor(Color("goldenAmber"))
                    HStack(spacing: 4) {
                        Image(systemName: "calendar")
                            .font(.system(size: 11))
                        Text("Joined \(data.profile.joinDate, style: .date)")
                            .font(.customFont(.customRegular, size: 11))
                    }
                    .foregroundColor(Color("steelBlue"))
                }
                Spacer()
            }
        }
        .padding(.horizontal, AppDimensions.screenPadding)
    }
    
    private var statsGrid: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                statCard("Sessions", value: "\(data.profile.totalSessions)", icon: "safari.fill", accent: Color("goldenAmber"))
                statCard("Catches", value: "\(data.profile.totalCatches)", icon: "tray.full.fill", accent: Color("iceTeal"))
            }
            HStack(spacing: 12) {
                statCard("Total Weight", value: "\(String(format: "%.0f", data.profile.totalWeight))g", icon: "scalemass.fill", accent: Color("warmOrange"))
                statCard("Best Catch", value: "\(String(format: "%.0f", data.profile.bestCatchWeight))g", icon: "star.fill", accent: Color("softLavender"))
            }
            HStack(spacing: 12) {
                statCard("Spots", value: "\(data.spots.count)", icon: "mappin.and.ellipse", accent: Color("steelBlue"))
                statCard("Debriefs", value: "\(data.debriefs.count)", icon: "doc.text.fill", accent: Color("paleIce"))
            }
        }
        .padding(.horizontal, AppDimensions.screenPadding)
    }
    
    private func statCard(_ title: String, value: String, icon: String, accent: Color) -> some View {
        TexturedCard(accent: accent) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(accent)
                    .frame(width: 24)
                VStack(alignment: .leading, spacing: 2) {
                    Text(value)
                        .font(.customFont(.customBlack, size: 18))
                        .foregroundColor(Color("frostWhite"))
                    Text(title)
                        .font(.customFont(.customRegular, size: 11))
                        .foregroundColor(Color("steelBlue"))
                }
                Spacer()
            }
        }
    }
    
    private var achievementsSection: some View {
        TexturedCard(accent: Color("goldenAmber")) {
            VStack(alignment: .leading, spacing: 10) {
                SectionHeader("Achievements", icon: "trophy.fill")
                
                achievementRow("First Blood", desc: "Log your first catch", done: data.profile.totalCatches >= 1, accent: Color("goldenAmber"))
                achievementRow("Explorer", desc: "Create 3 fishing spots", done: data.spots.count >= 3, accent: Color("iceTeal"))
                achievementRow("Tactician", desc: "Use tactic engine 5 times", done: data.tacticEntries.count >= 5, accent: Color("softLavender"))
                achievementRow("Safety First", desc: "Complete 3 ice assessments", done: data.iceAssessments.count >= 3, accent: Color("coralRed"))
                achievementRow("Analyst", desc: "Generate 3 debriefs", done: data.debriefs.count >= 3, accent: Color("paleIce"))
                achievementRow("Big Catch", desc: "Catch a fish over 1kg", done: data.profile.bestCatchWeight >= 1000, accent: Color("warmOrange"))
                achievementRow("Veteran", desc: "Complete 10 sessions", done: data.profile.totalSessions >= 10, accent: Color("steelBlue"))
                achievementRow("Lure Master", desc: "Log 5 lure rotation sessions", done: data.lureSessions.count >= 5, accent: Color("warmOrange"))
            }
        }
        .padding(.horizontal, AppDimensions.screenPadding)
    }
    
    private func achievementRow(_ title: String, desc: String, done: Bool, accent: Color) -> some View {
        HStack(spacing: 10) {
            Image(systemName: done ? "trophy.fill" : "trophy")
                .foregroundColor(done ? accent : Color("steelBlue").opacity(0.3))
                .font(.system(size: 16))
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.customFont(done ? .customBold : .customRegular, size: 13))
                    .foregroundColor(done ? Color("frostWhite") : Color("steelBlue"))
                Text(desc)
                    .font(.customFont(.customRegular, size: 11))
                    .foregroundColor(Color("steelBlue").opacity(0.6))
            }
            Spacer()
            if done {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(accent)
                    .font(.system(size: 16))
            }
        }
    }
    
    private var catchBreakdown: some View {
        Group {
            if !data.catches.isEmpty {
                TexturedCard(accent: Color("iceTeal")) {
                    VStack(alignment: .leading, spacing: 10) {
                        SectionHeader("Your Fish", icon: "chart.bar.fill")
                        let byFish = Dictionary(grouping: data.catches, by: \.fish)
                        let sorted = byFish.sorted { $0.value.count > $1.value.count }
                        ForEach(sorted.prefix(5), id: \.key) { fish, records in
                            HStack {
                                Text("\(fish.icon) \(fish.title)")
                                    .font(.customFont(.customMedium, size: 13))
                                    .foregroundColor(Color("frostWhite"))
                                Spacer()
                                Text("\(records.count)")
                                    .font(.customFont(.customBlack, size: 14))
                                    .foregroundColor(Color("iceTeal"))
                                let w = records.compactMap(\.weight).reduce(0, +)
                                if w > 0 {
                                    Text("(\(String(format: "%.0f", w))g)")
                                        .font(.customFont(.customRegular, size: 11))
                                        .foregroundColor(Color("steelBlue"))
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, AppDimensions.screenPadding)
            }
        }
    }
    
    private var activitySection: some View {
        TexturedCard(accent: Color("steelBlue")) {
            VStack(alignment: .leading, spacing: 8) {
                SectionHeader("Activity Summary", icon: "arrow.up.right")
                
                InfoRow("Bite Sessions", value: "\(data.biteSessions.count)", accent: Color("goldenAmber"))
                InfoRow("Ice Checks", value: "\(data.iceAssessments.count)", accent: Color("coralRed"))
                InfoRow("Drill Plans", value: "\(data.drillSessions.count)", accent: Color("steelBlue"))
                InfoRow("Lure Sessions", value: "\(data.lureSessions.count)", accent: Color("warmOrange"))
                InfoRow("Tactic Entries", value: "\(data.tacticEntries.count)", accent: Color("softLavender"))
                InfoRow("Trip Checklists", value: "\(data.checklists.count)", accent: Color("iceTeal"))
                
                let successRate: String = {
                    let total = data.tacticEntries.filter { $0.wasSuccessful != nil }.count
                    let wins = data.tacticEntries.filter { $0.wasSuccessful == true }.count
                    guard total > 0 else { return "—" }
                    return "\(Int(Double(wins) / Double(total) * 100))%"
                }()
                InfoRow("Tactic Success Rate", value: successRate, accent: Color("goldenAmber"))
            }
        }
        .padding(.horizontal, AppDimensions.screenPadding)
    }
    
    private var editSection: some View {
        VStack(spacing: 0) {
            Button {
                editName = data.profile.name
                editExperience = data.profile.experienceLevel
                editFish = data.profile.favoriteFish
                withAnimation { isEditing.toggle() }
            } label: {
                HStack {
                    Image(systemName: "pencil.circle.fill")
                        .foregroundColor(Color("iceTeal"))
                    Text(isEditing ? "Close Editor" : "Edit Profile")
                        .font(.customFont(.customMedium, size: 14))
                        .foregroundColor(Color("iceTeal"))
                    Spacer()
                    Image(systemName: isEditing ? "chevron.up" : "chevron.down")
                        .foregroundColor(Color("steelBlue"))
                        .font(.system(size: 12))
                }
                .padding(14)
                .frostGlass()
            }
            .padding(.horizontal, AppDimensions.screenPadding)
            
            if isEditing {
                TexturedCard(accent: Color("iceTeal")) {
                    VStack(alignment: .leading, spacing: 12) {
                        FieldInput(title: "Name", text: $editName, placeholder: "Your name")
                        
                        Text("Experience")
                            .font(.customFont(.customRegular, size: 12))
                            .foregroundColor(Color("steelBlue"))
                        ChipSelector(items: ExperienceLevel.allCases, selected: $editExperience, label: { $0.title }, accent: Color("goldenAmber"))
                        
                        Text("Favorite Fish")
                            .font(.customFont(.customRegular, size: 12))
                            .foregroundColor(Color("steelBlue"))
                        ChipSelector(items: Array(FishSpecies.allCases.prefix(6)), selected: $editFish, label: { "\($0.icon) \($0.title)" }, accent: Color("iceTeal"))
                        
                        TexturedButton("Save Changes", icon: "checkmark", accent: Color("iceTeal")) {
                            var p = data.profile
                            p.name = editName.isEmpty ? "Angler" : editName
                            p.experienceLevel = editExperience
                            p.favoriteFish = editFish
                            data.updateProfile(p)
                            withAnimation { isEditing = false }
                        }
                    }
                }
                .padding(.horizontal, AppDimensions.screenPadding)
                .padding(.top, 8)
            }
        }
    }
    
    private var dangerZone: some View {
        VStack(spacing: 8) {
            Divider().background(Color("coralRed").opacity(0.2)).padding(.horizontal, 30).padding(.top, 10)
            
            Button {
                showResetConfirm = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "trash.fill")
                    Text("Reset All Data")
                        .font(.customFont(.customBold, size: 14))
                }
                .foregroundColor(Color("coralRed"))
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: AppDimensions.buttonCorner)
                        .stroke(Color("coralRed").opacity(0.4), lineWidth: 1)
                        .background(
                            RoundedRectangle(cornerRadius: AppDimensions.buttonCorner)
                                .fill(Color("coralRed").opacity(0.08))
                        )
                )
            }
            
            Text("This will permanently delete all your data")
                .font(.customFont(.customRegular, size: 11))
                .foregroundColor(Color("steelBlue").opacity(0.5))
        }
    }
}
