import SwiftUI

struct SpotRankerView: View {
    @EnvironmentObject var data: DataManager
    @State private var showAdd = false
    @State private var editSpot: FishingSpot? = nil
    @State private var showVisitLog = false
    @State private var visitSpotId: UUID? = nil
    @State private var visitCatches: Int = 0
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                if !data.spots.isEmpty {
                    todayRecommendation
                }
                
                HStack {
                    SectionHeader("Your Spots", icon: "mappin.and.ellipse")
                    Spacer()
                    CompactTexturedButton("Add Spot", icon: "plus", accent: Color("iceTeal")) {
                        showAdd = true
                    }
                }
                .padding(.horizontal, AppDimensions.screenPadding)
                
                if data.spots.isEmpty {
                    EmptyStateView(icon: "mappin.slash", title: "No Spots Yet", subtitle: "Add your fishing spots to start ranking them")
                        .padding(.top, 20)
                } else {
                    let ranked = data.rankedSpots()
                    ForEach(Array(ranked.enumerated()), id: \.element.id) { idx, spot in
                        spotCard(spot, rank: idx + 1)
                    }
                }
            }
            .padding(.bottom, 30)
        }
        .sheet(isPresented: $showAdd) { addSpotSheet }
        .sheet(item: $editSpot) { spot in editSpotSheet(spot) }
        .sheet(isPresented: $showVisitLog) { visitLogSheet }
    }
    
    private var todayRecommendation: some View {
        let ranked = data.rankedSpots()
        let top = Array(ranked.prefix(min(3, ranked.count)))
        return TexturedCard(accent: Color("goldenAmber")) {
            VStack(alignment: .leading, spacing: 8) {
                SectionHeader("Today's Pick", icon: "star.fill")
                ForEach(Array(top.enumerated()), id: \.element.id) { idx, spot in
                    HStack(spacing: 8) {
                        Text("#\(idx + 1)")
                            .font(.customFont(.customBlack, size: 16))
                            .foregroundColor(Color("goldenAmber"))
                            .frame(width: 30)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(spot.name)
                                .font(.customFont(.customBold, size: 14))
                                .foregroundColor(Color("frostWhite"))
                            Text("\(String(format: "%.1f", spot.depth))m • \(spot.bottomType.title)")
                                .font(.customFont(.customRegular, size: 11))
                                .foregroundColor(Color("paleIce"))
                        }
                        Spacer()
                        Text("\(Int(data.spotScore(spot)))")
                            .font(.customFont(.customBlack, size: 18))
                            .foregroundColor(Color("iceTeal"))
                    }
                    if idx < top.count - 1 {
                        Divider().background(Color("steelBlue").opacity(0.2))
                    }
                }
            }
        }
        .padding(.horizontal, AppDimensions.screenPadding)
    }
    
    private func spotCard(_ spot: FishingSpot, rank: Int) -> some View {
        TexturedCard(accent: rank <= 3 ? Color("iceTeal") : Color("steelBlue")) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    ZStack {
                        Circle()
                            .fill(rank <= 3 ? Color("iceTeal").opacity(0.2) : Color("steelBlue").opacity(0.15))
                            .frame(width: 32, height: 32)
                        Text("#\(rank)")
                            .font(.customFont(.customBlack, size: 13))
                            .foregroundColor(rank <= 3 ? Color("iceTeal") : Color("steelBlue"))
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(spot.name)
                            .font(.customFont(.customBold, size: 15))
                            .foregroundColor(Color("frostWhite"))
                        Text("\(String(format: "%.1f", spot.depth))m • \(spot.bottomType.title)")
                            .font(.customFont(.customRegular, size: 12))
                            .foregroundColor(Color("paleIce"))
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("\(Int(data.spotScore(spot)))")
                            .font(.customFont(.customBlack, size: 22))
                            .foregroundColor(Color("goldenAmber"))
                        Text("score")
                            .font(.customFont(.customRegular, size: 10))
                            .foregroundColor(Color("steelBlue"))
                    }
                }
                
                HStack(spacing: 16) {
                    Label("\(spot.visits) visits", systemImage: "figure.walk")
                    if let last = spot.lastVisit {
                        Label(last, style: .relative)
                    }
                }
                .font(.customFont(.customRegular, size: 11))
                .foregroundColor(Color("steelBlue"))
                
                if !spot.targetFish.isEmpty {
                    HStack(spacing: 4) {
                        ForEach(spot.targetFish) { fish in
                            Text("\(fish.icon)")
                                .font(.system(size: 14))
                        }
                    }
                }
                
                HStack(spacing: 8) {
                    CompactTexturedButton("Log Visit", icon: "plus.circle", accent: Color("iceTeal")) {
                        visitSpotId = spot.id; visitCatches = 0; showVisitLog = true
                    }
                    CompactTexturedButton("Edit", icon: "pencil", accent: Color("steelBlue")) {
                        editSpot = spot
                    }
                    Spacer()
                    Button {
                        data.deleteSpot(spot.id)
                    } label: {
                        Image(systemName: "trash")
                            .font(.system(size: 14))
                            .foregroundColor(Color("coralRed").opacity(0.6))
                    }
                }
            }
        }
        .padding(.horizontal, AppDimensions.screenPadding)
    }
    
    @ViewBuilder
    private var addSpotSheet: some View {
        SpotFormSheet(title: "Add New Spot", spot: FishingSpot(name: "", depth: 3, bottomType: .mud)) { newSpot in
            data.addSpot(newSpot)
            showAdd = false
        }
    }
    
    private func editSpotSheet(_ spot: FishingSpot) -> some View {
        SpotFormSheet(title: "Edit Spot", spot: spot) { updated in
            data.updateSpot(updated)
            editSpot = nil
        }
    }
    
    @ViewBuilder
    private var visitLogSheet: some View {
        ZStack {
            Color("deepNavy").ignoresSafeArea()
            VStack(spacing: 20) {
                Text("Log Visit")
                    .font(.customFont(.customBold, size: 20))
                    .foregroundColor(Color("frostWhite"))
                    .padding(.top, 24)
                IntStepperRow("Catches", value: $visitCatches, range: 0...50, accent: Color("iceTeal"))
                    .padding(.horizontal, 20)
                TexturedButton("Save Visit", icon: "checkmark", accent: Color("iceTeal")) {
                    if let sid = visitSpotId {
                        data.recordSpotVisit(sid, catches: visitCatches)
                    }
                    showVisitLog = false
                }
                Spacer()
            }
        }
    }
}

struct SpotFormSheet: View {
    let title: String
    @State var spot: FishingSpot
    let onSave: (FishingSpot) -> Void
    
    var body: some View {
        ZStack {
            Color("deepNavy").ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    Text(title)
                        .font(.customFont(.customBold, size: 20))
                        .foregroundColor(Color("frostWhite"))
                        .padding(.top, 24)
                    
                    VStack(spacing: 12) {
                        FieldInput(title: "Spot Name", text: $spot.name, placeholder: "e.g. Left Bank Drop-off")
                        StepperRow("Depth", value: $spot.depth, range: 0.5...20, step: 0.5, unit: "m", accent: Color("iceTeal"))
                        
                        Text("Bottom Type")
                            .font(.customFont(.customRegular, size: 12))
                            .foregroundColor(Color("steelBlue"))
                            .frame(maxWidth: .infinity, alignment: .leading)
                        ChipSelector(items: BottomType.allCases, selected: $spot.bottomType, label: { $0.title }, accent: Color("iceTeal"))
                        
                        Text("Target Fish")
                            .font(.customFont(.customRegular, size: 12))
                            .foregroundColor(Color("steelBlue"))
                            .frame(maxWidth: .infinity, alignment: .leading)
                        MultiChipSelector(items: Array(FishSpecies.allCases), selected: $spot.targetFish, label: { "\($0.icon) \($0.title)" }, accent: Color("goldenAmber"))
                        
                        FieldInput(title: "Notes", text: $spot.notes, placeholder: "Any notes about this spot")
                    }
                    .padding(.horizontal, 20)
                    
                    TexturedButton("Save Spot", icon: "checkmark", accent: Color("goldenAmber")) {
                        guard !spot.name.isEmpty else { return }
                        onSave(spot)
                    }
                    .padding(.top, 8)
                    
                    Spacer()
                }
            }
        }
    }
}

private struct Label: View {
    let text: Text
    let image: String
    
    init(_ text: String, systemImage: String) {
        self.text = Text(text); self.image = systemImage
    }
    
    init(_ date: Date, style: Text.DateStyle) {
        self.text = Text(date, style: style); self.image = "calendar"
    }
    
    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: image).font(.system(size: 10))
            text
        }
    }
}
