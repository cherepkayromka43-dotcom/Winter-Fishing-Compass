import Foundation
import SwiftUI
internal import Combine

final class DataManager: ObservableObject {
    static let shared = DataManager()
    
    @Published var catches: [CatchRecord] = []
    @Published var spots: [FishingSpot] = []
    @Published var biteSessions: [BiteSession] = []
    @Published var iceAssessments: [IceAssessment] = []
    @Published var drillSessions: [DrillSession] = []
    @Published var lureSessions: [LureSession] = []
    @Published var tacticEntries: [TacticEntry] = []
    @Published var checklists: [TripChecklist] = []
    @Published var debriefs: [SessionDebrief] = []
    @Published var profile: UserProfile = .default
    
    private let defaults = UserDefaults.standard
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    
    private init() {
        loadAll()
    }
    
    // MARK: - Persistence
    
    func save<T: Encodable>(_ value: T, forKey key: String) {
        if let data = try? encoder.encode(value) {
            defaults.set(data, forKey: key)
        }
    }
    
    func load<T: Decodable>(_ type: T.Type, forKey key: String) -> T? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? decoder.decode(type, from: data)
    }
    
    func loadAll() {
        catches = load([CatchRecord].self, forKey: "catches") ?? []
        spots = load([FishingSpot].self, forKey: "spots") ?? []
        biteSessions = load([BiteSession].self, forKey: "biteSessions") ?? []
        iceAssessments = load([IceAssessment].self, forKey: "iceAssessments") ?? []
        drillSessions = load([DrillSession].self, forKey: "drillSessions") ?? []
        lureSessions = load([LureSession].self, forKey: "lureSessions") ?? []
        tacticEntries = load([TacticEntry].self, forKey: "tacticEntries") ?? []
        checklists = load([TripChecklist].self, forKey: "checklists") ?? []
        debriefs = load([SessionDebrief].self, forKey: "debriefs") ?? []
        profile = load(UserProfile.self, forKey: "profile") ?? .default
    }
    
    func saveAll() {
        save(catches, forKey: "catches")
        save(spots, forKey: "spots")
        save(biteSessions, forKey: "biteSessions")
        save(iceAssessments, forKey: "iceAssessments")
        save(drillSessions, forKey: "drillSessions")
        save(lureSessions, forKey: "lureSessions")
        save(tacticEntries, forKey: "tacticEntries")
        save(checklists, forKey: "checklists")
        save(debriefs, forKey: "debriefs")
        save(profile, forKey: "profile")
    }
    
    func resetAll() {
        catches = []; spots = []; biteSessions = []; iceAssessments = []
        drillSessions = []; lureSessions = []; tacticEntries = []
        checklists = []; debriefs = []
        profile = .default
        let keys = ["catches","spots","biteSessions","iceAssessments","drillSessions","lureSessions","tacticEntries","checklists","debriefs","profile"]
        keys.forEach { defaults.removeObject(forKey: $0) }
    }
    
    // MARK: - Catches
    
    func addCatch(_ record: CatchRecord) {
        catches.append(record)
        profile.totalCatches += 1
        if let w = record.weight { profile.totalWeight += w; if w > profile.bestCatchWeight { profile.bestCatchWeight = w } }
        save(catches, forKey: "catches"); save(profile, forKey: "profile")
    }
    
    func deleteCatch(_ id: UUID) {
        if let idx = catches.firstIndex(where: { $0.id == id }) {
            let c = catches[idx]
            profile.totalCatches = max(0, profile.totalCatches - 1)
            if let w = c.weight { profile.totalWeight = max(0, profile.totalWeight - w) }
            catches.remove(at: idx)
            save(catches, forKey: "catches"); save(profile, forKey: "profile")
        }
    }
    
    // MARK: - Spots
    
    func addSpot(_ spot: FishingSpot) {
        spots.append(spot); save(spots, forKey: "spots")
    }
    
    func updateSpot(_ spot: FishingSpot) {
        if let i = spots.firstIndex(where: { $0.id == spot.id }) {
            spots[i] = spot; save(spots, forKey: "spots")
        }
    }
    
    func deleteSpot(_ id: UUID) {
        spots.removeAll { $0.id == id }; save(spots, forKey: "spots")
    }
    
    func recordSpotVisit(_ spotId: UUID, catches: Int) {
        if let i = spots.firstIndex(where: { $0.id == spotId }) {
            spots[i].visits += 1
            spots[i].lastVisit = Date()
            let oldR = spots[i].rating
            let catchBonus = min(Double(catches) * 8, 30)
            spots[i].rating = min(100, max(0, oldR * 0.8 + catchBonus + 10))
            save(self.spots, forKey: "spots")
        }
    }
    
    // MARK: - Bite Sessions
    
    func addBiteSession(_ session: BiteSession) {
        biteSessions.append(session)
        profile.totalSessions += 1
        save(biteSessions, forKey: "biteSessions"); save(profile, forKey: "profile")
    }
    
    func completeBiteSession(_ id: UUID, catches: Int, notes: String) {
        if let i = biteSessions.firstIndex(where: { $0.id == id }) {
            biteSessions[i].isComplete = true
            biteSessions[i].catches = catches
            biteSessions[i].notes = notes
            save(biteSessions, forKey: "biteSessions")
        }
    }
    
    // MARK: - Ice Assessments
    
    func addIceAssessment(_ assessment: IceAssessment) {
        iceAssessments.append(assessment); save(iceAssessments, forKey: "iceAssessments")
    }
    
    // MARK: - Drill Sessions
    
    func addDrillSession(_ session: DrillSession) {
        drillSessions.append(session); save(drillSessions, forKey: "drillSessions")
    }
    
    func completeDrill(_ id: UUID, catches: Int, effective: Bool) {
        if let i = drillSessions.firstIndex(where: { $0.id == id }) {
            drillSessions[i].catches = catches
            drillSessions[i].wasEffective = effective
            save(drillSessions, forKey: "drillSessions")
        }
    }
    
    // MARK: - Lure Sessions
    
    func addLureSession(_ session: LureSession) {
        lureSessions.append(session); save(lureSessions, forKey: "lureSessions")
    }
    
    func updateLureSession(_ session: LureSession) {
        if let i = lureSessions.firstIndex(where: { $0.id == session.id }) {
            lureSessions[i] = session; save(lureSessions, forKey: "lureSessions")
        }
    }
    
    // MARK: - Tactic Entries
    
    func addTacticEntry(_ entry: TacticEntry) {
        tacticEntries.append(entry); save(tacticEntries, forKey: "tacticEntries")
    }
    
    func updateTacticResult(_ id: UUID, success: Bool) {
        if let i = tacticEntries.firstIndex(where: { $0.id == id }) {
            tacticEntries[i].wasSuccessful = success
            save(tacticEntries, forKey: "tacticEntries")
        }
    }
    
    // MARK: - Trip Checklists
    
    func addChecklist(_ checklist: TripChecklist) {
        checklists.append(checklist); save(checklists, forKey: "checklists")
    }
    
    func updateChecklist(_ checklist: TripChecklist) {
        if let i = checklists.firstIndex(where: { $0.id == checklist.id }) {
            checklists[i] = checklist; save(checklists, forKey: "checklists")
        }
    }
    
    func markForgottenItems(_ checklistId: UUID, items: [String]) {
        if let i = checklists.firstIndex(where: { $0.id == checklistId }) {
            checklists[i].forgottenItems.append(contentsOf: items)
            for itemName in items {
                if let j = checklists[i].items.firstIndex(where: { $0.name == itemName }) {
                    checklists[i].items[j].timesForgotten += 1
                }
            }
            save(checklists, forKey: "checklists")
        }
    }
    
    // MARK: - Debriefs
    
    func addDebrief(_ debrief: SessionDebrief) {
        debriefs.append(debrief); save(debriefs, forKey: "debriefs")
    }
    
    // MARK: - Profile
    
    func updateProfile(_ p: UserProfile) {
        profile = p; save(profile, forKey: "profile")
    }
    
    // MARK: - Scoring: Bite Compass
    
    func calculateBiteScore(fish: FishSpecies, depth: Double, bait: BaitType, weather: WeatherCondition, pressure: PressureLevel, waterType: WaterBodyType) -> (score: Int, recommendation: String) {
        var score: Double = 50
        
        let relevantSessions = biteSessions.filter { $0.targetFish == fish && $0.isComplete }
        if !relevantSessions.isEmpty {
            let avgCatches = Double(relevantSessions.map(\.catches).reduce(0, +)) / Double(relevantSessions.count)
            score += min(avgCatches * 5, 20)
        }
        
        let depthRange = fish.preferredDepth
        if depthRange.contains(depth) {
            score += 15
        } else {
            let dist = min(abs(depth - depthRange.lowerBound), abs(depth - depthRange.upperBound))
            score -= min(dist * 5, 15)
        }
        
        let baitHits = catches.filter { $0.fish == fish && $0.bait == bait }
        if baitHits.count > 2 { score += 12 }
        else if baitHits.count > 0 { score += 6 }
        
        switch pressure {
        case .falling: score += 10
        case .low: score += 5
        case .normal: score += 3
        case .rising: score -= 5
        case .high: score -= 8
        }
        
        switch weather {
        case .cloudy, .overcast: score += 8
        case .snowing: score += 3
        case .sunny: score -= 3
        case .windy: score -= 5
        default: break
        }
        
        score = max(5, min(98, score))
        
        var rec = ""
        if score > 70 {
            rec = "Excellent conditions for \(fish.title)! Start at \(String(format: "%.1f", depth))m with \(bait.title)."
        } else if score > 45 {
            let bestBait = findBestBait(for: fish) ?? bait
            rec = "Decent chance. Try \(bestBait.title) at \(String(format: "%.1f", depthRange.lowerBound))–\(String(format: "%.1f", depthRange.upperBound))m."
        } else {
            rec = "Tough conditions. Consider switching to \(suggestAlternativeFish(current: fish).title) or wait for pressure change."
        }
        return (Int(score), rec)
    }
    
    func findBestBait(for fish: FishSpecies) -> BaitType? {
        let fishCatches = catches.filter { $0.fish == fish }
        guard !fishCatches.isEmpty else { return nil }
        let grouped = Dictionary(grouping: fishCatches, by: \.bait)
        return grouped.max(by: { $0.value.count < $1.value.count })?.key
    }
    
    func suggestAlternativeFish(current: FishSpecies) -> FishSpecies {
        let alternatives: [FishSpecies: [FishSpecies]] = [
            .perch: [.roach, .rudd], .pike: [.walleye, .burbot], .walleye: [.pike, .burbot],
            .roach: [.perch, .bream], .bream: [.roach, .crucianCarp], .crucianCarp: [.roach, .bream],
            .whitefish: [.trout, .perch], .trout: [.whitefish, .perch], .burbot: [.walleye, .pike],
            .ide: [.roach, .perch], .rudd: [.roach, .perch]
        ]
        let opts = alternatives[current] ?? [.perch, .roach]
        let bestOption = opts.max { a, b in catches.filter { $0.fish == a }.count < catches.filter { $0.fish == b }.count }
        return bestOption ?? opts[0]
    }
    
    // MARK: - Scoring: Spot Ranker
    
    func rankedSpots() -> [FishingSpot] {
        spots.sorted { a, b in
            let aScore = spotScore(a)
            let bScore = spotScore(b)
            return aScore > bScore
        }
    }
    
    func spotScore(_ spot: FishingSpot) -> Double {
        var score = spot.rating
        let spotCatches = catches.filter { $0.spotId == spot.id }
        let recentCatches = spotCatches.filter { $0.date > Date().addingTimeInterval(-7 * 86400) }
        score += Double(recentCatches.count) * 5
        if spot.visits > 0 {
            let catchRate = Double(spotCatches.count) / Double(spot.visits)
            score += catchRate * 10
        }
        if let last = spot.lastVisit {
            let daysSince = Date().timeIntervalSince(last) / 86400
            if daysSince < 3 { score += 10 }
            else if daysSince > 14 { score -= 5 }
        }
        return max(0, min(100, score))
    }
    
    // MARK: - Scoring: Ice Risk
    
    func calculateIceRisk(thickness: Double, color: IceColor, hasSnow: Bool, hasCurrent: Bool, hasCracks: Bool, isThawing: Bool, waterType: WaterBodyType) -> (risk: RiskLevel, recommendations: [String]) {
        var riskScore: Double = 0
        var recs: [String] = []
        
        if thickness < 7 { riskScore += 60; recs.append("Ice under 7cm — DO NOT go on ice") }
        else if thickness < 10 { riskScore += 40; recs.append("Thin ice (7-10cm) — single person only, stay near shore") }
        else if thickness < 15 { riskScore += 20; recs.append("Moderate ice (10-15cm) — proceed with caution") }
        else { riskScore += 5; recs.append("Good ice thickness (>15cm)") }
        
        riskScore *= color.riskMultiplier
        
        if hasSnow { riskScore += 10; recs.append("Snow cover hides cracks — probe ahead with ice pick") }
        if hasCurrent { riskScore += 20; recs.append("Current detected — ice thickness varies, check every 5m") }
        if hasCracks { riskScore += 25; recs.append("Cracks present — avoid area, find solid ice") }
        if isThawing { riskScore += 20; recs.append("Thawing conditions — ice structure compromised, stay close to shore") }
        
        if waterType == .river { riskScore += 15; recs.append("River ice is uneven — double-check at bends and narrows") }
        
        let prevAssessments = iceAssessments.suffix(5)
        if prevAssessments.count > 2 {
            let avgThickness = prevAssessments.map(\.thickness).reduce(0, +) / Double(prevAssessments.count)
            if thickness < avgThickness - 2 {
                riskScore += 10
                recs.append("Ice thinner than your recent average — conditions deteriorating")
            }
        }
        
        recs.append("Always carry ice picks and rope")
        recs.append("Measure thickness every 50m in new areas")
        
        let risk: RiskLevel
        if riskScore >= 70 { risk = .extreme }
        else if riskScore >= 45 { risk = .high }
        else if riskScore >= 25 { risk = .moderate }
        else { risk = .low }
        
        return (risk, recs)
    }
    
    // MARK: - Drill Pattern Generator
    
    func generateDrillPlan(scenario: DrillScenario, depth: Double) -> (pattern: PatternType, holes: Int, spacing: Double, order: String) {
        let bestPattern: PatternType
        var holes: Int
        var spacing: Double
        var order: String
        
        let pastEffective = drillSessions.filter { $0.scenario == scenario && $0.wasEffective }
        if let best = pastEffective.max(by: { $0.catches < $1.catches }) {
            bestPattern = best.pattern; holes = best.holeCount; spacing = best.spacing
            order = "Based on your best session: start from center, work outward"
        } else {
            switch scenario {
            case .activePerch:
                bestPattern = .zigzag; holes = 10; spacing = 5
                order = "Quick check: 3 min per hole, start upwind, zigzag toward depth break"
            case .staticWalleye:
                bestPattern = .line; holes = 6; spacing = 8
                order = "Set along depth contour, check deepest first, 15 min per hole"
            case .pikeSearch:
                bestPattern = .fan; holes = 8; spacing = 10
                order = "Fan from shore, cover weed edges, 5 min per hole with tip-ups"
            case .breamDeep:
                bestPattern = .grid; holes = 9; spacing = 4
                order = "Tight grid over deep spot, start center, feed all holes"
            case .mixedSearch:
                bestPattern = .arc; holes = 8; spacing = 6
                order = "Arc along structure, alternate shallow and deep, 5 min each"
            }
        }
        
        return (bestPattern, holes, spacing, order)
    }
    
    // MARK: - Tactic Suggestions
    
    func suggestTactics(for situation: TacticSituation) -> [TacticAction] {
        let successful = tacticEntries.filter { $0.situation == situation && $0.wasSuccessful == true }
        if successful.count >= 3 {
            let grouped = Dictionary(grouping: successful) { $0.chosenAction ?? .changeBait }
            let sorted = grouped.sorted { $0.value.count > $1.value.count }
            return Array(sorted.prefix(3).map(\.key))
        }
        
        switch situation {
        case .noBite: return [.moveSpot, .changeBait, .changeDepth]
        case .smallFish: return [.changeDepth, .changeBait, .drillNewHoles]
        case .singleHit: return [.increasePause, .changeColor, .changeTechnique]
        case .weakBite: return [.decreaseLure, .increasePause, .tryLiveBait]
        case .activeBite: return [.decreaseLure, .changeTechnique, .increasePause]
        case .lostFish: return [.changeTechnique, .decreaseLure, .changeDepth]
        }
    }
    
    // MARK: - Lure Rotation Suggestions
    
    func suggestRotation(currentBait: BaitType, minutesWithout: Int) -> String {
        let pastSuccess = lureSessions.flatMap(\.rotations).filter { $0.catches > 0 }
        
        if minutesWithout < 10 {
            return "Keep going — still early. Focus on technique variation."
        } else if minutesWithout < 20 {
            if let bestColor = pastSuccess.max(by: { $0.catches < $1.catches }) {
                return "Try switching color to \(bestColor.color.title). Change retrieve to \(bestColor.style.title)."
            }
            return "10+ min without contact — change lure color and retrieve speed."
        } else {
            let otherBaits = BaitType.allCases.filter { $0 != currentBait }
            let bestAlt = otherBaits.first { bait in pastSuccess.contains { $0.bait == bait } } ?? otherBaits.randomElement() ?? .balancer
            return "20+ min — switch to \(bestAlt.title). Try a completely different approach."
        }
    }
    
    // MARK: - Trip Checklist Generator
    
    func generateChecklist(for tripType: TripType) -> [ChecklistItem] {
        var items: [ChecklistItem] = [
            ChecklistItem(name: "Ice drill/auger", category: .essential),
            ChecklistItem(name: "Rod & reel", category: .essential),
            ChecklistItem(name: "Tackle box", category: .essential),
            ChecklistItem(name: "Ice picks (neck)", category: .safety),
            ChecklistItem(name: "Rope (15m)", category: .safety),
            ChecklistItem(name: "Ice scoop", category: .tools),
        ]
        
        switch tripType {
        case .short:
            items.append(contentsOf: [
                ChecklistItem(name: "Thermos with hot drink", category: .food),
                ChecklistItem(name: "Bait container", category: .bait),
                ChecklistItem(name: "Spare gloves", category: .comfort),
            ])
        case .fullDay:
            items.append(contentsOf: [
                ChecklistItem(name: "Thermos with hot drink", category: .food),
                ChecklistItem(name: "Lunch/snacks", category: .food),
                ChecklistItem(name: "Bait container", category: .bait),
                ChecklistItem(name: "Spare bait", category: .bait),
                ChecklistItem(name: "Fishing chair/box", category: .comfort),
                ChecklistItem(name: "Spare gloves", category: .comfort),
                ChecklistItem(name: "Hand warmers", category: .comfort),
                ChecklistItem(name: "Headlamp", category: .tools),
                ChecklistItem(name: "Spare batteries", category: .tools),
            ])
        case .overnight:
            items.append(contentsOf: [
                ChecklistItem(name: "Tent/shelter", category: .essential),
                ChecklistItem(name: "Sleeping bag", category: .comfort),
                ChecklistItem(name: "Stove/heater", category: .comfort),
                ChecklistItem(name: "Food for 2 days", category: .food),
                ChecklistItem(name: "Hot drinks supply", category: .food),
                ChecklistItem(name: "Bait (large supply)", category: .bait),
                ChecklistItem(name: "Spare bait", category: .bait),
                ChecklistItem(name: "Headlamp + spare", category: .tools),
                ChecklistItem(name: "Power bank", category: .tools),
                ChecklistItem(name: "First aid kit", category: .safety),
                ChecklistItem(name: "Phone charger", category: .tools),
                ChecklistItem(name: "Extra warm layers", category: .comfort),
            ])
        case .activeSearch:
            items.append(contentsOf: [
                ChecklistItem(name: "Multiple rod setups", category: .essential),
                ChecklistItem(name: "Variety of lures", category: .bait),
                ChecklistItem(name: "Balancers (3+ sizes)", category: .bait),
                ChecklistItem(name: "Mormyshkas (variety)", category: .bait),
                ChecklistItem(name: "Live bait backup", category: .bait),
                ChecklistItem(name: "Light fishing box", category: .comfort),
                ChecklistItem(name: "Energy bars", category: .food),
                ChecklistItem(name: "Thermos", category: .food),
            ])
        case .family:
            items.append(contentsOf: [
                ChecklistItem(name: "Extra rods for kids", category: .essential),
                ChecklistItem(name: "Simple bait (maggot)", category: .bait),
                ChecklistItem(name: "Warm shelter/tent", category: .comfort),
                ChecklistItem(name: "Hot chocolate", category: .food),
                ChecklistItem(name: "Snacks & sandwiches", category: .food),
                ChecklistItem(name: "Chair for everyone", category: .comfort),
                ChecklistItem(name: "Games/entertainment", category: .comfort),
                ChecklistItem(name: "Extra warm clothes", category: .comfort),
                ChecklistItem(name: "First aid kit", category: .safety),
            ])
        case .tournament:
            items.append(contentsOf: [
                ChecklistItem(name: "Competition rods (3+)", category: .essential),
                ChecklistItem(name: "Full lure arsenal", category: .bait),
                ChecklistItem(name: "Bloodworm (large)", category: .bait),
                ChecklistItem(name: "Maggot", category: .bait),
                ChecklistItem(name: "Scale/measuring tape", category: .tools),
                ChecklistItem(name: "Livewell/container", category: .tools),
                ChecklistItem(name: "Sharp auger blades", category: .tools),
                ChecklistItem(name: "Registration docs", category: .essential),
                ChecklistItem(name: "Energy food", category: .food),
            ])
        }
        
        let allForgotten = checklists.flatMap(\.forgottenItems)
        let forgottenCounts = Dictionary(allForgotten.map { ($0, 1) }, uniquingKeysWith: +)
        for (itemName, count) in forgottenCounts where count >= 2 {
            if !items.contains(where: { $0.name == itemName }) {
                items.append(ChecklistItem(name: itemName, category: .essential, timesForgotten: count))
            }
        }
        for i in items.indices {
            let fc = forgottenCounts[items[i].name] ?? 0
            items[i].timesForgotten = fc
        }
        
        return items
    }
    
    // MARK: - Debrief Generator
    
    func generateDebrief(sessionCatches: [CatchRecord], spots: [FishingSpot], duration: TimeInterval, sessionId: UUID?) -> SessionDebrief {
        let totalCatches = sessionCatches.count
        let totalWeight = sessionCatches.compactMap(\.weight).reduce(0, +)
        
        var bestSpot: String? = nil
        if !sessionCatches.isEmpty {
            let bySpot = Dictionary(grouping: sessionCatches) { $0.spotId }
            if let topSpotId = bySpot.max(by: { $0.value.count < $1.value.count })?.key,
               let spot = self.spots.first(where: { $0.id == topSpotId }) {
                bestSpot = spot.name
            }
        }
        
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        var bestTime: String? = nil
        if sessionCatches.count >= 2 {
            let sorted = sessionCatches.sorted { $0.time < $1.time }
            var maxWindow = 0
            var windowStart = sorted[0].time
            var windowEnd = sorted[0].time
            for i in 0..<sorted.count-1 {
                let gap = sorted[i+1].time.timeIntervalSince(sorted[i].time)
                if gap < 1800 {
                    let count = sorted.filter { $0.time >= sorted[i].time && $0.time <= sorted[i+1].time }.count
                    if count > maxWindow {
                        maxWindow = count
                        windowStart = sorted[i].time
                        windowEnd = sorted[i+1].time
                    }
                }
            }
            if maxWindow > 0 {
                bestTime = "\(formatter.string(from: windowStart))–\(formatter.string(from: windowEnd))"
            }
        }
        
        var bestBait: String? = nil
        let baitGroups = Dictionary(grouping: sessionCatches, by: \.bait)
        if let top = baitGroups.max(by: { $0.value.count < $1.value.count }) {
            bestBait = "\(top.key.title) (\(top.value.count) catches)"
        }
        
        var summary = "Session: \(totalCatches) fish"
        if totalWeight > 0 { summary += ", \(String(format: "%.0f", totalWeight))g total" }
        let hours = Int(duration) / 3600
        let mins = (Int(duration) % 3600) / 60
        if hours > 0 { summary += " in \(hours)h \(mins)m" }
        if let bs = bestSpot { summary += ". Best spot: \(bs)" }
        if let bt = bestTime { summary += ". Hot window: \(bt)" }
        
        var recs: [String] = []
        if totalCatches == 0 {
            recs.append("Try different water body or target species next time")
            recs.append("Experiment with live bait if using artificials")
            recs.append("Check weather and pressure patterns before next trip")
        } else {
            if let bb = baitGroups.max(by: { $0.value.count < $1.value.count })?.key {
                recs.append("Lead with \(bb.title) next time — it was your best performer")
            }
            if let bt = bestTime {
                recs.append("Plan to be on the ice by \(bt.prefix(5)) for peak activity")
            }
            let fishTypes = Set(sessionCatches.map(\.fish))
            if fishTypes.count == 1, let only = fishTypes.first {
                recs.append("Expand target — only caught \(only.title). Try adjacent species next time")
            }
        }
        if recs.isEmpty { recs.append("Keep tracking sessions to build better patterns") }
        
        return SessionDebrief(
            sessionDate: Date(), summary: summary, bestSpot: bestSpot,
            bestTimeWindow: bestTime, bestBait: bestBait, totalCatches: totalCatches,
            totalWeight: totalWeight > 0 ? totalWeight : nil, duration: duration,
            recommendations: recs, sessionId: sessionId
        )
    }
    
    // MARK: - Mock Data
    
    func fillMockData() {
        let cal = Calendar.current
        func daysAgo(_ d: Int) -> Date { cal.date(byAdding: .day, value: -d, to: Date()) ?? Date() }
        func timeAt(_ h: Int, _ m: Int, on date: Date) -> Date {
            var c = cal.dateComponents([.year,.month,.day], from: date)
            c.hour = h; c.minute = m; return cal.date(from: c) ?? date
        }
        
        let spotIds = (0..<6).map { _ in UUID() }
        spots = [
            FishingSpot(id: spotIds[0], name: "Left Bank Drop-off", depth: 4.5, bottomType: .gravel, targetFish: [.perch, .walleye], rating: 78, visits: 12, lastVisit: daysAgo(2)),
            FishingSpot(id: spotIds[1], name: "Reed Edge", depth: 2.0, bottomType: .vegetation, targetFish: [.perch, .roach, .pike], rating: 65, visits: 8, lastVisit: daysAgo(5)),
            FishingSpot(id: spotIds[2], name: "Deep Channel", depth: 8.0, bottomType: .mud, targetFish: [.walleye, .burbot], rating: 82, visits: 6, lastVisit: daysAgo(1)),
            FishingSpot(id: spotIds[3], name: "Old Bridge Pillar", depth: 3.5, bottomType: .rocks, targetFish: [.perch, .ide], rating: 71, visits: 10, lastVisit: daysAgo(7)),
            FishingSpot(id: spotIds[4], name: "Sandy Shelf", depth: 1.5, bottomType: .sand, targetFish: [.roach, .rudd], rating: 55, visits: 4, lastVisit: daysAgo(14)),
            FishingSpot(id: spotIds[5], name: "Flooded Forest", depth: 5.0, bottomType: .vegetation, targetFish: [.pike, .perch], rating: 88, visits: 15, lastVisit: daysAgo(3)),
        ]
        
        let sessionIds = (0..<5).map { _ in UUID() }
        biteSessions = [
            BiteSession(id: sessionIds[0], date: daysAgo(1), waterBody: "Lake Mirror", waterType: .lake, targetFish: .perch, depth: 3.5, bait: .mormyshka, weather: .cloudy, temperature: -8, wind: .light, pressure: .falling, score: 76, catches: 8, isComplete: true),
            BiteSession(id: sessionIds[1], date: daysAgo(3), waterBody: "Lake Mirror", waterType: .lake, targetFish: .walleye, depth: 6.0, bait: .balancer, weather: .overcast, temperature: -12, wind: .calm, pressure: .low, score: 62, catches: 3, isComplete: true),
            BiteSession(id: sessionIds[2], date: daysAgo(5), waterBody: "River Frost", waterType: .river, targetFish: .perch, depth: 2.5, bait: .bloodworm, weather: .sunny, temperature: -5, wind: .moderate, pressure: .high, score: 45, catches: 2, isComplete: true),
            BiteSession(id: sessionIds[3], date: daysAgo(8), waterBody: "Lake Mirror", waterType: .lake, targetFish: .pike, depth: 4.0, bait: .liveBait, weather: .cloudy, temperature: -10, wind: .light, pressure: .normal, score: 58, catches: 1, isComplete: true),
            BiteSession(id: sessionIds[4], date: daysAgo(12), waterBody: "Reservoir North", waterType: .reservoir, targetFish: .bream, depth: 7.0, bait: .bloodworm, weather: .overcast, temperature: -15, wind: .calm, pressure: .falling, score: 70, catches: 6, isComplete: true),
        ]
        
        catches = [
            CatchRecord(date: daysAgo(1), fish: .perch, weight: 180, length: 22, depth: 3.5, bait: .mormyshka, time: timeAt(8, 15, on: daysAgo(1)), spotId: spotIds[0], sessionId: sessionIds[0]),
            CatchRecord(date: daysAgo(1), fish: .perch, weight: 250, length: 25, depth: 3.0, bait: .mormyshka, time: timeAt(8, 42, on: daysAgo(1)), spotId: spotIds[0], sessionId: sessionIds[0]),
            CatchRecord(date: daysAgo(1), fish: .perch, weight: 120, length: 18, depth: 4.0, bait: .balancer, time: timeAt(9, 10, on: daysAgo(1)), spotId: spotIds[3], sessionId: sessionIds[0]),
            CatchRecord(date: daysAgo(1), fish: .roach, weight: 90, length: 16, depth: 2.0, bait: .bloodworm, time: timeAt(10, 30, on: daysAgo(1)), spotId: spotIds[1], sessionId: sessionIds[0]),
            CatchRecord(date: daysAgo(1), fish: .perch, weight: 310, length: 28, depth: 3.5, bait: .mormyshka, time: timeAt(11, 0, on: daysAgo(1)), spotId: spotIds[0], sessionId: sessionIds[0]),
            CatchRecord(date: daysAgo(1), fish: .perch, weight: 200, length: 23, depth: 3.5, bait: .balancer, time: timeAt(11, 45, on: daysAgo(1)), spotId: spotIds[5], sessionId: sessionIds[0]),
            CatchRecord(date: daysAgo(1), fish: .perch, weight: 150, length: 20, depth: 4.5, bait: .mormyshka, time: timeAt(13, 20, on: daysAgo(1)), spotId: spotIds[0], sessionId: sessionIds[0]),
            CatchRecord(date: daysAgo(1), fish: .perch, weight: 170, length: 21, depth: 3.0, bait: .mormyshka, time: timeAt(14, 10, on: daysAgo(1)), spotId: spotIds[0], sessionId: sessionIds[0]),
            CatchRecord(date: daysAgo(3), fish: .walleye, weight: 820, length: 42, depth: 6.5, bait: .balancer, time: timeAt(7, 30, on: daysAgo(3)), spotId: spotIds[2], sessionId: sessionIds[1]),
            CatchRecord(date: daysAgo(3), fish: .walleye, weight: 650, length: 38, depth: 6.0, bait: .balancer, time: timeAt(8, 0, on: daysAgo(3)), spotId: spotIds[2], sessionId: sessionIds[1]),
            CatchRecord(date: daysAgo(3), fish: .walleye, weight: 480, length: 34, depth: 7.0, bait: .verticalSpoon, time: timeAt(9, 45, on: daysAgo(3)), spotId: spotIds[2], sessionId: sessionIds[1]),
            CatchRecord(date: daysAgo(5), fish: .perch, weight: 130, length: 19, depth: 2.5, bait: .bloodworm, time: timeAt(9, 0, on: daysAgo(5)), spotId: spotIds[4], sessionId: sessionIds[2]),
            CatchRecord(date: daysAgo(5), fish: .roach, weight: 80, length: 15, depth: 2.0, bait: .bloodworm, time: timeAt(10, 15, on: daysAgo(5)), spotId: spotIds[4], sessionId: sessionIds[2]),
            CatchRecord(date: daysAgo(8), fish: .pike, weight: 2100, length: 58, depth: 4.0, bait: .liveBait, time: timeAt(8, 30, on: daysAgo(8)), spotId: spotIds[5], sessionId: sessionIds[3]),
            CatchRecord(date: daysAgo(12), fish: .bream, weight: 450, length: 32, depth: 7.0, bait: .bloodworm, time: timeAt(7, 45, on: daysAgo(12)), spotId: spotIds[2], sessionId: sessionIds[4]),
            CatchRecord(date: daysAgo(12), fish: .bream, weight: 380, length: 30, depth: 7.0, bait: .bloodworm, time: timeAt(8, 20, on: daysAgo(12)), spotId: spotIds[2], sessionId: sessionIds[4]),
            CatchRecord(date: daysAgo(12), fish: .bream, weight: 520, length: 35, depth: 6.5, bait: .maggot, time: timeAt(9, 0, on: daysAgo(12)), spotId: spotIds[2], sessionId: sessionIds[4]),
            CatchRecord(date: daysAgo(12), fish: .bream, weight: 350, length: 29, depth: 7.0, bait: .bloodworm, time: timeAt(10, 0, on: daysAgo(12)), spotId: spotIds[2], sessionId: sessionIds[4]),
            CatchRecord(date: daysAgo(12), fish: .roach, weight: 110, length: 17, depth: 5.5, bait: .maggot, time: timeAt(11, 30, on: daysAgo(12)), spotId: spotIds[2], sessionId: sessionIds[4]),
            CatchRecord(date: daysAgo(12), fish: .bream, weight: 400, length: 31, depth: 7.0, bait: .bloodworm, time: timeAt(12, 15, on: daysAgo(12)), spotId: spotIds[2], sessionId: sessionIds[4]),
        ]
        
        iceAssessments = [
            IceAssessment(id: UUID(), date: daysAgo(1), thickness: 18, color: .white, hasSnow: true, hasCurrent: false, hasCracks: false, isThawing: false, waterType: .lake, riskLevel: .low, recommendations: ["Good ice", "Carry ice picks"]),
            IceAssessment(id: UUID(), date: daysAgo(5), thickness: 12, color: .clear, hasSnow: false, hasCurrent: false, hasCracks: false, isThawing: false, waterType: .lake, riskLevel: .low, recommendations: ["Solid clear ice"]),
            IceAssessment(id: UUID(), date: daysAgo(10), thickness: 15, color: .white, hasSnow: true, hasCurrent: true, hasCracks: false, isThawing: false, waterType: .river, riskLevel: .moderate, recommendations: ["Current area — check frequently"]),
        ]
        
        drillSessions = [
            DrillSession(date: daysAgo(1), scenario: .activePerch, pattern: .zigzag, holeCount: 10, spacing: 5, targetFish: .perch, depth: 3.5, catches: 6, wasEffective: true),
            DrillSession(date: daysAgo(3), scenario: .staticWalleye, pattern: .line, holeCount: 6, spacing: 8, targetFish: .walleye, depth: 6.5, catches: 3, wasEffective: true),
            DrillSession(date: daysAgo(8), scenario: .pikeSearch, pattern: .fan, holeCount: 8, spacing: 12, targetFish: .pike, depth: 4.0, catches: 1, wasEffective: false),
        ]
        
        lureSessions = [
            LureSession(date: daysAgo(1), rotations: [
                LureRotationEntry(bait: .mormyshka, color: .silver, style: .slow, startTime: timeAt(8, 0, on: daysAgo(1)), duration: 1800, contacts: 5, catches: 3),
                LureRotationEntry(bait: .mormyshka, color: .gold, style: .shake, startTime: timeAt(8, 30, on: daysAgo(1)), duration: 1200, contacts: 2, catches: 1),
                LureRotationEntry(bait: .balancer, color: .natural, style: .lift, startTime: timeAt(8, 50, on: daysAgo(1)), duration: 2400, contacts: 4, catches: 2),
            ], totalCatches: 6),
        ]
        
        tacticEntries = [
            TacticEntry(date: daysAgo(1), situation: .noBite, suggestedActions: [.moveSpot, .changeBait, .changeDepth], chosenAction: .moveSpot, wasSuccessful: true),
            TacticEntry(date: daysAgo(1), situation: .smallFish, suggestedActions: [.changeDepth, .changeBait, .drillNewHoles], chosenAction: .changeDepth, wasSuccessful: true),
            TacticEntry(date: daysAgo(3), situation: .singleHit, suggestedActions: [.increasePause, .changeColor, .changeTechnique], chosenAction: .increasePause, wasSuccessful: false),
            TacticEntry(date: daysAgo(5), situation: .noBite, suggestedActions: [.moveSpot, .changeBait, .changeDepth], chosenAction: .changeBait, wasSuccessful: true),
        ]
        
        checklists = [
            TripChecklist(tripType: .fullDay, items: generateChecklist(for: .fullDay).map { var i = $0; i.isChecked = true; return i }, date: daysAgo(1), isCompleted: true, forgottenItems: ["Spare batteries"]),
            TripChecklist(tripType: .activeSearch, items: generateChecklist(for: .activeSearch), date: daysAgo(5), isCompleted: true, forgottenItems: []),
        ]
        
        debriefs = [
            SessionDebrief(sessionDate: daysAgo(1), summary: "Great perch session: 8 fish, 1480g total in 6h. Best spot: Left Bank Drop-off. Hot window: 08:15–09:10. Mormyshka outperformed balancer.", bestSpot: "Left Bank Drop-off", bestTimeWindow: "08:15–09:10", bestBait: "Mormyshka (5 catches)", totalCatches: 8, totalWeight: 1480, duration: 21600, recommendations: ["Lead with mormyshka — silver color was key", "Arrive by 08:00 for peak bite window", "Try deeper (4-5m) after 11:00 when shallow bite fades"], sessionId: sessionIds[0]),
            SessionDebrief(sessionDate: daysAgo(3), summary: "Walleye session: 3 fish, 1950g in 4h. Best spot: Deep Channel. Hot window: 07:30–08:00. Balancer dominated.", bestSpot: "Deep Channel", bestTimeWindow: "07:30–08:00", bestBait: "Balancer (2 catches)", totalCatches: 3, totalWeight: 1950, duration: 14400, recommendations: ["Early morning is critical for walleye", "Deep channel is your best walleye spot", "Try vertical spoon as backup to balancer"], sessionId: sessionIds[1]),
        ]
        
        profile = UserProfile(name: "Ice Angler", experienceLevel: .intermediate, favoriteFish: .perch, joinDate: daysAgo(30), totalSessions: 5, totalCatches: 20, totalWeight: 7960, bestCatchWeight: 2100, favoriteSpot: "Left Bank Drop-off", onboardingCompleted: true)
        
        saveAll()
    }
}
