import SwiftUI
import SwiftData

struct SettingsHomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(AppContainer.self) private var container

    @Query private var preferences: [UserPreferences]
    private var userPrefs: UserPreferences? { preferences.first }

    @State private var selectedWeightUnit: WeightUnit = .lb
    @State private var notificationsEnabled: Bool = false
    @State private var restTimerSound: Bool = true
    @State private var restTimerVibration: Bool = true

    var body: some View {
        ZStack {
            AleoTheme.background
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: AleoTheme.spacingLG) {
                    // Header
                    VStack(alignment: .leading, spacing: AleoTheme.spacingSM) {
                        Text("Settings")
                            .font(AleoTheme.titleFont)
                            .foregroundStyle(AleoTheme.textPrimary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, AleoTheme.spacingLG)
                    .padding(.top, AleoTheme.spacingLG)

                    // Training Section
                    SettingsSection(title: "Training") {
                        NavigationLink {
                            PlanSettingsView()
                        } label: {
                            SettingsRow(
                                icon: "figure.strengthtraining.traditional",
                                title: "My Plan",
                                subtitle: "Training goals and preferences"
                            )
                        }

                        NavigationLink {
                            EquipmentEditorView()
                        } label: {
                            SettingsRow(
                                icon: "scalemass.fill",
                                title: "Equipment",
                                subtitle: "Manage available equipment"
                            )
                        }
                    }

                    // Preferences Section
                    SettingsSection(title: "Preferences") {
                        SettingsPickerCard(
                            icon: "minus.plus.batteryblock.fill",
                            title: "Weight Unit",
                            subtitle: "Display weights in",
                            selection: $selectedWeightUnit,
                            options: WeightUnit.allCases,
                            displayName: { $0.displayName }
                        )
                        .onChange(of: selectedWeightUnit) { _, newValue in
                            userPrefs?.weightUnit = newValue
                            modelContext.saveQuietly()
                        }

                        SettingsToggleCard(
                            icon: "bell.fill",
                            title: "Notifications",
                            subtitle: "Workout reminders",
                            isOn: $notificationsEnabled
                        )
                        .onChange(of: notificationsEnabled) { _, newValue in
                            userPrefs?.notificationsEnabled = newValue
                            modelContext.saveQuietly()
                        }

                        SettingsToggleCard(
                            icon: "speaker.wave.2.fill",
                            title: "Rest Timer Sound",
                            subtitle: "Play sound when rest completes",
                            isOn: $restTimerSound
                        )
                        .onChange(of: restTimerSound) { _, newValue in
                            userPrefs?.restTimerSound = newValue
                            modelContext.saveQuietly()
                        }

                        SettingsToggleCard(
                            icon: "iphone.radiowaves.left.and.right",
                            title: "Rest Timer Vibration",
                            subtitle: "Vibrate when rest completes",
                            isOn: $restTimerVibration
                        )
                        .onChange(of: restTimerVibration) { _, newValue in
                            userPrefs?.restTimerVibration = newValue
                            modelContext.saveQuietly()
                        }
                    }

                    // Data Sources Section
                    SettingsSection(title: "Data Sources") {
                        NavigationLink {
                            GeneticImportView()
                        } label: {
                            SettingsRow(
                                icon: "dna",
                                title: "Genetic Data",
                                subtitle: userPrefs?.geneticDataImported == true ? "Data imported" : "Import 23andMe file"
                            )
                        }

                        NavigationLink {
                            LabImportView()
                        } label: {
                            SettingsRow(
                                icon: "doc.text.viewfinder",
                                title: "Lab Results",
                                subtitle: "Import via camera or PDF"
                            )
                        }

                        NavigationLink {
                            HealthKitSettingsView()
                        } label: {
                            SettingsRow(
                                icon: "heart.fill",
                                title: "Apple Health",
                                subtitle: "Sync workouts and metrics"
                            )
                        }
                    }

                    // About Section
                    SettingsSection(title: "About") {
                        SettingsInfoCard(
                            icon: "info.circle.fill",
                            title: "Version",
                            value: "1.0.0 (Build 1)"
                        )
                    }
                }
                .padding(.bottom, AleoTheme.spacingXL)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if let prefs = userPrefs {
                selectedWeightUnit = prefs.weightUnit
                notificationsEnabled = prefs.notificationsEnabled
                restTimerSound = prefs.restTimerSound
                restTimerVibration = prefs.restTimerVibration
            }
        }
    }
}

// MARK: - Supporting Views

struct SettingsSection<Content: View>: View {
    let title: String
    let content: Content

    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AleoTheme.spacingMD) {
            Text(title)
                .font(AleoTheme.captionFont)
                .foregroundStyle(AleoTheme.textTertiary)
                .textCase(.uppercase)
                .padding(.horizontal, AleoTheme.spacingLG)

            VStack(spacing: AleoTheme.spacingSM) {
                content
            }
            .padding(.horizontal, AleoTheme.spacingLG)
        }
    }
}

struct SettingsRow: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        AleoCard {
            HStack {
                Image(systemName: icon)
                    .foregroundStyle(AleoTheme.primaryOrange)
                    .font(.system(size: 20))
                    .frame(width: 28)

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(AleoTheme.headlineFont)
                        .foregroundStyle(AleoTheme.textPrimary)
                    Text(subtitle)
                        .font(AleoTheme.captionFont)
                        .foregroundStyle(AleoTheme.textSecondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundStyle(AleoTheme.textTertiary)
                    .font(.system(size: 14))
            }
        }
    }
}

// MARK: - HealthKit Settings

struct HealthKitSettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(AppContainer.self) private var container
    @Query private var preferences: [UserPreferences]
    private var userPrefs: UserPreferences? { preferences.first }

    @State private var healthKitEnabled = false
    @State private var enabledCategories: Set<String> = []
    @State private var authorizationError: String?

    var body: some View {
        ZStack {
            AleoTheme.background
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: AleoTheme.spacingLG) {
                    // Master toggle
                    AleoCard {
                        VStack(alignment: .leading, spacing: AleoTheme.spacingMD) {
                            HStack {
                                Image(systemName: "heart.fill")
                                    .foregroundStyle(AleoTheme.primaryOrange)
                                    .font(.system(size: 32))

                                Spacer()

                                Toggle("", isOn: $healthKitEnabled)
                                    .labelsHidden()
                                    .tint(AleoTheme.primaryOrange)
                            }

                            Text("Apple Health Integration")
                                .font(AleoTheme.headlineFont)
                                .foregroundStyle(AleoTheme.textPrimary)

                            Text("Connect with Apple Health to sync health data across categories.")
                                .font(AleoTheme.bodyFont)
                                .foregroundStyle(AleoTheme.textSecondary)
                        }
                    }
                    .onChange(of: healthKitEnabled) { _, newValue in
                        userPrefs?.healthKitEnabled = newValue
                        modelContext.saveQuietly()

                        if newValue {
                            Task {
                                do {
                                    try await container.healthKitManager.requestAuthorization()
                                    authorizationError = nil
                                } catch {
                                    authorizationError = error.localizedDescription
                                }
                            }
                        }
                    }

                    if healthKitEnabled {
                        // Per-category toggles
                        VStack(alignment: .leading, spacing: AleoTheme.spacingMD) {
                            Text("Data Categories")
                                .font(AleoTheme.captionFont)
                                .foregroundStyle(AleoTheme.textTertiary)
                                .textCase(.uppercase)
                                .padding(.horizontal, AleoTheme.spacingXS)

                            ForEach(container.healthKitSyncManager.availableCategories, id: \.categoryId) { category in
                                categoryToggle(for: category)
                            }
                        }

                        // Error display
                        if let error = authorizationError {
                            AleoCard {
                                HStack(spacing: AleoTheme.spacingSM) {
                                    Image(systemName: "exclamationmark.triangle.fill")
                                        .foregroundStyle(AleoTheme.destructive)
                                    Text(error)
                                        .font(AleoTheme.captionFont)
                                        .foregroundStyle(AleoTheme.textSecondary)
                                }
                            }
                        }

                        // Info
                        AleoCard {
                            VStack(alignment: .leading, spacing: AleoTheme.spacingSM) {
                                Text("How it works")
                                    .font(AleoTheme.headlineFont)
                                    .foregroundStyle(AleoTheme.textPrimary)

                                Text("Enable categories to sync data from Apple Health. Each category requests only the permissions it needs. Disabling a category stops syncing but keeps existing data.")
                                    .font(AleoTheme.bodyFont)
                                    .foregroundStyle(AleoTheme.textSecondary)
                            }
                        }
                    }
                }
                .padding(AleoTheme.spacingLG)
            }
        }
        .navigationTitle("Apple Health")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            healthKitEnabled = userPrefs?.healthKitEnabled ?? false
            enabledCategories = Set(userPrefs?.healthKitCategories ?? [])
        }
    }

    private func categoryToggle(for category: any HealthKitCategorySync) -> some View {
        let isEnabled = enabledCategories.contains(category.categoryId)
        let lastSync = container.healthKitSyncManager.lastSyncDates[category.categoryId]

        return AleoCard {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(category.displayName)
                        .font(AleoTheme.headlineFont)
                        .foregroundStyle(AleoTheme.textPrimary)

                    if let lastSync {
                        Text("Last synced: \(lastSync, style: .relative) ago")
                            .font(AleoTheme.captionFont)
                            .foregroundStyle(AleoTheme.textTertiary)
                    } else if isEnabled {
                        Text("Not yet synced")
                            .font(AleoTheme.captionFont)
                            .foregroundStyle(AleoTheme.textTertiary)
                    }
                }

                Spacer()

                Toggle("", isOn: Binding(
                    get: { isEnabled },
                    set: { newValue in
                        toggleCategory(category.categoryId, enabled: newValue)
                    }
                ))
                .labelsHidden()
                .tint(AleoTheme.primaryOrange)
            }
        }
    }

    private func toggleCategory(_ categoryId: String, enabled: Bool) {
        if enabled {
            enabledCategories.insert(categoryId)
        } else {
            enabledCategories.remove(categoryId)
        }

        userPrefs?.healthKitCategories = Array(enabledCategories)
        modelContext.saveQuietly()

        if enabled {
            Task {
                do {
                    try await container.healthKitSyncManager.requestAuthorization(for: categoryId)
                    await container.healthKitSyncManager.syncCategory(id: categoryId)
                    authorizationError = nil
                } catch {
                    authorizationError = error.localizedDescription
                }
            }
        }
    }
}
