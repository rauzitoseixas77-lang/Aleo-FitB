import SwiftUI
import WidgetKit

// MARK: - Widget Timeline Entry

struct WeeklyGoalEntry: TimelineEntry {
    let date: Date
    let workoutsCompleted: Int
    let weeklyGoal: Int
    let nextWorkoutName: String?
    let targetMuscles: [String]

    var progress: Double {
        guard weeklyGoal > 0 else { return 0 }
        return min(Double(workoutsCompleted) / Double(weeklyGoal), 1.0)
    }
}

// MARK: - Timeline Provider

struct WeeklyGoalTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> WeeklyGoalEntry {
        WeeklyGoalEntry(date: .now, workoutsCompleted: 3, weeklyGoal: 4, nextWorkoutName: "Push Day", targetMuscles: ["Chest", "Shoulders"])
    }

    func getSnapshot(in context: Context, completion: @escaping (WeeklyGoalEntry) -> Void) {
        completion(placeholder(in: context))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<WeeklyGoalEntry>) -> Void) {
        let data = WidgetDataWriter.readWeeklyProgress()
        let entry = WeeklyGoalEntry(
            date: .now,
            workoutsCompleted: data.workoutsCompleted,
            weeklyGoal: data.weeklyGoal,
            nextWorkoutName: data.nextWorkoutName,
            targetMuscles: data.targetMuscles
        )
        let nextUpdate = Calendar.current.date(byAdding: .hour, value: 1, to: .now) ?? .now
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }
}

// MARK: - Small Widget View

struct WeeklyGoalSmallView: View {
    let entry: WeeklyGoalEntry

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .stroke(Color.gray.opacity(0.3), lineWidth: 6)
                Circle()
                    .trim(from: 0, to: entry.progress)
                    .stroke(Color(hex: "FF6B35"), style: StrokeStyle(lineWidth: 6, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Text("\(entry.workoutsCompleted)/\(entry.weeklyGoal)")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }
            .frame(width: 60, height: 60)

            Text("Weekly Goal")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .containerBackground(Color(hex: "0D0D0D"), for: .widget)
    }
}

// MARK: - Medium Widget View

struct WeeklyGoalMediumView: View {
    let entry: WeeklyGoalEntry

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .stroke(Color.gray.opacity(0.3), lineWidth: 6)
                Circle()
                    .trim(from: 0, to: entry.progress)
                    .stroke(Color(hex: "FF6B35"), style: StrokeStyle(lineWidth: 6, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                VStack(spacing: 2) {
                    Text("\(entry.workoutsCompleted)/\(entry.weeklyGoal)")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    Text("days")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: 70, height: 70)

            VStack(alignment: .leading, spacing: 4) {
                Text("Up Next")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(entry.nextWorkoutName ?? "Rest Day")
                    .font(.headline)
                    .foregroundStyle(.white)
                if !entry.targetMuscles.isEmpty {
                    Text(entry.targetMuscles.joined(separator: ", "))
                        .font(.caption)
                        .foregroundStyle(Color(hex: "FF6B35"))
                }
            }

            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .containerBackground(Color(hex: "0D0D0D"), for: .widget)
    }
}

// MARK: - Widget Definition

struct WeeklyGoalWidget: Widget {
    let kind = "WeeklyGoalWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WeeklyGoalTimelineProvider()) { entry in
            WeeklyGoalWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Weekly Goal")
        .description("Track your weekly workout goal progress.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct WeeklyGoalWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    let entry: WeeklyGoalEntry

    var body: some View {
        switch family {
        case .systemSmall:
            WeeklyGoalSmallView(entry: entry)
        case .systemMedium:
            WeeklyGoalMediumView(entry: entry)
        default:
            WeeklyGoalSmallView(entry: entry)
        }
    }
}
