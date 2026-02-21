import SwiftUI

struct AleoCard<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(AleoTheme.spacingMD)
            .background(AleoTheme.surface)
            .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusMD))
    }
}

struct AleoButton: View {
    let title: String
    let style: ButtonStyle
    let action: () -> Void

    enum ButtonStyle {
        case primary, secondary, destructive
    }

    init(_ title: String, style: ButtonStyle = .primary, action: @escaping () -> Void) {
        self.title = title
        self.style = style
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(AleoTheme.headlineFont)
                .foregroundStyle(textColor)
                .frame(maxWidth: .infinity)
                .padding(.vertical, AleoTheme.spacingMD)
                .background(backgroundColor)
                .clipShape(RoundedRectangle(cornerRadius: AleoTheme.cornerRadiusMD))
        }
    }

    private var backgroundColor: Color {
        switch style {
        case .primary: return AleoTheme.primaryOrange
        case .secondary: return AleoTheme.surfaceElevated
        case .destructive: return AleoTheme.destructive
        }
    }

    private var textColor: Color {
        switch style {
        case .primary: return .white
        case .secondary: return AleoTheme.textPrimary
        case .destructive: return .white
        }
    }
}

struct StatBadge: View {
    let label: String
    let value: String

    var body: some View {
        VStack(spacing: AleoTheme.spacingXS) {
            Text(label)
                .font(AleoTheme.captionFont)
                .foregroundStyle(AleoTheme.textTertiary)
                .textCase(.uppercase)
            Text(value)
                .font(AleoTheme.statFont)
                .foregroundStyle(AleoTheme.textPrimary)
        }
    }
}

struct MuscleChip: View {
    let name: String
    let percentage: Int?
    let color: Color

    init(name: String, percentage: Int? = nil, color: Color = AleoTheme.primaryOrange) {
        self.name = name
        self.percentage = percentage
        self.color = color
    }

    var body: some View {
        HStack(spacing: AleoTheme.spacingXS) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            Text(name)
                .font(AleoTheme.captionFont)
                .foregroundStyle(AleoTheme.textPrimary)
            if let percentage {
                Text("\(percentage)%")
                    .font(AleoTheme.captionFont)
                    .foregroundStyle(AleoTheme.textSecondary)
            }
        }
        .padding(.horizontal, AleoTheme.spacingSM)
        .padding(.vertical, AleoTheme.spacingXS)
        .background(AleoTheme.surfaceElevated)
        .clipShape(Capsule())
    }
}

struct DismissableBanner: View {
    let title: String
    let message: String
    let actionTitle: String?
    let onAction: (() -> Void)?
    let onDismiss: () -> Void

    var body: some View {
        AleoCard {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: AleoTheme.spacingSM) {
                    Text(title)
                        .font(AleoTheme.headlineFont)
                        .foregroundStyle(AleoTheme.textPrimary)
                    Text(message)
                        .font(AleoTheme.bodyFont)
                        .foregroundStyle(AleoTheme.textSecondary)
                    if let actionTitle, let onAction {
                        Button(actionTitle, action: onAction)
                            .font(AleoTheme.subheadlineFont)
                            .foregroundStyle(AleoTheme.primaryOrange)
                    }
                }
                Spacer()
                Button(action: onDismiss) {
                    Image(systemName: "xmark")
                        .foregroundStyle(AleoTheme.textTertiary)
                }
            }
        }
    }
}

struct FilterChip: View {
    let label: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(AleoTheme.captionFont)
                .foregroundStyle(isSelected ? .white : AleoTheme.textSecondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? AleoTheme.primaryOrange : AleoTheme.surfaceElevated)
                .clipShape(Capsule())
        }
    }
}
