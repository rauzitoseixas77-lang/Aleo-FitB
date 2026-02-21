import SwiftUI

// MARK: - Tab Definition

enum AppTab: String, CaseIterable, Identifiable {
    case workout = "Workout"
    case health = "Health"
    case bot = "Bot"
    case medications = "Meds"
    case settings = "Settings"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .workout: return "figure.strengthtraining.traditional"
        case .health: return "heart.text.square"
        case .bot: return "bubble.left.and.text.bubble.right"
        case .medications: return "pills"
        case .settings: return "gearshape"
        }
    }
}

// MARK: - Navigation Routes

enum WorkoutRoute: Hashable {
    case detail(sessionId: String)
    case exerciseDetail(exerciseId: String)
    case activeSession(sessionId: String)
    case summary(sessionId: String)
}

enum HealthRoute: Hashable {
    case labs
    case biometrics
    case sleep
    case bodyComposition
    case muscleDetail(muscleGroup: String)
    case workoutHistory(sessionId: String)
    case milestones
    case weeklyReport
}

enum SettingsRoute: Hashable {
    case myPlan
    case equipment
    case healthKit
    case geneticImport
    case labImport
}

// MARK: - Main Tab View

struct MainTabView: View {
    @State private var selectedTab: AppTab = .workout

    var body: some View {
        TabView(selection: $selectedTab) {
            ForEach(AppTab.allCases) { tab in
                Tab(tab.rawValue, systemImage: tab.icon, value: tab) {
                    tabContent(for: tab)
                }
            }
        }
        .tint(AleoTheme.primaryOrange)
    }

    @ViewBuilder
    private func tabContent(for tab: AppTab) -> some View {
        switch tab {
        case .workout:
            WorkoutHomeView()
        case .health:
            HealthHubView()
        case .bot:
            BotChatView()
        case .medications:
            MedicationsHomeView()
        case .settings:
            NavigationStack {
                SettingsHomeView()
            }
        }
    }
}

// MARK: - Health Hub (merges Body, Targets, Log + new Health features)

/// Unified Health tab combining existing Body/Recovery, Targets, Log views
/// with new Health dashboard, Labs, Biometrics, and Sleep features.
struct HealthHubView: View {
    @State private var selectedSection: HealthSection = .dashboard

    enum HealthSection: String, CaseIterable, Identifiable {
        case dashboard = "Dashboard"
        case body = "Body"
        case targets = "Targets"
        case log = "Log"

        var id: String { rawValue }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AleoTheme.background
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Section Picker
                    Picker("Section", selection: $selectedSection) {
                        ForEach(HealthSection.allCases) { section in
                            Text(section.rawValue).tag(section)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal, AleoTheme.spacingLG)
                    .padding(.top, AleoTheme.spacingSM)

                    // Content
                    switch selectedSection {
                    case .dashboard:
                        HealthDashboardView()
                    case .body:
                        BodyHomeView()
                    case .targets:
                        TargetsHomeView()
                    case .log:
                        LogHomeView()
                    }
                }
            }
            .navigationTitle("Health")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: HealthRoute.self) { route in
                switch route {
                case .labs:
                    LabsDetailView()
                case .biometrics:
                    BiometricsDetailView()
                case .sleep:
                    SleepDetailPlaceholderView()
                case .bodyComposition:
                    BodyCompositionDetailPlaceholderView()
                case .muscleDetail, .workoutHistory, .milestones, .weeklyReport:
                    EmptyView()
                }
            }
        }
    }
}

// MARK: - Detail Placeholder Views (for Sleep and Body Composition)

struct SleepDetailPlaceholderView: View {
    var body: some View {
        ZStack {
            AleoTheme.background.ignoresSafeArea()
            VStack(spacing: AleoTheme.spacingLG) {
                Spacer()
                Image(systemName: "bed.double.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(AleoTheme.textTertiary)
                Text("Sleep Tracking")
                    .font(AleoTheme.titleFont)
                    .foregroundStyle(AleoTheme.textPrimary)
                Text("Connect Apple Health to see sleep data, duration trends, and sleep quality analysis.")
                    .font(AleoTheme.bodyFont)
                    .foregroundStyle(AleoTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, AleoTheme.spacingXL)
                Spacer()
            }
        }
        .navigationTitle("Sleep")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct BodyCompositionDetailPlaceholderView: View {
    var body: some View {
        ZStack {
            AleoTheme.background.ignoresSafeArea()
            VStack(spacing: AleoTheme.spacingLG) {
                Spacer()
                Image(systemName: "figure.stand")
                    .font(.system(size: 64))
                    .foregroundStyle(AleoTheme.textTertiary)
                Text("Body Composition")
                    .font(AleoTheme.titleFont)
                    .foregroundStyle(AleoTheme.textPrimary)
                Text("Track weight, BMI, and body fat percentage trends over time.")
                    .font(AleoTheme.bodyFont)
                    .foregroundStyle(AleoTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, AleoTheme.spacingXL)
                Spacer()
            }
        }
        .navigationTitle("Body Composition")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// BotPlaceholderView removed — replaced by BotChatView

