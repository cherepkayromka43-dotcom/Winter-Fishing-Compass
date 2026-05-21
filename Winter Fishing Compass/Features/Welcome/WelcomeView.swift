import SwiftUI

struct WelcomeView: View {
    @EnvironmentObject var coordinator: CompassCoordinator
    @EnvironmentObject var data: DataManager
    @State private var currentPage = 0
    @State private var userName = ""
    @State private var selectedExperience: ExperienceLevel = .beginner
    @State private var selectedFish: FishSpecies = .perch
    @State private var appeared = false
    
    private let pages = [
        OnboardingPage(icon: "safari.fill", color: "goldenAmber", title: "Personal Bite Compass", desc: "AI-powered bite probability engine that learns from YOUR fishing history and adapts to your style."),
        OnboardingPage(icon: "mappin.and.ellipse", color: "iceTeal", title: "Smart Spot Tracking", desc: "Rank your favorite spots, track performance, and get recommendations on where to start each trip."),
        OnboardingPage(icon: "shield.fill", color: "coralRed", title: "Ice Safety First", desc: "Quick ice risk assessment based on thickness, color, conditions. Stay safe on every trip."),
        OnboardingPage(icon: "lightbulb.fill", color: "softLavender", title: "Tactic & Lure Coach", desc: "Real-time suggestions when bite slows down. Smart lure rotation timer that learns what works for you."),
        OnboardingPage(icon: "doc.text.magnifyingglass", color: "paleIce", title: "Session Debrief", desc: "Automatic post-trip analysis: best spots, peak times, top baits — plus recommendations for next time."),
    ]
    
    var body: some View {
        VStack(spacing: 0) {
            if currentPage < pages.count {
                onboardingContent
            } else {
                profileSetup
            }
        }
        .opacity(appeared ? 1 : 0)
        .onAppear {
            withAnimation(.easeOut(duration: 0.5)) { appeared = true }
        }
    }
    
    private var onboardingContent: some View {
        VStack(spacing: 0) {
            Spacer()
            
            let page = pages[currentPage]
            
            ZStack {
                Circle()
                    .fill(Color(page.color).opacity(0.1))
                    .frame(width: 140, height: 140)
                Image(systemName: page.icon)
                    .font(.system(size: 52))
                    .foregroundColor(Color(page.color))
                    .shadow(color: Color(page.color).opacity(0.4), radius: 10)
            }
            .padding(.bottom, 30)
            
            Text(page.title)
                .font(.customFont(.customBlack, size: 24))
                .foregroundColor(Color("frostWhite"))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
            
            Text(page.desc)
                .font(.customFont(.customRegular, size: 15))
                .foregroundColor(Color("paleIce"))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 36)
                .padding(.top, 12)
                .fixedSize(horizontal: false, vertical: true)
            
            Spacer()
            
            HStack(spacing: 8) {
                ForEach(0..<pages.count + 1, id: \.self) { i in
                    Circle()
                        .fill(i == currentPage ? Color("iceTeal") : Color("steelBlue").opacity(0.3))
                        .frame(width: i == currentPage ? 10 : 6, height: i == currentPage ? 10 : 6)
                        .animation(.spring(), value: currentPage)
                }
            }
            .padding(.bottom, 24)
            
            HStack {
                if currentPage > 0 {
                    OutlineButton("Back", icon: "chevron.left", accent: Color("steelBlue")) {
                        withAnimation { currentPage -= 1 }
                    }
                }
                Spacer()
                TexturedButton("Next", icon: "chevron.right", accent: Color("iceTeal")) {
                    withAnimation(.spring()) { currentPage += 1 }
                }
            }
            .padding(.horizontal, AppDimensions.screenPadding)
            .padding(.bottom, 40)
        }
    }
    
    private var profileSetup: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                Spacer().frame(height: 20)
                
                Text("Set Up Your Profile")
                    .font(.customFont(.customBlack, size: 26))
                    .foregroundColor(Color("frostWhite"))
                
                Text("Personalize your experience")
                    .font(.customFont(.customRegular, size: 14))
                    .foregroundColor(Color("steelBlue"))
                
                VStack(spacing: 16) {
                    FieldInput(title: "Your Name", text: $userName, placeholder: "Enter your name")
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Experience Level")
                            .font(.customFont(.customRegular, size: 12))
                            .foregroundColor(Color("steelBlue"))
                        ChipSelector(
                            items: ExperienceLevel.allCases,
                            selected: $selectedExperience,
                            label: { $0.title },
                            accent: Color("goldenAmber")
                        )
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Favorite Target Fish")
                            .font(.customFont(.customRegular, size: 12))
                            .foregroundColor(Color("steelBlue"))
                        ChipSelector(
                            items: Array(FishSpecies.allCases.prefix(6)),
                            selected: $selectedFish,
                            label: { "\($0.icon) \($0.title)" },
                            accent: Color("iceTeal")
                        )
                        ChipSelector(
                            items: Array(FishSpecies.allCases.dropFirst(6)),
                            selected: $selectedFish,
                            label: { "\($0.icon) \($0.title)" },
                            accent: Color("iceTeal")
                        )
                    }
                }
                .padding(AppDimensions.cardPadding)
                .frostGlass()
                .padding(.horizontal, AppDimensions.screenPadding)
                
                HStack(spacing: 8) {
                    ForEach(0..<pages.count + 1, id: \.self) { i in
                        Circle()
                            .fill(i == currentPage ? Color("iceTeal") : Color("steelBlue").opacity(0.3))
                            .frame(width: i == currentPage ? 10 : 6, height: i == currentPage ? 10 : 6)
                    }
                }
                
                TexturedButton("Start Fishing!", icon: "arrow.right", accent: Color("goldenAmber")) {
                    var profile = UserProfile.default
                    profile.name = userName.isEmpty ? "Angler" : userName
                    profile.experienceLevel = selectedExperience
                    profile.favoriteFish = selectedFish
                    profile.joinDate = Date()
                    profile.onboardingCompleted = true
                    data.updateProfile(profile)
                    coordinator.navigate(to: .main)
                }
                .padding(.top, 8)
                
                Button {
                    var profile = UserProfile.default
                    profile.onboardingCompleted = true
                    data.updateProfile(profile)
                    coordinator.navigate(to: .main)
                } label: {
                    Text("Skip for now")
                        .font(.customFont(.customRegular, size: 13))
                        .foregroundColor(Color("steelBlue"))
                }
                .padding(.bottom, 40)
            }
        }
    }
}

private struct OnboardingPage {
    let icon: String
    let color: String
    let title: String
    let desc: String
}
