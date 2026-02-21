import SwiftUI
import SwiftData

struct BodyHomeView: View {
    @Environment(AppContainer.self) private var container
    @State private var selectedTab: BodyTab = .recovery

    enum BodyTab: String, CaseIterable {
        case recovery = "Recovery"
        case results = "Results"
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Segmented control
                segmentedControl
                    .padding(.horizontal, AleoTheme.spacingMD)
                    .padding(.top, AleoTheme.spacingSM)

                // Content
                TabView(selection: $selectedTab) {
                    RecoveryView(
                        viewModel: RecoveryViewModel(
                            modelContext: container.modelContainer.mainContext,
                            recoveryCalculator: container.recoveryCalculator
                        )
                    )
                    .tag(BodyTab.recovery)

                    ResultsView(
                        viewModel: ResultsViewModel(
                            modelContext: container.modelContainer.mainContext
                        )
                    )
                    .tag(BodyTab.results)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            }
            .background(AleoTheme.background)
            .navigationTitle("Body")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private var segmentedControl: some View {
        HStack(spacing: 0) {
            ForEach(BodyTab.allCases, id: \.self) { tab in
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedTab = tab
                    }
                } label: {
                    Text(tab.rawValue)
                        .font(AleoTheme.subheadlineFont)
                        .foregroundStyle(selectedTab == tab ? AleoTheme.textPrimary : AleoTheme.textSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, AleoTheme.spacingSM)
                        .background(
                            selectedTab == tab ?
                            AleoTheme.surfaceElevated :
                            AleoTheme.surface
                        )
                }
            }
        }
        .background(AleoTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusMD))
    }
}
