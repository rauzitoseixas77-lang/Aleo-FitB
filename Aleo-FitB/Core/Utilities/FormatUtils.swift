import Foundation

enum FormatUtils {
    static func duration(seconds: Int) -> String {
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60
        let secs = seconds % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, secs)
        }
        return String(format: "%d:%02d", minutes, secs)
    }

    static func durationMinutes(seconds: Int) -> String {
        let minutes = seconds / 60
        return "\(minutes)m"
    }

    static func weight(_ value: Double, unit: String) -> String {
        if value.truncatingRemainder(dividingBy: 1) == 0 {
            return "\(Int(value)) \(unit)"
        }
        return String(format: "%.1f %@", value, unit)
    }

    static func volume(_ value: Double) -> String {
        if value >= 1000 {
            return String(format: "%.1fk", value / 1000)
        }
        return "\(Int(value))"
    }

    static func calories(_ value: Double) -> String {
        "\(Int(value)) cal"
    }

    static func percentage(_ value: Double) -> String {
        "\(Int(value))%"
    }

    static func setsRepsWeight(sets: Int, reps: Int, weight: Double?, unit: String) -> String {
        if let weight, weight > 0 {
            let weightStr = weight.truncatingRemainder(dividingBy: 1) == 0
                ? "\(Int(weight))"
                : String(format: "%.1f", weight)
            return "\(sets) sets \u{00B7} \(reps) reps \u{00B7} \(weightStr) \(unit)"
        }
        return "\(sets) sets \u{00B7} \(reps) reps"
    }

    static func streakText(weeks: Int) -> String {
        switch weeks {
        case 0: return "No streak"
        case 1: return "1 week"
        default: return "\(weeks) weeks"
        }
    }

    static func weeklyGoalText(completed: Int, goal: Int) -> String {
        "\(completed)/\(goal) days"
    }
}
