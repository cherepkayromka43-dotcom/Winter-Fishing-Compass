import SwiftUI

struct CatchMemoryView: View {
    @EnvironmentObject var data: DataManager
    @State private var showAdd = false
    @State private var filterFish: FishSpecies? = nil
    @State private var showInsights = false
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                statsBar
                
                if !data.catches.isEmpty {
                    insightsButton
                }
                
                if showInsights {
                    insightsView
                } else {
                    catchList
                }
            }
            .padding(.bottom, 30)
        }
        .sheet(isPresented: $showAdd) { addCatchSheet }
    }
    
    private var statsBar: some View {
        HStack(spacing: 0) {
            statBox("Total", value: "\(filteredCatches.count)", accent: Color("goldenAmber"))
            statBox("Weight", value: "\(String(format: "%.0f", filteredCatches.compactMap(\.weight).reduce(0, +)))g", accent: Color("iceTeal"))
            statBox("Species", value: "\(Set(filteredCatches.map(\.fish)).count)", accent: Color("softLavender"))
            
            Button { showAdd = true } label: {
                VStack(spacing: 4) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 22))
                        .foregroundColor(Color("goldenAmber"))
                    Text("Add")
                        .font(.customFont(.customBold, size: 10))
                        .foregroundColor(Color("goldenAmber"))
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(10)
        .frostGlass()
        .padding(.horizontal, AppDimensions.screenPadding)
    }
    
    private func statBox(_ title: String, value: String, accent: Color) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.customFont(.customBlack, size: 18))
                .foregroundColor(accent)
            Text(title)
                .font(.customFont(.customRegular, size: 10))
                .foregroundColor(Color("steelBlue"))
        }
        .frame(maxWidth: .infinity)
    }
    
    private var insightsButton: some View {
        Button { withAnimation { showInsights.toggle() } } label: {
            HStack {
                Image(systemName: showInsights ? "chart.bar.fill" : "chart.bar")
                    .foregroundColor(Color("goldenAmber"))
                Text(showInsights ? "Show Catches" : "Show Insights")
                    .font(.customFont(.customMedium, size: 13))
                    .foregroundColor(Color("goldenAmber"))
                Spacer()
            }
            .padding(.horizontal, AppDimensions.screenPadding)
        }
    }
    
    private var insightsView: some View {
        VStack(spacing: 12) {
            let byFish = Dictionary(grouping: data.catches, by: \.fish)
            let sorted = byFish.sorted { $0.value.count > $1.value.count }
            
            TexturedCard(accent: Color("goldenAmber")) {
                VStack(alignment: .leading, spacing: 8) {
                    SectionHeader("Catch Breakdown", icon: "chart.bar.fill")
                    ForEach(sorted, id: \.key) { fish, catches in
                        HStack {
                            Text("\(fish.icon) \(fish.title)")
                                .font(.customFont(.customMedium, size: 13))
                                .foregroundColor(Color("frostWhite"))
                            Spacer()
                            Text("\(catches.count)")
                                .font(.customFont(.customBlack, size: 14))
                                .foregroundColor(Color("goldenAmber"))
                        }
                        GeometryReader { geo in
                            let maxCount = sorted.first?.value.count ?? 1
                            let ratio = CGFloat(catches.count) / CGFloat(maxCount)
                            RoundedRectangle(cornerRadius: 3)
                                .fill(Color("goldenAmber").opacity(0.3))
                                .frame(width: geo.size.width * ratio, height: 6)
                        }
                        .frame(height: 6)
                    }
                }
            }
            .padding(.horizontal, AppDimensions.screenPadding)
            
            let byBait = Dictionary(grouping: data.catches, by: \.bait)
            let sortedBait = byBait.sorted { $0.value.count > $1.value.count }
            
            TexturedCard(accent: Color("warmOrange")) {
                VStack(alignment: .leading, spacing: 8) {
                    SectionHeader("Best Baits", icon: "scalemass.fill")
                    ForEach(sortedBait.prefix(5), id: \.key) { bait, catches in
                        HStack {
                            Text("\(bait.icon) \(bait.title)")
                                .font(.customFont(.customMedium, size: 13))
                                .foregroundColor(Color("frostWhite"))
                            Spacer()
                            Text("\(catches.count) fish")
                                .font(.customFont(.customBold, size: 12))
                                .foregroundColor(Color("warmOrange"))
                        }
                    }
                }
            }
            .padding(.horizontal, AppDimensions.screenPadding)
            
            TexturedCard(accent: Color("iceTeal")) {
                VStack(alignment: .leading, spacing: 8) {
                    SectionHeader("Conditions That Work", icon: "sparkles")
                    
                    let avgDepth = data.catches.isEmpty ? 0 : data.catches.map(\.depth).reduce(0, +) / Double(data.catches.count)
                    InfoRow("Average Depth", value: "\(String(format: "%.1f", avgDepth))m", accent: Color("iceTeal"))
                    
                    if !data.catches.isEmpty {
                        let sorted = data.catches.sorted { $0.time < $1.time }
                        let peakHour = Dictionary(grouping: sorted) { Calendar.current.component(.hour, from: $0.time) }
                            .max { $0.value.count < $1.value.count }
                        if let ph = peakHour {
                            InfoRow("Peak Hour", value: "\(ph.key):00–\(ph.key + 1):00", accent: Color("goldenAmber"))
                        }
                    }
                    
                    if let best = data.catches.max(by: { ($0.weight ?? 0) < ($1.weight ?? 0) }), let w = best.weight {
                        InfoRow("Best Catch", value: "\(best.fish.title) \(String(format: "%.0f", w))g", accent: Color("warmOrange"))
                    }
                }
            }
            .padding(.horizontal, AppDimensions.screenPadding)
        }
    }
    
    private var catchList: some View {
        VStack(spacing: 10) {
            if !data.catches.isEmpty {
                filterBar
            }
            
            ForEach(filteredCatches.sorted(by: { $0.date > $1.date })) { record in
                catchCard(record)
            }
            
            if filteredCatches.isEmpty {
                EmptyStateView(icon: "tray", title: "No Catches", subtitle: "Log your first catch to start building your memory")
            }
        }
    }
    
    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                Button {
                    filterFish = nil
                } label: {
                    Text("All")
                        .font(.customFont(filterFish == nil ? .customBold : .customRegular, size: 12))
                        .foregroundColor(filterFish == nil ? Color("deepNavy") : Color("paleIce"))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(
                            Capsule().fill(filterFish == nil ? Color("goldenAmber") : Color("cardBg").opacity(0.6))
                        )
                }
                
                let species = Set(data.catches.map(\.fish))
                ForEach(Array(species).sorted(by: { $0.rawValue < $1.rawValue })) { fish in
                    Button {
                        filterFish = fish
                    } label: {
                        Text("\(fish.icon) \(fish.title)")
                            .font(.customFont(filterFish == fish ? .customBold : .customRegular, size: 12))
                            .foregroundColor(filterFish == fish ? Color("deepNavy") : Color("paleIce"))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                Capsule().fill(filterFish == fish ? Color("goldenAmber") : Color("cardBg").opacity(0.6))
                            )
                    }
                }
            }
            .padding(.horizontal, AppDimensions.screenPadding)
        }
    }
    
    private func catchCard(_ record: CatchRecord) -> some View {
        TexturedCard(accent: Color("goldenAmber")) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text(record.fish.icon)
                        Text(record.fish.title)
                            .font(.customFont(.customBold, size: 15))
                            .foregroundColor(Color("frostWhite"))
                    }
                    HStack(spacing: 10) {
                        if let w = record.weight {
                            Text("\(String(format: "%.0f", w))g")
                                .font(.customFont(.customMedium, size: 12))
                                .foregroundColor(Color("goldenAmber"))
                        }
                        if let l = record.length {
                            Text("\(String(format: "%.0f", l))cm")
                                .font(.customFont(.customMedium, size: 12))
                                .foregroundColor(Color("iceTeal"))
                        }
                        Text("\(String(format: "%.1f", record.depth))m")
                            .font(.customFont(.customRegular, size: 12))
                            .foregroundColor(Color("steelBlue"))
                    }
                    HStack(spacing: 6) {
                        Text("\(record.bait.icon) \(record.bait.title)")
                            .font(.customFont(.customRegular, size: 11))
                            .foregroundColor(Color("paleIce"))
                        if let spot = data.spots.first(where: { $0.id == record.spotId }) {
                            Text("@ \(spot.name)")
                                .font(.customFont(.customRegular, size: 11))
                                .foregroundColor(Color("steelBlue"))
                                .lineLimit(1)
                        }
                    }
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text(record.time, style: .time)
                        .font(.customFont(.customBold, size: 13))
                        .foregroundColor(Color("frostWhite"))
                    Text(record.date, style: .date)
                        .font(.customFont(.customRegular, size: 11))
                        .foregroundColor(Color("steelBlue").opacity(0.6))
                }
            }
        }
        .padding(.horizontal, AppDimensions.screenPadding)
        .contextMenu {
            Button(role: .destructive) { data.deleteCatch(record.id) } label: {
                SwiftUI.Label("Delete", systemImage: "trash")
            }
        }
    }
    
    private var filteredCatches: [CatchRecord] {
        if let f = filterFish { return data.catches.filter { $0.fish == f } }
        return data.catches
    }
    
    @ViewBuilder
    private var addCatchSheet: some View {
        AddCatchSheet { record in
            data.addCatch(record)
            showAdd = false
        }
    }
}

struct AddCatchSheet: View {
    let onSave: (CatchRecord) -> Void
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var data: DataManager
    @State private var fish: FishSpecies = .perch
    @State private var weight: Double = 200
    @State private var length: Double = 20
    @State private var depth: Double = 3
    @State private var bait: BaitType = .mormyshka
    @State private var selectedSpotId: UUID? = nil
    @State private var notes = ""
    
    var body: some View {
        ZStack {
            Color("deepNavy").ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    Text("Log Catch")
                        .font(.customFont(.customBold, size: 22))
                        .foregroundColor(Color("frostWhite"))
                        .padding(.top, 24)
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Species")
                            .font(.customFont(.customRegular, size: 12))
                            .foregroundColor(Color("steelBlue"))
                        ChipSelector(items: Array(FishSpecies.allCases.prefix(6)), selected: $fish, label: { "\($0.icon) \($0.title)" }, accent: Color("goldenAmber"))
                        ChipSelector(items: Array(FishSpecies.allCases.dropFirst(6)), selected: $fish, label: { "\($0.icon) \($0.title)" }, accent: Color("goldenAmber"))
                        
                        StepperRow("Weight", value: $weight, range: 10...10000, step: 10, unit: "g", accent: Color("goldenAmber"))
                        StepperRow("Length", value: $length, range: 5...120, step: 1, unit: "cm", accent: Color("iceTeal"))
                        StepperRow("Depth", value: $depth, range: 0.5...20, step: 0.5, unit: "m", accent: Color("steelBlue"))
                        
                        Text("Bait")
                            .font(.customFont(.customRegular, size: 12))
                            .foregroundColor(Color("steelBlue"))
                        ChipSelector(items: Array(BaitType.allCases.prefix(4)), selected: $bait, label: { "\($0.icon) \($0.title)" }, accent: Color("warmOrange"))
                        ChipSelector(items: Array(BaitType.allCases.dropFirst(4)), selected: $bait, label: { "\($0.icon) \($0.title)" }, accent: Color("warmOrange"))
                        
                        if !data.spots.isEmpty {
                            Text("Spot")
                                .font(.customFont(.customRegular, size: 12))
                                .foregroundColor(Color("steelBlue"))
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(data.spots) { spot in
                                        Button {
                                            selectedSpotId = selectedSpotId == spot.id ? nil : spot.id
                                        } label: {
                                            Text(spot.name)
                                                .font(.customFont(selectedSpotId == spot.id ? .customBold : .customRegular, size: 12))
                                                .foregroundColor(selectedSpotId == spot.id ? Color("deepNavy") : Color("paleIce"))
                                                .padding(.horizontal, 12)
                                                .padding(.vertical, 7)
                                                .background(
                                                    RoundedRectangle(cornerRadius: 20)
                                                        .fill(selectedSpotId == spot.id ? Color("iceTeal") : Color("cardBg").opacity(0.6))
                                                )
                                        }
                                    }
                                }
                            }
                        }
                        
                        FieldInput(title: "Notes", text: $notes, placeholder: "Optional notes")
                    }
                    .padding(.horizontal, 20)
                    
                    TexturedButton("Save Catch", icon: "checkmark", accent: Color("goldenAmber")) {
                        let record = CatchRecord(fish: fish, weight: weight, length: length, depth: depth, bait: bait, spotId: selectedSpotId, notes: notes)
                        onSave(record)
                    }
                    .padding(.top, 8)
                    
                    Spacer()
                }
            }
        }
    }
}
