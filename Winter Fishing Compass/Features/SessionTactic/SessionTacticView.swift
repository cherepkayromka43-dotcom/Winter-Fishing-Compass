import SwiftUI

struct SessionTacticView: View {
    @EnvironmentObject var data: DataManager
    @State private var selectedSituation: TacticSituation? = nil
    @State private var suggestedActions: [TacticAction] = []
    @State private var chosenAction: TacticAction? = nil
    @State private var activeEntryId: UUID? = nil
    @State private var showHistory = false
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                if showHistory {
                    historyView
                } else if chosenAction != nil {
                    resultView
                } else if selectedSituation != nil {
                    suggestionsView
                } else {
                    situationSelector
                }
            }
            .padding(.bottom, 30)
        }
    }
    
    private var situationSelector: some View {
        VStack(spacing: 14) {
            if !data.tacticEntries.isEmpty {
                Button { withAnimation { showHistory = true } } label: {
                    HStack {
                        Image(systemName: "clock.fill").foregroundColor(Color("steelBlue"))
                        Text("History (\(data.tacticEntries.count))")
                            .font(.customFont(.customMedium, size: 13)).foregroundColor(Color("steelBlue"))
                        Spacer()
                        let wins = data.tacticEntries.filter { $0.wasSuccessful == true }.count
                        Text("\(wins) wins")
                            .font(.customFont(.customBold, size: 13)).foregroundColor(Color("goldenAmber"))
                        Image(systemName: "chevron.right").foregroundColor(Color("steelBlue").opacity(0.5)).font(.system(size: 12))
                    }.padding(12).frostGlass()
                }.padding(.horizontal, AppDimensions.screenPadding)
            }
            
            TexturedCard(accent: Color("softLavender")) {
                VStack(alignment: .leading, spacing: 10) {
                    SectionHeader("What's Happening?", icon: "questionmark.circle.fill")
                    Text("Tap your current situation:")
                        .font(.customFont(.customRegular, size: 13))
                        .foregroundColor(Color("paleIce"))
                }
            }
            .padding(.horizontal, AppDimensions.screenPadding)
            
            ForEach(TacticSituation.allCases) { situation in
                Button {
                    withAnimation(.spring()) {
                        selectedSituation = situation
                        suggestedActions = data.suggestTactics(for: situation)
                    }
                } label: {
                    situationButton(situation)
                }
                .padding(.horizontal, AppDimensions.screenPadding)
            }
        }
    }
    
    private func situationButton(_ situation: TacticSituation) -> some View {
        TexturedCard(accent: Color("softLavender")) {
            HStack(spacing: 14) {
                Text(situation.icon)
                    .font(.system(size: 28))
                VStack(alignment: .leading, spacing: 2) {
                    Text(situation.title)
                        .font(.customFont(.customBold, size: 15))
                        .foregroundColor(Color("frostWhite"))
                    let count = data.tacticEntries.filter { $0.situation == situation }.count
                    if count > 0 {
                        let wins = data.tacticEntries.filter { $0.situation == situation && $0.wasSuccessful == true }.count
                        Text("\(count) times • \(wins) wins")
                            .font(.customFont(.customRegular, size: 11))
                            .foregroundColor(Color("steelBlue"))
                    }
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundColor(Color("softLavender").opacity(0.5))
                    .font(.system(size: 14))
            }
        }
    }
    
    private var suggestionsView: some View {
        VStack(spacing: 14) {
            if let sit = selectedSituation {
                TexturedCard(accent: Color("warmOrange")) {
                    HStack {
                        Text(sit.icon).font(.system(size: 24))
                        Text(sit.title)
                            .font(.customFont(.customBold, size: 16))
                            .foregroundColor(Color("frostWhite"))
                        Spacer()
                        Button {
                            withAnimation { selectedSituation = nil; suggestedActions = [] }
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(Color("steelBlue"))
                        }
                    }
                }
                .padding(.horizontal, AppDimensions.screenPadding)
            }
            
            TexturedCard(accent: Color("softLavender")) {
                VStack(alignment: .leading, spacing: 6) {
                    SectionHeader("Try These", icon: "lightbulb.fill")
                    Text("Pick one action to try:")
                        .font(.customFont(.customRegular, size: 12))
                        .foregroundColor(Color("steelBlue"))
                }
            }
            .padding(.horizontal, AppDimensions.screenPadding)
            
            ForEach(suggestedActions) { action in
                Button {
                    chooseAction(action)
                } label: {
                    actionCard(action)
                }
                .padding(.horizontal, AppDimensions.screenPadding)
            }
            
            OutlineButton("Different Situation", icon: "arrow.counterclockwise", accent: Color("steelBlue")) {
                withAnimation { selectedSituation = nil; suggestedActions = [] }
            }
        }
    }
    
    private func actionCard(_ action: TacticAction) -> some View {
        let wins = data.tacticEntries.filter { $0.chosenAction == action && $0.wasSuccessful == true }.count
        let total = data.tacticEntries.filter { $0.chosenAction == action }.count
        let accent = Color("softLavender")
        
        return TexturedCard(accent: accent) {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(action.title)
                        .font(.customFont(.customBold, size: 15))
                        .foregroundColor(Color("frostWhite"))
                    Spacer()
                    if total > 0 {
                        Text("\(wins)/\(total)")
                            .font(.customFont(.customBlack, size: 14))
                            .foregroundColor(Color("goldenAmber"))
                    }
                }
                Text(action.description)
                    .font(.customFont(.customRegular, size: 12))
                    .foregroundColor(Color("paleIce"))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
    
    private var resultView: some View {
        VStack(spacing: 16) {
            if let action = chosenAction {
                ZStack {
                    Circle().fill(Color("softLavender").opacity(0.15)).frame(width: 80, height: 80)
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 40))
                        .foregroundColor(Color("softLavender"))
                }
                .padding(.top, 10)
                
                Text("Action: \(action.title)")
                    .font(.customFont(.customBold, size: 18))
                    .foregroundColor(Color("frostWhite"))
                
                Text(action.description)
                    .font(.customFont(.customRegular, size: 14))
                    .foregroundColor(Color("paleIce"))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 30)
            }
            
            TexturedCard(accent: Color("goldenAmber")) {
                VStack(spacing: 12) {
                    Text("Did it work?")
                        .font(.customFont(.customBold, size: 16))
                        .foregroundColor(Color("frostWhite"))
                    HStack(spacing: 16) {
                        TexturedButton("Yes!", icon: "hand.thumbsup.fill", accent: Color("iceTeal")) {
                            reportResult(true)
                        }
                        TexturedButton("No", icon: "hand.thumbsdown.fill", accent: Color("coralRed")) {
                            reportResult(false)
                        }
                    }
                }
            }
            .padding(.horizontal, AppDimensions.screenPadding)
            
            OutlineButton("Try Something Else", icon: "arrow.counterclockwise", accent: Color("steelBlue")) {
                withAnimation { chosenAction = nil }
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
            
            let grouped = Dictionary(grouping: data.tacticEntries, by: \.situation)
            ForEach(TacticSituation.allCases) { sit in
                if let entries = grouped[sit], !entries.isEmpty {
                    TexturedCard(accent: Color("softLavender")) {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(sit.icon)
                                Text(sit.title)
                                    .font(.customFont(.customBold, size: 14))
                                    .foregroundColor(Color("frostWhite"))
                                Spacer()
                                let wins = entries.filter { $0.wasSuccessful == true }.count
                                Text("\(wins)/\(entries.count)")
                                    .font(.customFont(.customBlack, size: 14))
                                    .foregroundColor(Color("goldenAmber"))
                            }
                            ForEach(entries) { entry in
                                if let action = entry.chosenAction {
                                    HStack {
                                        Text(action.title)
                                            .font(.customFont(.customRegular, size: 12))
                                            .foregroundColor(Color("paleIce"))
                                        Spacer()
                                        if let success = entry.wasSuccessful {
                                            Image(systemName: success ? "checkmark.circle.fill" : "xmark.circle.fill")
                                                .foregroundColor(success ? Color("iceTeal") : Color("coralRed"))
                                                .font(.system(size: 14))
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, AppDimensions.screenPadding)
                }
            }
        }
    }
    
    private func chooseAction(_ action: TacticAction) {
        guard let sit = selectedSituation else { return }
        let entry = TacticEntry(situation: sit, suggestedActions: suggestedActions, chosenAction: action)
        data.addTacticEntry(entry)
        activeEntryId = entry.id
        withAnimation { chosenAction = action }
    }
    
    private func reportResult(_ success: Bool) {
        if let eid = activeEntryId {
            data.updateTacticResult(eid, success: success)
        }
        withAnimation {
            chosenAction = nil; selectedSituation = nil; suggestedActions = []
            activeEntryId = nil
        }
    }
}
