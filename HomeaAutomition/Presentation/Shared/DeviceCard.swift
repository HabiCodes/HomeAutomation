// DeviceCard.swift
// HomeConnect – Premium Home Automation
//
// Primary reusable device card component.
// All styling uses the Design System (AppColors, AppSpacing, etc.).

import SwiftUI

// MARK: - Supporting Types (shared across the app)
enum DeviceStatus: String {
    case online = "Online"
    case offline = "Offline"
    case connecting = "Connecting"
    case updating = "Updating"
    case error = "Error"

    var icon: String {
        switch self {
        case .online: return AppIcons.online
        case .offline: return AppIcons.offline
        case .connecting: return AppIcons.connecting
        case .updating: return AppIcons.updating
        case .error: return AppIcons.error
        }
    }

    var color: Color {
        switch self {
        case .online: return AppColors.success
        case .offline: return AppColors.secondaryText
        case .connecting: return AppColors.warning
        case .updating: return AppColors.accent
        case .error: return AppColors.error
        }
    }
}

enum SignalStrength: String {
    case excellent, good, fair, poor

    func toBLEDeviceSignalStrength() -> BLEDevice.SignalStrength {
        switch self {
        case .excellent: return .excellent
        case .good: return .good
        case .fair: return .fair
        case .poor: return .poor
        }
    }
}

// MARK: - Reusable Subcomponents
struct StatusBadge: View {
    let status: DeviceStatus

    var body: some View {
        HStack(spacing: AppSpacing.xxs) {
            Image(systemName: status.icon)
                .font(.system(size: 10))
            Text(status.rawValue)
                .font(AppTypography.statusBadge)
        }
        .padding(.horizontal, AppSpacing.xxs)
        .padding(.vertical, AppSpacing.xxxs)
        .background(status.color.opacity(0.15))
        .foregroundColor(status.color)
        .cornerRadius(AppRadius.badge)
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.badge)
                .stroke(status.color.opacity(0.2), lineWidth: 0.5)
        )
    }
}

// MARK: - Button Style (shared)
struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.92 : 1.0)
            .animation(AppAnimations.buttonPress, value: configuration.isPressed)
    }
}

// MARK: - Device Card Configuration
struct DeviceCardConfiguration {
    let id: UUID
    let name: String
    let room: String
    let deviceType: DeviceType
    let status: DeviceStatus
    let batteryLevel: Int?
    let signalStrength: SignalStrength?
    let firmware: String?
    let lastUpdated: Date?
    let isFavorite: Bool
    let isPowerOn: Bool
    let primaryActionTitle: String
    let primaryActionIsDestructive: Bool
}

enum DeviceType: String {
    case light = "Light"
    case `switch` = "Switch"
    case lock = "Lock"
    case thermostat = "Thermostat"
    case sensor = "Sensor"
    case camera = "Camera"
    case unknown = "Unknown"

    var icon: String {
        switch self {
        case .light:      return AppIcons.light
        case .switch:     return AppIcons.switch
        case .lock:       return AppIcons.lock
        case .thermostat: return AppIcons.thermostat
        case .sensor:     return AppIcons.sensor
        case .camera:     return AppIcons.camera
        case .unknown:    return AppIcons.unknown
        }
    }

    var accentColor: Color {
        switch self {
        case .light:      return .yellow
        case .switch:     return .purple
        case .lock:       return .blue
        case .thermostat: return .orange
        case .sensor:     return .green
        case .camera:     return .pink
        case .unknown:    return AppColors.secondaryText
        }
    }
}

// MARK: - Device Card View
struct DeviceCard: View {
    let configuration: DeviceCardConfiguration
    let onPrimaryAction: () -> Void
    let onFavoriteTapped: (() -> Void)?
    let onTap: () -> Void

    @State private var isPressed = false

    var body: some View {
        Button(action: onTap) {
            cardContent
                .background(AppColors.card)
                .clipShape(RoundedRectangle(cornerRadius: AppRadius.card))
                .overlay(
                    RoundedRectangle(cornerRadius: AppRadius.card)
                        .stroke(AppColors.borderLight, lineWidth: 1)
                )
                .shadow(AppShadows.card)
                .scaleEffect(isPressed ? 0.98 : 1.0)
                .animation(AppAnimations.cardPress, value: isPressed)
                .onLongPressGesture(minimumDuration: 0.1, pressing: { pressing in
                    isPressed = pressing
                }, perform: {})
        }
        .buttonStyle(PlainButtonStyle())
    }

    // MARK: - Card Content
    @ViewBuilder
    private var cardContent: some View {
        HStack(alignment: .top, spacing: AppSpacing.sm) {
            iconView
            mainInfoView
            Spacer(minLength: AppSpacing.xs)
            primaryActionButton
        }
        .padding(AppSpacing.cardPadding)
    }

    // MARK: - Subviews
    private var iconView: some View {
        ZStack(alignment: .bottomTrailing) {
            RoundedRectangle(cornerRadius: AppRadius.small)
                .fill(configuration.deviceType.accentColor.opacity(0.15))
                .frame(width: 44, height: 44)

            Image(systemName: configuration.deviceType.icon)
                .font(.title3)
                .foregroundColor(configuration.deviceType.accentColor)

            if configuration.deviceType == .light || configuration.deviceType == .switch {
                Circle()
                    .fill(configuration.isPowerOn ? AppColors.success : AppColors.secondaryText)
                    .frame(width: 10, height: 10)
                    .offset(x: 4, y: 4)
            }
        }
    }

    private var mainInfoView: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xxs) {
            headerView
            metadataView
            statusView
        }
    }

    private var headerView: some View {
        HStack(alignment: .firstTextBaseline, spacing: AppSpacing.xxs) {
            Text(configuration.name)
                .font(AppTypography.cardTitle)
                .foregroundColor(AppColors.primaryText)
                .lineLimit(1)

            if configuration.isFavorite {
                Image(systemName: AppIcons.favorite)
                    .font(.caption)
                    .foregroundColor(.yellow)
                    .onTapGesture {
                        onFavoriteTapped?()
                    }
            }

            Spacer()
        }
    }

    // MARK: - Refactored Metadata View (broken into smaller pieces)
    private var metadataView: some View {
        HStack(spacing: AppSpacing.xs) {
            roomLabel
            batteryView
            signalView
            firmwareView
            Spacer()
            timestampView
        }
    }

    private var roomLabel: some View {
        Text(configuration.room)
            .font(AppTypography.caption)
            .foregroundColor(AppColors.secondaryText)
    }

    @ViewBuilder
    private var batteryView: some View {
        if let battery = configuration.batteryLevel {
            Text("•")
                .foregroundColor(AppColors.secondaryText)
            HStack(spacing: 2) {
                Image(systemName: batteryIcon(battery))
                    .font(.system(size: 10))
                    .foregroundColor(batteryColor(battery))
                Text("\(battery)%")
                    .font(AppTypography.caption2)
                    .foregroundColor(AppColors.secondaryText)
            }
        }
    }

    @ViewBuilder
    private var signalView: some View {
        if let signal = configuration.signalStrength {
            Text("•")
                .foregroundColor(AppColors.secondaryText)
            HStack(spacing: 2) {
                // Uses the existing SignalBarsView from the project (assumed available)
                SignalBarsView(strength: signal.toBLEDeviceSignalStrength())
                Text(signal.rawValue.capitalized)
                    .font(AppTypography.caption2)
                    .foregroundColor(AppColors.secondaryText)
            }
        }
    }

    @ViewBuilder
    private var firmwareView: some View {
        if let firmware = configuration.firmware {
            Text("•")
                .foregroundColor(AppColors.secondaryText)
            HStack(spacing: 2) {
                Image(systemName: "cpu")
                    .font(.system(size: 9))
                Text(firmware)
                    .font(AppTypography.caption2)
                    .foregroundColor(AppColors.secondaryText)
            }
        }
    }

    @ViewBuilder
    private var timestampView: some View {
        if let updated = configuration.lastUpdated {
            HStack(spacing: 2) {
                Image(systemName: AppIcons.clock)
                    .font(.system(size: 9))
                Text(updated, style: .relative)
                    .font(AppTypography.caption2)
                    .foregroundColor(AppColors.secondaryText)
            }
        }
    }

    private var statusView: some View {
        StatusBadge(status: configuration.status)
    }

    private var primaryActionButton: some View {
        Button(action: onPrimaryAction) {
            Text(configuration.primaryActionTitle)
                .font(AppTypography.button)
                .padding(.horizontal, AppSpacing.sm)
                .padding(.vertical, AppSpacing.xxs)
                .background(
                    configuration.primaryActionIsDestructive
                        ? AppColors.error.opacity(0.12)
                        : AppColors.accent.opacity(0.12)
                )
                .foregroundColor(
                    configuration.primaryActionIsDestructive
                        ? AppColors.error
                        : AppColors.accent
                )
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .stroke(
                            configuration.primaryActionIsDestructive
                                ? AppColors.error.opacity(0.2)
                                : AppColors.accent.opacity(0.2),
                            lineWidth: 1
                        )
                )
        }
        .buttonStyle(ScaleButtonStyle())
    }

    // MARK: - Helpers
    private func batteryIcon(_ level: Int) -> String {
        switch level {
        case 0...20: return "battery.0"
        case 21...40: return "battery.25"
        case 41...60: return "battery.50"
        case 61...80: return "battery.75"
        default: return "battery.100"
        }
    }

    private func batteryColor(_ level: Int) -> Color {
        switch level {
        case 0...20: return AppColors.error
        case 21...40: return AppColors.warning
        default: return AppColors.success
        }
    }
}

// MARK: - Preview
#Preview {
    let config = DeviceCardConfiguration(
        id: UUID(),
        name: "Living Room Light",
        room: "Living Room",
        deviceType: .light,
        status: .online,
        batteryLevel: 92,
        signalStrength: .excellent,
        firmware: "1.2.1",
        lastUpdated: Date(),
        isFavorite: true,
        isPowerOn: true,
        primaryActionTitle: "Turn Off",
        primaryActionIsDestructive: false
    )
    DeviceCard(
        configuration: config,
        onPrimaryAction: {},
        onFavoriteTapped: {},
        onTap: {}
    )
    .padding()
    .background(AppColors.background)
    .previewLayout(.sizeThatFits)
}
