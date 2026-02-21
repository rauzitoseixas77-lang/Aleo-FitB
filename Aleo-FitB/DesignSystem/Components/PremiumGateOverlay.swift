import SwiftUI

/// A paywall overlay that covers premium-only content for free-tier users.
/// Wrap any premium-gated view with this modifier.
struct PremiumGateOverlay: ViewModifier {
    let isPremium: Bool
    let featureName: String

    func body(content: Content) -> some View {
        if isPremium {
            content
        } else {
            content
                .blur(radius: 6)
                .allowsHitTesting(false)
                .overlay {
                    VStack(spacing: AleoTheme.spacingMD) {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 36))
                            .foregroundStyle(AleoTheme.primaryOrange)

                        Text("\(featureName) is a Premium feature")
                            .font(AleoTheme.headlineFont)
                            .foregroundStyle(AleoTheme.textPrimary)
                            .multilineTextAlignment(.center)

                        NavigationLink(destination: SubscriptionView()) {
                            Text("Upgrade to Premium")
                                .font(AleoTheme.bodyFont.weight(.semibold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, AleoTheme.spacingLG)
                                .padding(.vertical, AleoTheme.spacingMD)
                                .background(AleoTheme.primaryOrange)
                                .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusMD))
                        }
                    }
                    .padding(AleoTheme.spacingXL)
                }
        }
    }
}

extension View {
    func premiumGate(isPremium: Bool, featureName: String) -> some View {
        modifier(PremiumGateOverlay(isPremium: isPremium, featureName: featureName))
    }
}
