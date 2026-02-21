import Foundation
import SwiftData

enum MilestoneType: String, Codable, CaseIterable {
    case workoutCount
    case totalVolume
    case totalCalories
    case streakWeeks
    case personalRecord
}

@Model
final class Milestone {
    @Attribute(.unique) var id: String
    var type: MilestoneType
    var title: String
    var milestoneDescription: String
    var threshold: Double
    var isEarned: Bool
    var earnedAt: Date?
    var iconName: String

    init(id: String = UUID().uuidString, type: MilestoneType, title: String, description: String, threshold: Double, iconName: String = "trophy.fill") {
        self.id = id
        self.type = type
        self.title = title
        self.milestoneDescription = description
        self.threshold = threshold
        self.isEarned = false
        self.iconName = iconName
    }
}
