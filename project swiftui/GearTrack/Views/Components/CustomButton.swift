import SwiftUI

/// Visual style variants for GearTrack primary and secondary action buttons.
enum CustomButtonStyle {
    case primary
    case navy
    case accent
    case secondary
    case destructive
}

/// Reusable rounded action button matching the GearTrack design system.
struct CustomButton: View {
    let title: String
    var icon: String? = nil
    var style: CustomButtonStyle = .primary
    var isLoading: Bool = false
    var isDisabled: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if isLoading {
                    ProgressView()
                        .tint(foregroundColor)
                } else if let icon {
                    Image(systemName: icon)
                        .font(.subheadline.weight(.semibold))
                }
                Text(title)
                    .font(.subheadline.weight(.semibold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .padding(.horizontal, 16)
            .foregroundStyle(foregroundColor)
            .background(backgroundColor)
            .clipShape(RoundedRectangle(cornerRadius: AppConstants.Layout.controlCornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppConstants.Layout.controlCornerRadius, style: .continuous)
                    .stroke(borderColor, lineWidth: style == .secondary ? 1 : 0)
            )
        }
        .buttonStyle(.plain)
        .disabled(isDisabled || isLoading)
        .opacity((isDisabled || isLoading) ? 0.6 : 1.0)
    }

    private var backgroundColor: Color {
        switch style {
        case .primary: return AppColors.electricBlue
        case .navy: return AppColors.primaryNavy
        case .accent: return AppColors.limeGreen
        case .secondary: return AppColors.cardBackground
        case .destructive: return AppColors.statusRepair
        }
    }

    private var foregroundColor: Color {
        switch style {
        case .accent: return AppColors.primaryNavy
        case .secondary: return AppColors.primaryNavy
        case .primary, .navy, .destructive: return .white
        }
    }

    private var borderColor: Color {
        style == .secondary ? AppColors.divider : .clear
    }
}
