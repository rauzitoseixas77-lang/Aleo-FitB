import SwiftUI

struct OnboardingStepView<Content: View>: View {
    let title: String
    let subtitle: String
    let content: Content

    init(title: String, subtitle: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.subtitle = subtitle
        self.content = content()
    }

    var body: some View {
        VStack(spacing: AleoTheme.spacingXL) {
            VStack(spacing: AleoTheme.spacingMD) {
                Text(title)
                    .font(AleoTheme.titleFont)
                    .foregroundStyle(AleoTheme.textPrimary)
                    .multilineTextAlignment(.center)

                Text(subtitle)
                    .font(AleoTheme.bodyFont)
                    .foregroundStyle(AleoTheme.textSecondary)
                    .multilineTextAlignment(.center)
            }

            content
        }
        .padding(.horizontal, AleoTheme.spacingLG)
    }
}
