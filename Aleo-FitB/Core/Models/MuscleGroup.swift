import Foundation

enum MuscleCategory: String, Codable, CaseIterable {
    case push, pull, legs
}

enum MuscleGroup: String, Codable, CaseIterable, Identifiable {
    // Push
    case chest, shoulders, triceps
    // Pull
    case back, biceps, forearms
    // Legs
    case quadriceps, hamstrings, glutes, calves
    // Core
    case abdominals, obliques, lowerBack

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .lowerBack: return "Lower Back"
        default: return rawValue.capitalized
        }
    }

    var category: MuscleCategory {
        switch self {
        case .chest, .shoulders, .triceps: return .push
        case .back, .biceps, .forearms: return .pull
        case .quadriceps, .hamstrings, .glutes, .calves: return .legs
        case .abdominals, .obliques, .lowerBack: return .push // core grouped with push for targets
        }
    }
}
