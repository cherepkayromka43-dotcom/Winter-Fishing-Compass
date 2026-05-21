import Foundation

enum FishSpecies: String, Codable, CaseIterable, Identifiable {
    case perch, pike, walleye, roach, bream, crucianCarp, whitefish, trout, burbot, ide, rudd
    var id: String { rawValue }
    var title: String {
        switch self {
        case .perch: return "Perch"
        case .pike: return "Pike"
        case .walleye: return "Walleye"
        case .roach: return "Roach"
        case .bream: return "Bream"
        case .crucianCarp: return "Crucian Carp"
        case .whitefish: return "Whitefish"
        case .trout: return "Trout"
        case .burbot: return "Burbot"
        case .ide: return "Ide"
        case .rudd: return "Rudd"
        }
    }
    var icon: String {
        switch self {
        case .perch: return "🐟"
        case .pike: return "🐊"
        case .walleye: return "🐠"
        case .roach: return "🐡"
        case .bream: return "🐟"
        case .crucianCarp: return "🎏"
        case .whitefish: return "🐟"
        case .trout: return "🐠"
        case .burbot: return "🐡"
        case .ide: return "🐟"
        case .rudd: return "🐠"
        }
    }
    var preferredDepth: ClosedRange<Double> { 
        switch self {
        case .perch: return 1.5...5.0
        case .pike: return 2.0...8.0
        case .walleye: return 3.0...10.0
        case .roach: return 1.0...4.0
        case .bream: return 3.0...8.0
        case .crucianCarp: return 1.0...3.0
        case .whitefish: return 2.0...6.0
        case .trout: return 1.5...5.0
        case .burbot: return 4.0...12.0
        case .ide: return 1.5...5.0
        case .rudd: return 0.5...3.0
        }
    }
}

enum WaterBodyType: String, Codable, CaseIterable, Identifiable {
    case lake, river, reservoir, pond
    var id: String { rawValue }
    var title: String {
        switch self {
        case .lake: return "Lake"
        case .river: return "River"
        case .reservoir: return "Reservoir"
        case .pond: return "Pond"
        }
    }
}

enum BaitType: String, Codable, CaseIterable, Identifiable {
    case mormyshka, balancer, verticalSpoon, rattlin, liveBait, bloodworm, maggot, tipUp
    var id: String { rawValue }
    var title: String {
        switch self {
        case .mormyshka: return "Mormyshka"
        case .balancer: return "Balancer"
        case .verticalSpoon: return "Vertical Spoon"
        case .rattlin: return "Rattlin"
        case .liveBait: return "Live Bait"
        case .bloodworm: return "Bloodworm"
        case .maggot: return "Maggot"
        case .tipUp: return "Tip-Up Rig"
        }
    }
    var icon: String {
        switch self {
        case .mormyshka: return "⚓"
        case .balancer: return "🪝"
        case .verticalSpoon: return "🥄"
        case .rattlin: return "🔔"
        case .liveBait: return "🪱"
        case .bloodworm: return "🔴"
        case .maggot: return "🟡"
        case .tipUp: return "🎣"
        }
    }
}

enum WeatherCondition: String, Codable, CaseIterable, Identifiable {
    case sunny, partlyCloudy, cloudy, overcast, snowing, windy, foggy
    var id: String { rawValue }
    var title: String {
        switch self {
        case .sunny: return "Sunny"
        case .partlyCloudy: return "Partly Cloudy"
        case .cloudy: return "Cloudy"
        case .overcast: return "Overcast"
        case .snowing: return "Snowing"
        case .windy: return "Windy"
        case .foggy: return "Foggy"
        }
    }
    var icon: String {
        switch self {
        case .sunny: return "☀️"
        case .partlyCloudy: return "⛅"
        case .cloudy: return "☁️"
        case .overcast: return "🌫"
        case .snowing: return "🌨"
        case .windy: return "💨"
        case .foggy: return "🌁"
        }
    }
}

enum WindLevel: String, Codable, CaseIterable, Identifiable {
    case calm, light, moderate, strong
    var id: String { rawValue }
    var title: String {
        switch self {
        case .calm: return "Calm"
        case .light: return "Light"
        case .moderate: return "Moderate"
        case .strong: return "Strong"
        }
    }
}

enum PressureLevel: String, Codable, CaseIterable, Identifiable {
    case low, normal, high, rising, falling
    var id: String { rawValue }
    var title: String {
        switch self {
        case .low: return "Low"
        case .normal: return "Normal"
        case .high: return "High"
        case .rising: return "Rising"
        case .falling: return "Falling"
        }
    }
}

enum BottomType: String, Codable, CaseIterable, Identifiable {
    case mud, sand, gravel, clay, vegetation, rocks
    var id: String { rawValue }
    var title: String {
        switch self {
        case .mud: return "Mud"
        case .sand: return "Sand"
        case .gravel: return "Gravel"
        case .clay: return "Clay"
        case .vegetation: return "Vegetation"
        case .rocks: return "Rocks"
        }
    }
}

enum IceColor: String, Codable, CaseIterable, Identifiable {
    case clear, white, gray, dark, layered
    var id: String { rawValue }
    var title: String {
        switch self {
        case .clear: return "Clear/Transparent"
        case .white: return "White/Opaque"
        case .gray: return "Gray"
        case .dark: return "Dark"
        case .layered: return "Layered/Mixed"
        }
    }
    var riskMultiplier: Double {
        switch self {
        case .clear: return 0.8
        case .white: return 1.0
        case .gray: return 1.3
        case .dark: return 1.5
        case .layered: return 1.4
        }
    }
}

enum RiskLevel: String, Codable {
    case low, moderate, high, extreme
    var title: String {
        switch self {
        case .low: return "Low Risk"
        case .moderate: return "Moderate Risk"
        case .high: return "High Risk"
        case .extreme: return "Extreme Danger"
        }
    }
    var icon: String {
        switch self {
        case .low: return "checkmark.shield.fill"
        case .moderate: return "exclamationmark.shield.fill"
        case .high: return "exclamationmark.triangle.fill"
        case .extreme: return "xmark.octagon.fill"
        }
    }
}

enum DrillScenario: String, Codable, CaseIterable, Identifiable {
    case activePerch, staticWalleye, pikeSearch, breamDeep, mixedSearch
    var id: String { rawValue }
    var title: String {
        switch self {
        case .activePerch: return "Active Perch Hunt"
        case .staticWalleye: return "Static Walleye"
        case .pikeSearch: return "Pike Search"
        case .breamDeep: return "Deep Bream"
        case .mixedSearch: return "Mixed Search"
        }
    }
    var description: String {
        switch self {
        case .activePerch: return "Fast-paced hole-hopping for aggressive perch"
        case .staticWalleye: return "Patient deep-water walleye approach"
        case .pikeSearch: return "Wide coverage for predatory pike"
        case .breamDeep: return "Concentrated deep-water bream pattern"
        case .mixedSearch: return "Versatile multi-species exploration"
        }
    }
}

enum PatternType: String, Codable, CaseIterable, Identifiable {
    case line, fan, grid, arc, zigzag
    var id: String { rawValue }
    var title: String {
        switch self {
        case .line: return "Line"
        case .fan: return "Fan"
        case .grid: return "Grid"
        case .arc: return "Arc"
        case .zigzag: return "Zigzag"
        }
    }
}

enum LureColor: String, Codable, CaseIterable, Identifiable {
    case silver, gold, red, green, glow, natural, bright, dark, uv
    var id: String { rawValue }
    var title: String {
        switch self {
        case .silver: return "Silver"
        case .gold: return "Gold"
        case .red: return "Red"
        case .green: return "Green"
        case .glow: return "Glow"
        case .natural: return "Natural"
        case .bright: return "Bright"
        case .dark: return "Dark"
        case .uv: return "UV"
        }
    }
}

enum RetrieveStyle: String, Codable, CaseIterable, Identifiable {
    case aggressive, slow, pause, lift, shake, combined
    var id: String { rawValue }
    var title: String {
        switch self {
        case .aggressive: return "Aggressive"
        case .slow: return "Slow"
        case .pause: return "Long Pause"
        case .lift: return "Lift & Drop"
        case .shake: return "Shake"
        case .combined: return "Combined"
        }
    }
}

enum TacticSituation: String, Codable, CaseIterable, Identifiable {
    case noBite, smallFish, singleHit, weakBite, activeBite, lostFish
    var id: String { rawValue }
    var title: String {
        switch self {
        case .noBite: return "No Bite At All"
        case .smallFish: return "Only Small Fish"
        case .singleHit: return "Single Hit Then Silence"
        case .weakBite: return "Very Weak Bites"
        case .activeBite: return "Active But Not Hooking"
        case .lostFish: return "Losing Fish"
        }
    }
    var icon: String {
        switch self {
        case .noBite: return "😶"
        case .smallFish: return "🐟"
        case .singleHit: return "💥"
        case .weakBite: return "👆"
        case .activeBite: return "🔥"
        case .lostFish: return "💨"
        }
    }
}

enum TacticAction: String, Codable, CaseIterable, Identifiable {
    case changeDepth, moveSpot, changeBait, changeTechnique, increasePause, decreaseLure, tryLiveBait, changeColor, drillNewHoles
    var id: String { rawValue }
    var title: String {
        switch self {
        case .changeDepth: return "Change Depth"
        case .moveSpot: return "Move to Another Spot"
        case .changeBait: return "Switch Bait Type"
        case .changeTechnique: return "Change Technique"
        case .increasePause: return "Increase Pause Duration"
        case .decreaseLure: return "Downsize Lure"
        case .tryLiveBait: return "Try Live Bait"
        case .changeColor: return "Change Lure Color"
        case .drillNewHoles: return "Drill New Holes"
        }
    }
    var description: String {
        switch self {
        case .changeDepth: return "Try 0.5-1m higher or lower from current depth"
        case .moveSpot: return "Move at least 15-20m to fresh water"
        case .changeBait: return "Switch between jig and live bait categories"
        case .changeTechnique: return "Change retrieve speed and pattern"
        case .increasePause: return "Hold 3-5 seconds longer between movements"
        case .decreaseLure: return "Go one size smaller on your current lure"
        case .tryLiveBait: return "Switch to bloodworm or maggot"
        case .changeColor: return "Try contrasting color from current"
        case .drillNewHoles: return "Drill 3-4 holes in a new direction"
        }
    }
}

enum TripType: String, Codable, CaseIterable, Identifiable {
    case short, fullDay, overnight, activeSearch, family, tournament
    var id: String { rawValue }
    var title: String {
        switch self {
        case .short: return "Quick Trip (2-3h)"
        case .fullDay: return "Full Day"
        case .overnight: return "Overnight"
        case .activeSearch: return "Active Search"
        case .family: return "Family Format"
        case .tournament: return "Tournament"
        }
    }
}

enum ChecklistCategory: String, Codable, CaseIterable, Identifiable {
    case essential, safety, bait, tools, comfort, food
    var id: String { rawValue }
    var title: String {
        switch self {
        case .essential: return "Essential"
        case .safety: return "Safety"
        case .bait: return "Bait & Tackle"
        case .tools: return "Tools"
        case .comfort: return "Comfort"
        case .food: return "Food & Drink"
        }
    }
    var icon: String {
        switch self {
        case .essential: return "star.fill"
        case .safety: return "cross.fill"
        case .bait: return "scalemass.fill"
        case .tools: return "wrench.fill"
        case .comfort: return "hand.thumbsup.fill"
        case .food: return "cup.and.saucer.fill"
        }
    }
}

struct CatchRecord: Codable, Identifiable {
    var id: UUID
    var date: Date
    var fish: FishSpecies
    var weight: Double?
    var length: Double?
    var depth: Double
    var bait: BaitType
    var time: Date
    var spotId: UUID?
    var sessionId: UUID?
    var notes: String
    
    init(id: UUID = UUID(), date: Date = Date(), fish: FishSpecies, weight: Double? = nil, length: Double? = nil, depth: Double, bait: BaitType, time: Date = Date(), spotId: UUID? = nil, sessionId: UUID? = nil, notes: String = "") {
        self.id = id; self.date = date; self.fish = fish; self.weight = weight; self.length = length
        self.depth = depth; self.bait = bait; self.time = time; self.spotId = spotId; self.sessionId = sessionId; self.notes = notes
    }
}

struct FishingSpot: Codable, Identifiable {
    var id: UUID
    var name: String
    var depth: Double
    var bottomType: BottomType
    var targetFish: [FishSpecies]
    var rating: Double
    var visits: Int
    var lastVisit: Date?
    var notes: String
    
    init(id: UUID = UUID(), name: String, depth: Double, bottomType: BottomType, targetFish: [FishSpecies] = [], rating: Double = 50, visits: Int = 0, lastVisit: Date? = nil, notes: String = "") {
        self.id = id; self.name = name; self.depth = depth; self.bottomType = bottomType
        self.targetFish = targetFish; self.rating = rating; self.visits = visits; self.lastVisit = lastVisit; self.notes = notes
    }
}

struct BiteSession: Codable, Identifiable {
    var id: UUID
    var date: Date
    var waterBody: String
    var waterType: WaterBodyType
    var targetFish: FishSpecies
    var depth: Double
    var bait: BaitType
    var weather: WeatherCondition
    var temperature: Int
    var wind: WindLevel
    var pressure: PressureLevel
    var score: Int
    var catches: Int
    var notes: String
    var isComplete: Bool
    
    init(id: UUID = UUID(), date: Date = Date(), waterBody: String = "", waterType: WaterBodyType = .lake, targetFish: FishSpecies = .perch, depth: Double = 3.0, bait: BaitType = .mormyshka, weather: WeatherCondition = .cloudy, temperature: Int = -5, wind: WindLevel = .calm, pressure: PressureLevel = .normal, score: Int = 0, catches: Int = 0, notes: String = "", isComplete: Bool = false) {
        self.id = id; self.date = date; self.waterBody = waterBody; self.waterType = waterType
        self.targetFish = targetFish; self.depth = depth; self.bait = bait; self.weather = weather
        self.temperature = temperature; self.wind = wind; self.pressure = pressure; self.score = score
        self.catches = catches; self.notes = notes; self.isComplete = isComplete
    }
}

struct IceAssessment: Codable, Identifiable {
    var id: UUID
    var date: Date
    var thickness: Double
    var color: IceColor
    var hasSnow: Bool
    var hasCurrent: Bool
    var hasCracks: Bool
    var isThawing: Bool
    var waterType: WaterBodyType
    var riskLevel: RiskLevel
    var recommendations: [String]
    
    init(id: UUID = UUID(), date: Date = Date(), thickness: Double = 10, color: IceColor = .white, hasSnow: Bool = false, hasCurrent: Bool = false, hasCracks: Bool = false, isThawing: Bool = false, waterType: WaterBodyType = .lake, riskLevel: RiskLevel = .moderate, recommendations: [String] = []) {
        self.id = id; self.date = date; self.thickness = thickness; self.color = color
        self.hasSnow = hasSnow; self.hasCurrent = hasCurrent; self.hasCracks = hasCracks
        self.isThawing = isThawing; self.waterType = waterType; self.riskLevel = riskLevel; self.recommendations = recommendations
    }
}

struct DrillSession: Codable, Identifiable {
    var id: UUID
    var date: Date
    var scenario: DrillScenario
    var pattern: PatternType
    var holeCount: Int
    var spacing: Double
    var targetFish: FishSpecies
    var depth: Double
    var catches: Int
    var wasEffective: Bool
    
    init(id: UUID = UUID(), date: Date = Date(), scenario: DrillScenario = .activePerch, pattern: PatternType = .line, holeCount: Int = 8, spacing: Double = 5, targetFish: FishSpecies = .perch, depth: Double = 3, catches: Int = 0, wasEffective: Bool = false) {
        self.id = id; self.date = date; self.scenario = scenario; self.pattern = pattern
        self.holeCount = holeCount; self.spacing = spacing; self.targetFish = targetFish
        self.depth = depth; self.catches = catches; self.wasEffective = wasEffective
    }
}

struct LureRotationEntry: Codable, Identifiable {
    var id: UUID
    var bait: BaitType
    var color: LureColor
    var style: RetrieveStyle
    var startTime: Date
    var duration: TimeInterval
    var contacts: Int
    var catches: Int
    
    init(id: UUID = UUID(), bait: BaitType = .mormyshka, color: LureColor = .silver, style: RetrieveStyle = .slow, startTime: Date = Date(), duration: TimeInterval = 0, contacts: Int = 0, catches: Int = 0) {
        self.id = id; self.bait = bait; self.color = color; self.style = style
        self.startTime = startTime; self.duration = duration; self.contacts = contacts; self.catches = catches
    }
}

struct LureSession: Codable, Identifiable {
    var id: UUID
    var date: Date
    var rotations: [LureRotationEntry]
    var totalCatches: Int
    var isActive: Bool
    
    init(id: UUID = UUID(), date: Date = Date(), rotations: [LureRotationEntry] = [], totalCatches: Int = 0, isActive: Bool = false) {
        self.id = id; self.date = date; self.rotations = rotations; self.totalCatches = totalCatches; self.isActive = isActive
    }
}

struct TacticEntry: Codable, Identifiable {
    var id: UUID
    var date: Date
    var situation: TacticSituation
    var suggestedActions: [TacticAction]
    var chosenAction: TacticAction?
    var wasSuccessful: Bool?
    var sessionId: UUID?
    
    init(id: UUID = UUID(), date: Date = Date(), situation: TacticSituation, suggestedActions: [TacticAction] = [], chosenAction: TacticAction? = nil, wasSuccessful: Bool? = nil, sessionId: UUID? = nil) {
        self.id = id; self.date = date; self.situation = situation; self.suggestedActions = suggestedActions
        self.chosenAction = chosenAction; self.wasSuccessful = wasSuccessful; self.sessionId = sessionId
    }
}

struct ChecklistItem: Codable, Identifiable {
    var id: UUID
    var name: String
    var category: ChecklistCategory
    var isChecked: Bool
    var timesForgotten: Int
    
    init(id: UUID = UUID(), name: String, category: ChecklistCategory, isChecked: Bool = false, timesForgotten: Int = 0) {
        self.id = id; self.name = name; self.category = category; self.isChecked = isChecked; self.timesForgotten = timesForgotten
    }
}

struct TripChecklist: Codable, Identifiable {
    var id: UUID
    var tripType: TripType
    var items: [ChecklistItem]
    var date: Date
    var isCompleted: Bool
    var forgottenItems: [String]
    
    init(id: UUID = UUID(), tripType: TripType, items: [ChecklistItem] = [], date: Date = Date(), isCompleted: Bool = false, forgottenItems: [String] = []) {
        self.id = id; self.tripType = tripType; self.items = items; self.date = date
        self.isCompleted = isCompleted; self.forgottenItems = forgottenItems
    }
}

struct SessionDebrief: Codable, Identifiable {
    var id: UUID
    var sessionDate: Date
    var summary: String
    var bestSpot: String?
    var bestTimeWindow: String?
    var bestBait: String?
    var totalCatches: Int
    var totalWeight: Double?
    var duration: TimeInterval
    var recommendations: [String]
    var sessionId: UUID?
    
    init(id: UUID = UUID(), sessionDate: Date = Date(), summary: String = "", bestSpot: String? = nil, bestTimeWindow: String? = nil, bestBait: String? = nil, totalCatches: Int = 0, totalWeight: Double? = nil, duration: TimeInterval = 0, recommendations: [String] = [], sessionId: UUID? = nil) {
        self.id = id; self.sessionDate = sessionDate; self.summary = summary; self.bestSpot = bestSpot
        self.bestTimeWindow = bestTimeWindow; self.bestBait = bestBait; self.totalCatches = totalCatches
        self.totalWeight = totalWeight; self.duration = duration; self.recommendations = recommendations; self.sessionId = sessionId
    }
}

struct UserProfile: Codable {
    var name: String
    var experienceLevel: ExperienceLevel
    var favoriteFish: FishSpecies
    var joinDate: Date
    var totalSessions: Int
    var totalCatches: Int
    var totalWeight: Double
    var bestCatchWeight: Double
    var favoriteSpot: String
    var onboardingCompleted: Bool
    
    static let `default` = UserProfile(
        name: "",
        experienceLevel: .beginner,
        favoriteFish: .perch,
        joinDate: Date(),
        totalSessions: 0,
        totalCatches: 0,
        totalWeight: 0,
        bestCatchWeight: 0,
        favoriteSpot: "",
        onboardingCompleted: false
    )
}

enum ExperienceLevel: String, Codable, CaseIterable, Identifiable {
    case beginner, intermediate, advanced, expert
    var id: String { rawValue }
    var title: String {
        switch self {
        case .beginner: return "Beginner"
        case .intermediate: return "Intermediate"
        case .advanced: return "Advanced"
        case .expert: return "Expert"
        }
    }
}

enum TabItem: Int, CaseIterable {
    case home = 0, session, journal, profile
    var title: String {
        switch self {
        case .home: return "Home"
        case .session: return "Session"
        case .journal: return "Journal"
        case .profile: return "Profile"
        }
    }
    var icon: String {
        switch self {
        case .home: return "snowflake"
        case .session: return "flame.fill"
        case .journal: return "book.fill"
        case .profile: return "person.fill"
        }
    }
}

enum FeatureScreen: String, Identifiable, CaseIterable {
    case biteCompass, spotRanker, iceRisk, drillPattern, lureRotation, sessionTactic, catchMemory, tripReadiness, debrief
    var id: String { rawValue }
    var title: String {
        switch self {
        case .biteCompass: return "Bite Compass"
        case .spotRanker: return "Spot Ranker"
        case .iceRisk: return "Ice Risk Lens"
        case .drillPattern: return "Drill Planner"
        case .lureRotation: return "Lure Coach"
        case .sessionTactic: return "Tactic Engine"
        case .catchMemory: return "Catch Memory"
        case .tripReadiness: return "Trip Builder"
        case .debrief: return "Debrief"
        }
    }
    var subtitle: String {
        switch self {
        case .biteCompass: return "Personal bite probability engine"
        case .spotRanker: return "Rank your fishing spots"
        case .iceRisk: return "Ice safety assessment"
        case .drillPattern: return "Drill hole pattern generator"
        case .lureRotation: return "Lure rotation assistant"
        case .sessionTactic: return "What to do next"
        case .catchMemory: return "Your catch journal"
        case .tripReadiness: return "Trip preparation checklist"
        case .debrief: return "Post-session analysis"
        }
    }
    var icon: String {
        switch self {
        case .biteCompass: return "safari.fill"
        case .spotRanker: return "mappin.and.ellipse"
        case .iceRisk: return "shield.fill"
        case .drillPattern: return "circle.grid.3x3.fill"
        case .lureRotation: return "arrow.triangle.2.circlepath"
        case .sessionTactic: return "lightbulb.fill"
        case .catchMemory: return "tray.full.fill"
        case .tripReadiness: return "checklist"
        case .debrief: return "doc.text.magnifyingglass"
        }
    }
    var accentColorName: String {
        switch self {
        case .biteCompass: return "goldenAmber"
        case .spotRanker: return "iceTeal"
        case .iceRisk: return "coralRed"
        case .drillPattern: return "steelBlue"
        case .lureRotation: return "warmOrange"
        case .sessionTactic: return "softLavender"
        case .catchMemory: return "goldenAmber"
        case .tripReadiness: return "iceTeal"
        case .debrief: return "paleIce"
        }
    }
}
