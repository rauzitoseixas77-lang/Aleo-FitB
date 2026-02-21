import SwiftUI
import SwiftData

struct EquipmentEditorView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(AppContainer.self) private var container

    @Query private var profiles: [EquipmentProfile]
    private var profile: EquipmentProfile? { profiles.first }

    @State private var profileName: String = "My Gym"
    @State private var selectedEquipment: Set<ExerciseEquipment> = []
    @State private var platesLb: [Double] = [45, 25, 10, 5, 2.5]
    @State private var platesKg: [Double] = [20, 10, 5, 2.5, 1.25]
    @State private var barbellWeightLb: Double = 45
    @State private var barbellWeightKg: Double = 20
    @State private var hasCollars: Bool = false
    @State private var collarWeightLb: Double = 0

    @State private var showingAddPlateLb: Bool = false
    @State private var showingAddPlateKg: Bool = false
    @State private var newPlateWeight: String = ""

    var body: some View {
        ZStack {
            AleoTheme.background
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: AleoTheme.spacingLG) {
                    // Profile Name
                    SettingsSection(title: "Profile Name") {
                        AleoCard {
                            TextField("Profile Name", text: $profileName)
                                .font(AleoTheme.bodyFont)
                                .foregroundStyle(AleoTheme.textPrimary)
                                .textFieldStyle(.plain)
                        }
                        .onChange(of: profileName) { _, newValue in
                            profile?.name = newValue
                            modelContext.saveQuietly()
                        }
                    }

                    // Available Equipment
                    SettingsSection(title: "Available Equipment") {
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: AleoTheme.spacingMD) {
                            ForEach(ExerciseEquipment.allCases) { equipment in
                                EquipmentCheckbox(
                                    equipment: equipment,
                                    isSelected: selectedEquipment.contains(equipment)
                                ) {
                                    if selectedEquipment.contains(equipment) {
                                        selectedEquipment.remove(equipment)
                                    } else {
                                        selectedEquipment.insert(equipment)
                                    }
                                    saveEquipment()
                                }
                            }
                        }
                    }

                    // Plate Inventory - LB
                    SettingsSection(title: "Available Plates (LB)") {
                        AleoCard {
                            VStack(alignment: .leading, spacing: AleoTheme.spacingMD) {
                                HStack {
                                    Text("Plate Weights")
                                        .font(AleoTheme.headlineFont)
                                        .foregroundStyle(AleoTheme.textPrimary)
                                    Spacer()
                                    Button {
                                        showingAddPlateLb = true
                                    } label: {
                                        Image(systemName: "plus.circle.fill")
                                            .foregroundStyle(AleoTheme.primaryOrange)
                                            .font(.system(size: 20))
                                    }
                                }

                                FlowLayout(spacing: AleoTheme.spacingSM) {
                                    ForEach(platesLb.sorted(by: >), id: \.self) { plate in
                                        PlateChip(weight: plate, unit: "lb") {
                                            platesLb.removeAll { $0 == plate }
                                            savePlates()
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // Plate Inventory - KG
                    SettingsSection(title: "Available Plates (KG)") {
                        AleoCard {
                            VStack(alignment: .leading, spacing: AleoTheme.spacingMD) {
                                HStack {
                                    Text("Plate Weights")
                                        .font(AleoTheme.headlineFont)
                                        .foregroundStyle(AleoTheme.textPrimary)
                                    Spacer()
                                    Button {
                                        showingAddPlateKg = true
                                    } label: {
                                        Image(systemName: "plus.circle.fill")
                                            .foregroundStyle(AleoTheme.primaryOrange)
                                            .font(.system(size: 20))
                                    }
                                }

                                FlowLayout(spacing: AleoTheme.spacingSM) {
                                    ForEach(platesKg.sorted(by: >), id: \.self) { plate in
                                        PlateChip(weight: plate, unit: "kg") {
                                            platesKg.removeAll { $0 == plate }
                                            savePlates()
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // Barbell Weight
                    SettingsSection(title: "Barbell Configuration") {
                        AleoCard {
                            VStack(spacing: AleoTheme.spacingMD) {
                                Stepper(value: $barbellWeightLb, in: 15...55, step: 5) {
                                    HStack {
                                        Text("Barbell Weight (LB)")
                                            .font(AleoTheme.bodyFont)
                                            .foregroundStyle(AleoTheme.textPrimary)
                                        Spacer()
                                        Text("\(Int(barbellWeightLb)) lb")
                                            .font(AleoTheme.headlineFont)
                                            .foregroundStyle(AleoTheme.primaryOrange)
                                    }
                                }
                                .onChange(of: barbellWeightLb) { _, newValue in
                                    profile?.barbellWeightLb = newValue
                                    modelContext.saveQuietly()
                                }

                                Stepper(value: $barbellWeightKg, in: 7...25, step: 2.5) {
                                    HStack {
                                        Text("Barbell Weight (KG)")
                                            .font(AleoTheme.bodyFont)
                                            .foregroundStyle(AleoTheme.textPrimary)
                                        Spacer()
                                        Text("\(Int(barbellWeightKg)) kg")
                                            .font(AleoTheme.headlineFont)
                                            .foregroundStyle(AleoTheme.primaryOrange)
                                    }
                                }
                                .onChange(of: barbellWeightKg) { _, newValue in
                                    profile?.barbellWeightKg = newValue
                                    modelContext.saveQuietly()
                                }
                            }
                        }

                        AleoCard {
                            VStack(spacing: AleoTheme.spacingMD) {
                                Toggle(isOn: $hasCollars) {
                                    Text("Has Collars")
                                        .font(AleoTheme.bodyFont)
                                        .foregroundStyle(AleoTheme.textPrimary)
                                }
                                .tint(AleoTheme.primaryOrange)
                                .onChange(of: hasCollars) { _, newValue in
                                    profile?.hasCollars = newValue
                                    modelContext.saveQuietly()
                                }

                                if hasCollars {
                                    Stepper(value: $collarWeightLb, in: 0...10, step: 0.5) {
                                        HStack {
                                            Text("Collar Weight (LB each)")
                                                .font(AleoTheme.bodyFont)
                                                .foregroundStyle(AleoTheme.textPrimary)
                                            Spacer()
                                            Text(String(format: "%.1f lb", collarWeightLb))
                                                .font(AleoTheme.headlineFont)
                                                .foregroundStyle(AleoTheme.primaryOrange)
                                        }
                                    }
                                    .onChange(of: collarWeightLb) { _, newValue in
                                        profile?.collarWeightLb = newValue
                                        modelContext.saveQuietly()
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, AleoTheme.spacingLG)
                .padding(.vertical, AleoTheme.spacingLG)
            }
        }
        .navigationTitle("Equipment")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            loadProfile()
        }
        .alert("Add Plate Weight (LB)", isPresented: $showingAddPlateLb) {
            TextField("Weight", text: $newPlateWeight)
                .keyboardType(.decimalPad)
            Button("Cancel", role: .cancel) {
                newPlateWeight = ""
            }
            Button("Add") {
                if let weight = Double(newPlateWeight), weight > 0 {
                    platesLb.append(weight)
                    savePlates()
                }
                newPlateWeight = ""
            }
        }
        .alert("Add Plate Weight (KG)", isPresented: $showingAddPlateKg) {
            TextField("Weight", text: $newPlateWeight)
                .keyboardType(.decimalPad)
            Button("Cancel", role: .cancel) {
                newPlateWeight = ""
            }
            Button("Add") {
                if let weight = Double(newPlateWeight), weight > 0 {
                    platesKg.append(weight)
                    savePlates()
                }
                newPlateWeight = ""
            }
        }
    }

    private func loadProfile() {
        guard let profile = profile else { return }
        profileName = profile.name
        selectedEquipment = Set(profile.availableEquipment)
        platesLb = profile.availablePlatesLb
        platesKg = profile.availablePlatesKg
        barbellWeightLb = profile.barbellWeightLb
        barbellWeightKg = profile.barbellWeightKg
        hasCollars = profile.hasCollars
        collarWeightLb = profile.collarWeightLb
    }

    private func saveEquipment() {
        profile?.availableEquipment = Array(selectedEquipment)
        modelContext.saveQuietly()
    }

    private func savePlates() {
        profile?.availablePlatesLb = platesLb
        profile?.availablePlatesKg = platesKg
        modelContext.saveQuietly()
    }
}

// MARK: - Supporting Views

struct EquipmentCheckbox: View {
    let equipment: ExerciseEquipment
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: AleoTheme.spacingSM) {
                ZStack {
                    RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusMD)
                        .fill(isSelected ? AleoTheme.surfaceElevated : AleoTheme.surface)
                        .overlay(
                            RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusMD)
                                .stroke(isSelected ? AleoTheme.primaryOrange : Color.clear, lineWidth: 2)
                        )

                    VStack(spacing: AleoTheme.spacingSM) {
                        Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(isSelected ? AleoTheme.primaryOrange : AleoTheme.textTertiary)
                            .font(.system(size: 24))

                        Text(equipment.displayName)
                            .font(AleoTheme.captionFont)
                            .foregroundStyle(AleoTheme.textPrimary)
                            .multilineTextAlignment(.center)
                            .lineLimit(2)
                    }
                    .padding(AleoTheme.spacingMD)
                }
                .frame(height: 100)
            }
        }
    }
}

struct PlateChip: View {
    let weight: Double
    let unit: String
    let onRemove: () -> Void

    var body: some View {
        HStack(spacing: AleoTheme.spacingXS) {
            Text(weight.truncatingRemainder(dividingBy: 1) == 0 ? "\(Int(weight)) \(unit)" : "\(weight) \(unit)")
                .font(AleoTheme.captionFont)
                .foregroundStyle(AleoTheme.textPrimary)

            Button(action: onRemove) {
                Image(systemName: "xmark.circle.fill")
                    .foregroundStyle(AleoTheme.textTertiary)
                    .font(.system(size: 14))
            }
        }
        .padding(.horizontal, AleoTheme.spacingSM)
        .padding(.vertical, AleoTheme.spacingXS)
        .background(AleoTheme.surfaceElevated)
        .clipShape(Capsule())
    }
}

// MARK: - Flow Layout for Chips

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = arrangeSubviews(proposal: proposal, subviews: subviews)
        let height = rows.reduce(0) { $0 + $1.height } + CGFloat(max(0, rows.count - 1)) * spacing
        return CGSize(width: proposal.width ?? 0, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let rows = arrangeSubviews(proposal: proposal, subviews: subviews)
        var y = bounds.minY

        for row in rows {
            var x = bounds.minX
            for item in row.items {
                let itemSize = item.subview.sizeThatFits(.unspecified)
                item.subview.place(at: CGPoint(x: x, y: y), proposal: .unspecified)
                x += itemSize.width + spacing
            }
            y += row.height + spacing
        }
    }

    private func arrangeSubviews(proposal: ProposedViewSize, subviews: Subviews) -> [Row] {
        var rows: [Row] = []
        var currentRow = Row()
        var currentWidth: CGFloat = 0
        let maxWidth = proposal.width ?? 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentWidth + size.width > maxWidth && !currentRow.items.isEmpty {
                rows.append(currentRow)
                currentRow = Row()
                currentWidth = 0
            }
            currentRow.items.append(RowItem(subview: subview, size: size))
            currentRow.height = max(currentRow.height, size.height)
            currentWidth += size.width + spacing
        }

        if !currentRow.items.isEmpty {
            rows.append(currentRow)
        }

        return rows
    }

    struct Row {
        var items: [RowItem] = []
        var height: CGFloat = 0
    }

    struct RowItem {
        let subview: LayoutSubviews.Element
        let size: CGSize
    }
}
