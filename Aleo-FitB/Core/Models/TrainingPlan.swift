import Foundation
import SwiftData

enum TrainingGoal: String, Codable, CaseIterable, Identifiable {
    case strength, hypertrophy, endurance, general
    var id: String { rawValue }
    var displayName: String { rawValue.capitalized }
}

enum TrainingSplit: String, Codable, CaseIterable, Identifiable {
    case abcSplit = "abc_split"
    case fullBody = "full_body"
    case upperLower = "upper_lower"
    case pushPullLegs = "push_pull_legs"
    case custom
    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .abcSplit: return "A/B/C Split"
        case .fullBody: return "Full Body"
        case .upperLower: return "Upper/Lower"
        case .pushPullLegs: return "Push/Pull/Legs"
        case .custom: return "Custom"
        }
    }

    var workoutCount: Int {
        switch self {
        case .abcSplit: return 3
        case .fullBody: return 3
        case .upperLower: return 4
        case .pushPullLegs: return 3
        case .custom: return 3
        }
    }

    var subtitle: String {
        switch self {
        case .abcSplit: return "3-day rotation: Back/Bi, Chest/Tri, Legs"
        case .fullBody: return "Hit all major muscles every session"
        case .upperLower: return "Alternate upper and lower body"
        case .pushPullLegs: return "Push, Pull, and Leg days"
        case .custom: return "Build your own program"
        }
    }
}

enum ExperienceLevel: String, Codable, CaseIterable, Identifiable {
    case beginner, intermediate, advanced
    var id: String { rawValue }
    var displayName: String { rawValue.capitalized }
}

enum Variability: String, Codable, CaseIterable {
    case consistent, balanced, variable
}

@Model
final class TrainingPlan {
    @Attribute(.unique) var id: String
    var goal: TrainingGoal
    var split: TrainingSplit
    var experienceLevel: ExperienceLevel
    var defaultDurationMinutes: Int
    var workoutsPerWeek: Int
    var preferredDays: [Int] // 1=Sun, 7=Sat
    var variability: Variability
    var enableCircuits: Bool
    var enableSupersets: Bool
    var enableTimedIntervals: Bool
    var includeWarmup: Bool
    var includeCooldown: Bool
    var includeCardio: Bool
    var isPregnancyMode: Bool
    var createdAt: Date
    var updatedAt: Date

    init(id: String = UUID().uuidString, goal: TrainingGoal = .hypertrophy, split: TrainingSplit = .abcSplit, experienceLevel: ExperienceLevel = .intermediate, defaultDurationMinutes: Int = 60, workoutsPerWeek: Int = 4, preferredDays: [Int] = [], variability: Variability = .balanced, enableCircuits: Bool = false, enableSupersets: Bool = false, enableTimedIntervals: Bool = false, includeWarmup: Bool = true, includeCooldown: Bool = true, includeCardio: Bool = false, isPregnancyMode: Bool = false) {
        self.id = id
        self.goal = goal
        self.split = split
        self.experienceLevel = experienceLevel
        self.defaultDurationMinutes = defaultDurationMinutes
        self.workoutsPerWeek = workoutsPerWeek
        self.preferredDays = preferredDays
        self.variability = variability
        self.enableCircuits = enableCircuits
        self.enableSupersets = enableSupersets
        self.enableTimedIntervals = enableTimedIntervals
        self.includeWarmup = includeWarmup
        self.includeCooldown = includeCooldown
        self.includeCardio = includeCardio
        self.isPregnancyMode = isPregnancyMode
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}
