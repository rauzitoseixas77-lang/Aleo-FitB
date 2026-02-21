import SwiftUI

/// Reusable toggle card for settings screens.
/// Replaces the copy-pasted pattern of AleoCard + HStack + icon + labels + Toggle.
struct SettingsToggleCard: View {
    let icon: String
    let title: String
    let subtitle: String
    @Binding var isOn: Bool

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

                Toggle("", isOn: $isOn)
                    .labelsHidden()
                    .tint(AleoTheme.primaryOrange)
            }
        }
    }
}

/// Reusable picker card for settings screens.
/// Replaces the copy-pasted pattern of AleoCard + HStack + icon + labels + Picker.
struct SettingsPickerCard<T: Hashable>: View {
    let icon: String
    let title: String
    let subtitle: String
    @Binding var selection: T
    let options: [T]
    let displayName: (T) -> String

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

                Picker("", selection: $selection) {
                    ForEach(options, id: \.self) { option in
                        Text(displayName(option)).tag(option)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 100)
            }
        }
    }
}

/// Static info row for settings (e.g., version display).
struct SettingsInfoCard: View {
    let icon: String
    let title: String
    let value: String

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
                    Text(value)
                        .font(AleoTheme.captionFont)
                        .foregroundStyle(AleoTheme.textSecondary)
                }

                Spacer()
            }
        }
    }
}
