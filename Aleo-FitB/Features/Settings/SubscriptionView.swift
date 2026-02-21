import SwiftUI
import StoreKit

struct SubscriptionView: View {
    @Environment(\.appContainer) private var appContainer
    @Environment(\.openURL) private var openURL
    @State private var showingError = false
    @State private var errorMessage = ""

    private var subscription: SubscriptionManager? {
        appContainer?.subscriptionManager
    }

    var body: some View {
        ZStack {
            AleoTheme.background
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: AleoTheme.spacingXL) {
                    // Header
                    VStack(spacing: AleoTheme.spacingSM) {
                        Image(systemName: "star.circle.fill")
                            .font(.system(size: 60))
                            .foregroundStyle(AleoTheme.primaryOrange)

                        Text("Aleo Premium")
                            .font(AleoTheme.titleFont)
                            .foregroundStyle(AleoTheme.textPrimary)

                        Text("Unlock the full potential of your training")
                            .font(AleoTheme.bodyFont)
                            .foregroundStyle(AleoTheme.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, AleoTheme.spacingXL)

                    // Product Cards (loaded from App Store)
                    if let subscription {
                        VStack(spacing: AleoTheme.spacingMD) {
                            PlanComparisonCard(
                                title: "Full Access",
                                price: "Free",
                                period: "",
                                features: [
                                    "Unlimited workouts",
                                    "Advanced analytics & insights",
                                    "Recovery heatmap",
                                    "Exercise library access",
                                    "Custom workout templates"
                                ],
                                isCurrentPlan: true,
                                isPremium: false
                            )
                        }
                    }

                    // Features Detail
                    VStack(alignment: .leading, spacing: AleoTheme.spacingLG) {
                        Text("Premium Features")
                            .font(AleoTheme.headlineFont)
                            .foregroundStyle(AleoTheme.textPrimary)
                            .padding(.horizontal, AleoTheme.spacingLG)

                        VStack(spacing: AleoTheme.spacingMD) {
                            PremiumFeatureRow(
                                icon: "chart.line.uptrend.xyaxis",
                                title: "Advanced Analytics",
                                description: "Track volume, intensity, and progressive overload over time"
                            )

                            PremiumFeatureRow(
                                icon: "flame.fill",
                                title: "Recovery Heatmap",
                                description: "Visual muscle fatigue tracking to optimize training split"
                            )

                            PremiumFeatureRow(
                                icon: "doc.text.fill",
                                title: "Weekly Reports",
                                description: "Comprehensive training summaries delivered every week"
                            )

                            PremiumFeatureRow(
                                icon: "infinity",
                                title: "Unlimited Workouts",
                                description: "Train as often as you want without restrictions"
                            )
                        }
                    }

                    // Restore Purchases
                    if subscription?.isPremium != true {
                        Button {
                            restorePurchases()
                        } label: {
                            Text("Restore Purchases")
                                .font(AleoTheme.bodyFont)
                                .foregroundStyle(AleoTheme.textSecondary)
                                .underline()
                        }
                    }

                    // Terms & Privacy
                    HStack(spacing: AleoTheme.spacingLG) {
                        if let termsURL = URL(string: "https://ironforge.app/terms") {
                            Button("Terms of Service") {
                                openURL(termsURL)
                            }
                            .font(AleoTheme.captionFont)
                            .foregroundStyle(AleoTheme.textTertiary)
                        }

                        if let privacyURL = URL(string: "https://ironforge.app/privacy") {
                            Button("Privacy Policy") {
                                openURL(privacyURL)
                            }
                            .font(AleoTheme.captionFont)
                            .foregroundStyle(AleoTheme.textTertiary)
                        }
                    }
                    .padding(.bottom, AleoTheme.spacingXL)
                }
            }
        }
        .navigationTitle("Subscription")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await subscription?.loadProducts()
        }
        .alert("Error", isPresented: $showingError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
        .overlay {
            if subscription?.isLoading == true {
                ZStack {
                    Color.black.opacity(0.3)
                        .ignoresSafeArea()

                    ProgressView()
                        .tint(AleoTheme.primaryOrange)
                        .scaleEffect(1.5)
                }
            }
        }
    }

    private var premiumFeatures: [String] {
        [
            "Unlimited workouts",
            "Advanced analytics & insights",
            "Recovery heatmap",
            "Weekly progress reports",
            "Volume & intensity tracking",
            "Custom workout templates",
            "Priority support",
            "Ad-free experience"
        ]
    }

    private func purchaseProduct(_ product: Product) {
        Task {
            do {
                try await subscription?.purchase(product)
            } catch let subError as SubscriptionError where subError == .userCancelled {
                // User cancelled — no error needed
            } catch {
                errorMessage = error.localizedDescription
                showingError = true
            }
        }
    }

    private func restorePurchases() {
        Task {
            do {
                try await subscription?.restorePurchases()
            } catch {
                errorMessage = error.localizedDescription
                showingError = true
            }
        }
    }
}

// MARK: - Supporting Views

struct PlanComparisonCard: View {
    let title: String
    let price: String
    let period: String
    let features: [String]
    let isCurrentPlan: Bool
    let isPremium: Bool
    var onSubscribe: (() -> Void)? = nil

    var body: some View {
        AleoCard {
            VStack(alignment: .leading, spacing: AleoTheme.spacingLG) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: AleoTheme.spacingXS) {
                        Text(title)
                            .font(AleoTheme.headlineFont)
                            .foregroundStyle(AleoTheme.textPrimary)

                        HStack(alignment: .firstTextBaseline, spacing: 2) {
                            Text(price)
                                .font(.system(size: 32, weight: .bold, design: .rounded))
                                .foregroundStyle(isPremium ? AleoTheme.primaryOrange : AleoTheme.textPrimary)
                            Text(period)
                                .font(AleoTheme.bodyFont)
                                .foregroundStyle(AleoTheme.textSecondary)
                        }
                    }

                    Spacer()

                    if isCurrentPlan {
                        Text("Current")
                            .font(AleoTheme.captionFont)
                            .foregroundStyle(.white)
                            .padding(.horizontal, AleoTheme.spacingSM)
                            .padding(.vertical, AleoTheme.spacingXS)
                            .background(AleoTheme.success)
                            .clipShape(Capsule())
                    }
                }

                Divider()
                    .background(AleoTheme.surfaceElevated)

                // Features
                VStack(alignment: .leading, spacing: AleoTheme.spacingSM) {
                    ForEach(features, id: \.self) { feature in
                        HStack(spacing: AleoTheme.spacingSM) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(isPremium ? AleoTheme.primaryOrange : AleoTheme.success)
                                .font(.system(size: 16))

                            Text(feature)
                                .font(AleoTheme.bodyFont)
                                .foregroundStyle(AleoTheme.textPrimary)
                        }
                    }
                }

                // Subscribe Button
                if isPremium && !isCurrentPlan, let onSubscribe = onSubscribe {
                    AleoButton("Subscribe Now", style: .primary, action: onSubscribe)
                        .padding(.top, AleoTheme.spacingSM)
                }
            }
        }
        .overlay(
            RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusMD)
                .stroke(isPremium ? AleoTheme.primaryOrange : Color.clear, lineWidth: 2)
        )
        .padding(.horizontal, AleoTheme.spacingLG)
    }
}

struct PremiumFeatureRow: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        AleoCard {
            HStack(spacing: AleoTheme.spacingMD) {
                Image(systemName: icon)
                    .foregroundStyle(AleoTheme.primaryOrange)
                    .font(.system(size: 24))
                    .frame(width: 32)

                VStack(alignment: .leading, spacing: AleoTheme.spacingXS) {
                    Text(title)
                        .font(AleoTheme.headlineFont)
                        .foregroundStyle(AleoTheme.textPrimary)

                    Text(description)
                        .font(AleoTheme.captionFont)
                        .foregroundStyle(AleoTheme.textSecondary)
                }

                Spacer()
            }
        }
        .padding(.horizontal, AleoTheme.spacingLG)
    }
}
