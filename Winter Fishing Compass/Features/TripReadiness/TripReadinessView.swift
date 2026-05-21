import SwiftUI

struct TripReadinessView: View {
    @EnvironmentObject var data: DataManager
    @State private var selectedType: TripType = .fullDay
    @State private var activeChecklist: TripChecklist? = nil
    @State private var showHistory = false
    @State private var showForgottenLog = false
    @State private var forgottenItems: [String] = []
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                if showHistory {
                    historyView
                } else if let checklist = activeChecklist {
                    checklistView(checklist)
                } else {
                    setupView
                }
            }
            .padding(.bottom, 30)
        }
        .sheet(isPresented: $showForgottenLog) { forgottenSheet }
    }
    
    private var setupView: some View {
        VStack(spacing: 14) {
            if !data.checklists.isEmpty {
                Button { withAnimation { showHistory = true } } label: {
                    HStack {
                        Image(systemName: "clock.fill").foregroundColor(Color("steelBlue"))
                        Text("Past Checklists (\(data.checklists.count))")
                            .font(.customFont(.customMedium, size: 13)).foregroundColor(Color("steelBlue"))
                        Spacer()
                        Image(systemName: "chevron.right").foregroundColor(Color("steelBlue").opacity(0.5)).font(.system(size: 12))
                    }.padding(12).frostGlass()
                }.padding(.horizontal, AppDimensions.screenPadding)
            }
            
            TexturedCard(accent: Color("iceTeal")) {
                VStack(alignment: .leading, spacing: 10) {
                    SectionHeader("Trip Type", icon: "figure.walk")
                    
                    ForEach(TripType.allCases) { type in
                        Button { selectedType = type } label: {
                            HStack {
                                Text(type.title)
                                    .font(.customFont(selectedType == type ? .customBold : .customRegular, size: 14))
                                    .foregroundColor(selectedType == type ? Color("frostWhite") : Color("paleIce"))
                                Spacer()
                                if selectedType == type {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(Color("iceTeal"))
                                }
                            }
                            .padding(8)
                            .background(
                                RoundedRectangle(cornerRadius: AppDimensions.smallCorner)
                                    .fill(selectedType == type ? Color("iceTeal").opacity(0.1) : Color.clear)
                            )
                        }
                    }
                }
            }
            .padding(.horizontal, AppDimensions.screenPadding)
            
            let forgotten = data.checklists.flatMap(\.forgottenItems)
            if !forgotten.isEmpty {
                TexturedCard(accent: Color("warmOrange")) {
                    VStack(alignment: .leading, spacing: 6) {
                        SectionHeader("Watch Out!", icon: "exclamationmark.triangle.fill")
                        Text("Items you've forgotten before:")
                            .font(.customFont(.customRegular, size: 12))
                            .foregroundColor(Color("steelBlue"))
                        let counts = Dictionary(forgotten.map { ($0, 1) }, uniquingKeysWith: +)
                        ForEach(counts.sorted(by: { $0.value > $1.value }), id: \.key) { item, count in
                            HStack {
                                Image(systemName: "exclamationmark.circle.fill")
                                    .foregroundColor(Color("warmOrange"))
                                    .font(.system(size: 12))
                                Text(item)
                                    .font(.customFont(.customMedium, size: 13))
                                    .foregroundColor(Color("frostWhite"))
                                Spacer()
                                Text("\(count)x")
                                    .font(.customFont(.customBold, size: 12))
                                    .foregroundColor(Color("warmOrange"))
                            }
                        }
                    }
                }
                .padding(.horizontal, AppDimensions.screenPadding)
            }
            
            TexturedButton("Generate Checklist", icon: "checklist", accent: Color("iceTeal")) {
                let items = data.generateChecklist(for: selectedType)
                var checklist = TripChecklist(tripType: selectedType, items: items)
                data.addChecklist(checklist)
                withAnimation { activeChecklist = checklist }
                _ = checklist
            }
        }
    }
    
    private func checklistView(_ checklist: TripChecklist) -> some View {
        VStack(spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(checklist.tripType.title)
                        .font(.customFont(.customBold, size: 18))
                        .foregroundColor(Color("frostWhite"))
                    let checked = checklist.items.filter(\.isChecked).count
                    Text("\(checked)/\(checklist.items.count) items checked")
                        .font(.customFont(.customRegular, size: 13))
                        .foregroundColor(Color("steelBlue"))
                }
                Spacer()
                progressRing(checklist)
            }
            .padding(.horizontal, AppDimensions.screenPadding)
            
            ForEach(ChecklistCategory.allCases) { category in
                let catItems = checklist.items.filter { $0.category == category }
                if !catItems.isEmpty {
                    TexturedCard(accent: categoryColor(category)) {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 6) {
                                Image(systemName: category.icon)
                                    .foregroundColor(categoryColor(category))
                                    .font(.system(size: 14))
                                Text(category.title)
                                    .font(.customFont(.customBold, size: 14))
                                    .foregroundColor(Color("frostWhite"))
                                Spacer()
                                let done = catItems.filter(\.isChecked).count
                                Text("\(done)/\(catItems.count)")
                                    .font(.customFont(.customMedium, size: 12))
                                    .foregroundColor(Color("steelBlue"))
                            }
                            ForEach(catItems) { item in
                                checklistItemRow(item, in: checklist)
                            }
                        }
                    }
                    .padding(.horizontal, AppDimensions.screenPadding)
                }
            }
            
            HStack(spacing: 12) {
                if checklist.items.allSatisfy(\.isChecked) {
                    TexturedButton("Complete Trip", icon: "checkmark.circle", accent: Color("goldenAmber")) {
                        completeChecklist()
                    }
                }
                OutlineButton("Mark Forgotten", icon: "exclamationmark.triangle", accent: Color("warmOrange")) {
                    showForgottenLog = true
                }
            }
            
            OutlineButton("New Checklist", icon: "arrow.counterclockwise", accent: Color("steelBlue")) {
                withAnimation { activeChecklist = nil }
            }
        }
    }
    
    private func checklistItemRow(_ item: ChecklistItem, in checklist: TripChecklist) -> some View {
        Button {
            toggleItem(item.id)
        } label: {
            HStack(spacing: 10) {
                Image(systemName: item.isChecked ? "checkmark.square.fill" : "square")
                    .foregroundColor(item.isChecked ? Color("iceTeal") : Color("steelBlue").opacity(0.4))
                    .font(.system(size: 18))
                Text(item.name)
                    .font(.customFont(item.isChecked ? .customMedium : .customRegular, size: 13))
                    .foregroundColor(item.isChecked ? Color("frostWhite") : Color("paleIce"))
                    .strikethrough(item.isChecked, color: Color("steelBlue").opacity(0.3))
                Spacer()
                if item.timesForgotten > 0 {
                    Text("⚠️ \(item.timesForgotten)x")
                        .font(.customFont(.customRegular, size: 10))
                        .foregroundColor(Color("warmOrange"))
                }
            }
        }
    }
    
    private func toggleItem(_ itemId: UUID) {
        guard var cl = activeChecklist,
              let idx = cl.items.firstIndex(where: { $0.id == itemId }) else { return }
        cl.items[idx].isChecked.toggle()
        activeChecklist = cl
        data.updateChecklist(cl)
    }
    
    private func progressRing(_ checklist: TripChecklist) -> some View {
        let total = checklist.items.count
        let done = checklist.items.filter(\.isChecked).count
        let ratio = total > 0 ? CGFloat(done) / CGFloat(total) : 0
        return ZStack {
            Circle().stroke(Color("cardBg"), lineWidth: 5)
            Circle().trim(from: 0, to: ratio)
                .stroke(Color("iceTeal"), style: StrokeStyle(lineWidth: 5, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text("\(Int(ratio * 100))%")
                .font(.customFont(.customBlack, size: 12))
                .foregroundColor(Color("frostWhite"))
        }
        .frame(width: 50, height: 50)
    }
    
    private func categoryColor(_ cat: ChecklistCategory) -> Color {
        switch cat {
        case .essential: return Color("goldenAmber")
        case .safety: return Color("coralRed")
        case .bait: return Color("warmOrange")
        case .tools: return Color("steelBlue")
        case .comfort: return Color("iceTeal")
        case .food: return Color("softLavender")
        }
    }
    
    private func completeChecklist() {
        guard var cl = activeChecklist else { return }
        cl.isCompleted = true
        data.updateChecklist(cl)
        withAnimation { activeChecklist = nil }
    }
    
    @ViewBuilder
    private var forgottenSheet: some View {
        ZStack {
            Color("deepNavy").ignoresSafeArea()
            VStack(spacing: 16) {
                Text("What Did You Forget?")
                    .font(.customFont(.customBold, size: 20))
                    .foregroundColor(Color("frostWhite"))
                    .padding(.top, 24)
                
                if let cl = activeChecklist {
                    let unchecked = cl.items.filter { !$0.isChecked }
                    ForEach(unchecked) { item in
                        Button {
                            if forgottenItems.contains(item.name) {
                                forgottenItems.removeAll { $0 == item.name }
                            } else {
                                forgottenItems.append(item.name)
                            }
                        } label: {
                            HStack {
                                Image(systemName: forgottenItems.contains(item.name) ? "checkmark.circle.fill" : "circle")
                                    .foregroundColor(forgottenItems.contains(item.name) ? Color("warmOrange") : Color("steelBlue"))
                                Text(item.name)
                                    .font(.customFont(.customMedium, size: 14))
                                    .foregroundColor(Color("frostWhite"))
                                Spacer()
                            }
                            .padding(.horizontal, 20)
                        }
                    }
                }
                
                TexturedButton("Save", icon: "checkmark", accent: Color("warmOrange")) {
                    if let clId = activeChecklist?.id, !forgottenItems.isEmpty {
                        data.markForgottenItems(clId, items: forgottenItems)
                    }
                    forgottenItems = []
                    showForgottenLog = false
                }
                
                Spacer()
            }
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
            
            ForEach(data.checklists.sorted(by: { $0.date > $1.date })) { cl in
                TexturedCard(accent: cl.isCompleted ? Color("iceTeal") : Color("steelBlue")) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(cl.tripType.title)
                                .font(.customFont(.customBold, size: 14))
                                .foregroundColor(Color("frostWhite"))
                            Text("\(cl.items.count) items")
                                .font(.customFont(.customRegular, size: 12))
                                .foregroundColor(Color("steelBlue"))
                            if !cl.forgottenItems.isEmpty {
                                Text("Forgot: \(cl.forgottenItems.joined(separator: ", "))")
                                    .font(.customFont(.customRegular, size: 11))
                                    .foregroundColor(Color("warmOrange"))
                                    .lineLimit(2)
                            }
                            Text(cl.date, style: .date)
                                .font(.customFont(.customRegular, size: 11))
                                .foregroundColor(Color("steelBlue").opacity(0.5))
                        }
                        Spacer()
                        if cl.isCompleted {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(Color("iceTeal"))
                                .font(.system(size: 20))
                        }
                    }
                }
                .padding(.horizontal, AppDimensions.screenPadding)
            }
        }
    }
}
