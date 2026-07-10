//
//  DashboardView.swift
//  HomeaAutomition
//
//  Created by Habishek on 07/05/26.
//  Production-quality home automation dashboard.
//

import SwiftUI
import CoreBluetooth

// MARK: - Dashboard Main View
struct DashboardView: View {
    @ObservedObject private var bleManager = BLEManager.shared
    @State private var lights: [SmartDevice] = [
        SmartDevice(name: "Living Room", room: "Living Room", type: .light, isOn: true, value: 75, isFavorite: true),
        SmartDevice(name: "Bedroom", room: "Bedroom", type: .light, isOn: false, value: 0, isFavorite: false),
        SmartDevice(name: "Kitchen", room: "Kitchen", type: .light, isOn: true, value: 100, isFavorite: false),
        SmartDevice(name: "Study", room: "Study", type: .light, isOn: true, value: 40, isFavorite: true),
    ]
    @State private var thermostat = ThermostatDevice(
        currentTemp: 22.5,
        targetTemp: 22.0,
        mode: .auto,
        isActive: true
    )
    @State private var lockStatus: LockStatus = .locked

    private var onlineDevices: Int { lights.filter { $0.isOn }.count }
    private var offlineDevices: Int { lights.filter { !$0.isOn }.count }
    private var totalDevices: Int { lights.count }

    var body: some View {
        NavigationStack {
            ZStack {
                AppColors.background.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: AppSpacing.lg) {
                        // Header
                        DashboardHeader(
                            userName: "My Home",
                            deviceCount: totalDevices,
                            onlineCount: onlineDevices,
                            offlineCount: offlineDevices,
                            lastSync: Date()
                        )
                        .padding(.top, AppLayout.screenVertical)

                        // Quick Stats
                        quickStatsGrid
                            .padding(.vertical, AppSpacing.xxs)

                        // Lights
                        SectionHeader(title: "Lights", icon: AppIcons.light, accent: .yellow)
                            .padding(.top, AppSpacing.xs)

                        lightsGridView
                            .padding(.top, AppSpacing.xxs)

                        // Climate
                        SectionHeader(title: "Climate", icon: AppIcons.thermostat, accent: .orange)
                            .padding(.top, AppSpacing.sm)

                        ClimateCard(thermostat: $thermostat)
                            .padding(.top, AppSpacing.xxs)

                        // Security
                        SectionHeader(title: "Security", icon: AppIcons.lock, accent: .blue)
                            .padding(.top, AppSpacing.sm)

                        SecurityCard(lockStatus: $lockStatus)
                            .padding(.top, AppSpacing.xxs)

                        Spacer(minLength: AppSpacing.lg)
                    }
                    .padding(.horizontal, AppLayout.screenHorizontal)
                    .padding(.bottom, AppLayout.screenVertical)
                }
            }
            .navigationBarHidden(true)
        }
    }

    // MARK: - Quick Stats
    private var quickStatsGrid: some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(), spacing: AppSpacing.xs), count: 4),
            spacing: AppSpacing.xs
        ) {
            StatCard(
                value: "\(onlineDevices)",
                label: "Online",
                icon: AppIcons.online,
                color: AppColors.success
            )
            StatCard(
                value: "\(offlineDevices)",
                label: "Offline",
                icon: AppIcons.offline,
                color: AppColors.secondaryText
            )
            StatCard(
                value: "\(Int.random(in: 2...8))",
                label: "Scenes",
                icon: "square.stack.3d.up.fill",
                color: AppColors.accent
            )
            StatCard(
                value: "\(Int(thermostat.currentTemp))°",
                label: "Indoor",
                icon: AppIcons.temperature,
                color: .orange
            )
        }
    }

    // MARK: - Lights Grid
    private var lightsGridView: some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(), spacing: AppSpacing.sm), count: 2),
            spacing: AppSpacing.sm
        ) {
            ForEach($lights) { $device in
                LightCard(device: $device)
            }
        }
    }
}

// MARK: - Models (unchanged)
struct SmartDevice: Identifiable {
    let id = UUID()
    var name: String
    var room: String
    var type: BLEDevice.DeviceType
    var isOn: Bool
    var value: Double
    var isFavorite: Bool = false
    var lastUpdated: Date = Date()
}

struct ThermostatDevice {
    var currentTemp: Double
    var targetTemp: Double
    var mode: ClimateMode
    var isActive: Bool
    var lastUpdated: Date = Date()

    enum ClimateMode: String, CaseIterable {
        case auto = "Auto"
        case cool = "Cool"
        case heat = "Heat"
        case off = "Off"
    }
}

enum LockStatus {
    case locked, unlocking, unlocked

    mutating func toggle() {
        switch self {
        case .locked: self = .unlocking
        case .unlocking: self = .locked
        case .unlocked: self = .locked
        }
    }
}

// MARK: - Dashboard Header (refined spacing)
struct DashboardHeader: View {
    let userName: String
    let deviceCount: Int
    let onlineCount: Int
    let offlineCount: Int
    let lastSync: Date

    private var timeOfDay: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 { return "Morning" }
        else if hour < 17 { return "Afternoon" }
        else { return "Evening" }
    }

    var body: some View {
        HStack(alignment: .top, spacing: AppSpacing.sm) {
            VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                Text("Good \(timeOfDay)!")
                    .font(AppTypography.subheadline)
                    .foregroundColor(AppColors.secondaryText)

                Text(userName)
                    .font(AppTypography.display)
                    .foregroundColor(AppColors.primaryText)

                HStack(spacing: AppSpacing.xs) {
                    Label("\(deviceCount) devices", systemImage: "homekit")
                        .font(AppTypography.caption)
                    Text("·")
                        .foregroundColor(AppColors.secondaryText)
                    Label("\(onlineCount) online", systemImage: AppIcons.online)
                        .font(AppTypography.caption)
                        .foregroundColor(AppColors.success)
                    if offlineCount > 0 {
                        Text("·")
                            .foregroundColor(AppColors.secondaryText)
                        Label("\(offlineCount) offline", systemImage: AppIcons.offline)
                            .font(AppTypography.caption)
                            .foregroundColor(AppColors.secondaryText)
                    }
                }
                .foregroundColor(AppColors.secondaryText)

                HStack(spacing: AppSpacing.xxs) {
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.system(size: 10))
                    Text("Last sync: \(lastSync, style: .relative) ago")
                        .font(AppTypography.caption2)
                        .foregroundColor(AppColors.secondaryText.opacity(0.7))
                }
            }

            Spacer()

            ZStack {
                Circle()
                    .fill(AppColors.secondaryBackground)
                    .frame(width: 48, height: 48)
                Image(systemName: "house.fill")
                    .font(.title2)
                    .foregroundColor(AppColors.accent)
            }
        }
        .padding(AppSpacing.sm)
        .background(AppColors.card)
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.medium))
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.medium)
                .stroke(AppColors.borderLight, lineWidth: 0.5)
        )
        .shadow(AppShadows.card)
    }
}

// MARK: - Stat Card (balanced)
struct StatCard: View {
    let value: String
    let label: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: AppSpacing.xxs) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)

            Text(value)
                .font(AppTypography.metricValue)
                .foregroundColor(AppColors.primaryText)

            Text(label)
                .font(AppTypography.metricLabel)
                .foregroundColor(AppColors.secondaryText)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppSpacing.xs)
        .padding(.horizontal, AppSpacing.xxs)
        .background(AppColors.card)
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.small))
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.small)
                .stroke(AppColors.borderLight, lineWidth: 0.5)
        )
    }
}

// MARK: - Section Header (consistent)
struct SectionHeader: View {
    let title: String
    let icon: String
    let accent: Color

    var body: some View {
        HStack(spacing: AppSpacing.xxs) {
            Image(systemName: icon)
                .foregroundColor(accent)
            Text(title)
                .font(AppTypography.sectionHeader)
                .foregroundColor(AppColors.primaryText)
            Spacer()
        }
        .padding(.horizontal, AppSpacing.xxs)
    }
}

// MARK: - Light Card (refined internal spacing)
struct LightCard: View {
    @Binding var device: SmartDevice

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xxs) {
            HStack(spacing: AppSpacing.xxs) {
                Image(systemName: device.type.icon)
                    .font(.title3)
                    .foregroundColor(device.isOn ? .yellow : AppColors.secondaryText)

                if device.isFavorite {
                    Image(systemName: AppIcons.favorite)
                        .font(.system(size: 10))
                        .foregroundColor(.yellow)
                }

                Spacer()

                Button {
                    withAnimation(AppAnimations.deviceToggle) {
                        device.isOn.toggle()
                        AppHaptics.deviceToggle()
                        if device.isOn && device.value == 0 {
                            device.value = 50
                        }
                    }
                } label: {
                    ZStack {
                        Circle()
                            .fill(device.isOn ? Color.yellow.opacity(0.2) : AppColors.secondaryBackground)
                            .frame(width: 34, height: 34)
                        Image(systemName: device.isOn ? AppIcons.powerOn : AppIcons.powerOff)
                            .font(.title3)
                            .foregroundColor(device.isOn ? .yellow : AppColors.secondaryText)
                    }
                }
                .buttonStyle(ScaleButtonStyle())
            }

            VStack(alignment: .leading, spacing: AppSpacing.xxxs) {
                Text(device.room)
                    .font(AppTypography.caption)
                    .foregroundColor(AppColors.secondaryText)
                    .lineLimit(1)
                Text(device.name)
                    .font(AppTypography.cardTitle)
                    .foregroundColor(AppColors.primaryText)
                    .lineLimit(1)
            }

            HStack {
                StatusBadge(status: device.isOn ? .online : .offline)
                Spacer()
                if device.isOn {
                    Text("\(Int(device.value))%")
                        .font(AppTypography.caption2)
                        .foregroundColor(.yellow)
                }
            }
            .padding(.top, AppSpacing.xxxs)

            if device.isOn {
                Slider(value: $device.value, in: 0...100, step: 1)
                    .tint(.yellow)
                    .padding(.top, AppSpacing.xxxs)
                    .onChange(of: device.value) { _, _ in
                        AppHaptics.lightImpact()
                    }
            } else {
                Text("Unavailable")
                    .font(AppTypography.caption)
                    .foregroundColor(AppColors.secondaryText)
                    .padding(.top, AppSpacing.xxxs)
            }
        }
        .padding(AppSpacing.sm)
        .background(
            device.isOn
            ? Color.yellow.opacity(0.08)
            : AppColors.card
        )
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.medium))
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.medium)
                .stroke(
                    device.isOn ? Color.yellow.opacity(0.3) : AppColors.borderLight,
                    lineWidth: 1
                )
        )
        .shadow(AppShadows.card)
    }
}

// MARK: - Climate Card (tightened, balanced)
struct ClimateCard: View {
    @Binding var thermostat: ThermostatDevice

    var body: some View {
        VStack(spacing: AppSpacing.xs) {
            HStack {
                VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                    Text("Living Room")
                        .font(AppTypography.headline)
                        .foregroundColor(AppColors.primaryText)
                    Text(thermostat.mode.rawValue)
                        .font(AppTypography.caption)
                        .foregroundColor(AppColors.secondaryText)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: AppSpacing.xxs) {
                    Text("\(Int(thermostat.currentTemp))°")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundColor(.orange)
                    Text("Target: \(Int(thermostat.targetTemp))°")
                        .font(AppTypography.caption2)
                        .foregroundColor(AppColors.secondaryText)
                }
            }

            HStack(spacing: AppSpacing.xxs) {
                ForEach(ThermostatDevice.ClimateMode.allCases, id: \.self) { mode in
                    Button {
                        withAnimation(AppAnimations.spring()) {
                            thermostat.mode = mode
                            AppHaptics.selection()
                        }
                    } label: {
                        Text(mode.rawValue)
                            .font(AppTypography.caption)
                            .fontWeight(thermostat.mode == mode ? .bold : .regular)
                            .padding(.horizontal, AppSpacing.sm)
                            .padding(.vertical, AppSpacing.xxs)
                            .background(
                                thermostat.mode == mode
                                ? Color.orange.opacity(0.2)
                                : AppColors.secondaryBackground
                            )
                            .foregroundColor(
                                thermostat.mode == mode ? .orange : AppColors.secondaryText
                            )
                            .clipShape(Capsule())
                    }
                    .buttonStyle(ScaleButtonStyle())
                }
                Spacer()
            }
            .padding(.top, AppSpacing.xxs)

            HStack(spacing: AppSpacing.xs) {
                Text("16°")
                    .font(AppTypography.caption2)
                    .foregroundColor(AppColors.secondaryText)
                Slider(value: $thermostat.targetTemp, in: 16...30, step: 0.5)
                    .tint(.orange)
                    .onChange(of: thermostat.targetTemp) { _, _ in
                        AppHaptics.lightImpact()
                    }
                Text("30°")
                    .font(AppTypography.caption2)
                    .foregroundColor(AppColors.secondaryText)
            }
            .padding(.top, AppSpacing.xxs)

            HStack {
                HStack(spacing: AppSpacing.xxs) {
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.system(size: 10))
                        .foregroundColor(AppColors.secondaryText)
                    Text("Updated \(thermostat.lastUpdated, style: .relative) ago")
                        .font(AppTypography.caption2)
                        .foregroundColor(AppColors.secondaryText)
                }
                Spacer()
                if thermostat.isActive {
                    Label("Active", systemImage: "circle.fill")
                        .font(AppTypography.caption2)
                        .foregroundColor(AppColors.success)
                }
            }
            .padding(.top, AppSpacing.xxs)
        }
        .padding(AppSpacing.sm)
        .background(AppColors.card)
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.medium))
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.medium)
                .stroke(AppColors.borderLight, lineWidth: 0.5)
        )
        .shadow(AppShadows.card)
    }
}

// MARK: - Security Card (optimized sizes)
struct SecurityCard: View {
    @Binding var lockStatus: LockStatus
    @State private var isAnimating = false

    var body: some View {
        HStack(spacing: AppSpacing.sm) {
            ZStack {
                Circle()
                    .fill(lockStatusColor.opacity(0.15))
                    .frame(width: 52, height: 52)
                Image(systemName: lockIcon)
                    .font(.title)
                    .foregroundColor(lockStatusColor)
                    .rotationEffect(.degrees(isAnimating ? 10 : 0))
                    .animation(
                        .spring(response: 0.4, dampingFraction: 0.5)
                        .repeatCount(3, autoreverses: true),
                        value: isAnimating
                    )
            }

            VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                Text("Front Door")
                    .font(AppTypography.headline)
                    .foregroundColor(AppColors.primaryText)
                Text(lockStatusText)
                    .font(AppTypography.subheadline)
                    .foregroundColor(lockStatusColor)

                HStack(spacing: AppSpacing.xs) {
                    Image(systemName: "battery.50")
                        .font(.system(size: 10))
                        .foregroundColor(AppColors.secondaryText)
                    Text("78%")
                        .font(AppTypography.caption2)
                        .foregroundColor(AppColors.secondaryText)
                    Text("·")
                        .foregroundColor(AppColors.secondaryText)
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.system(size: 10))
                        .foregroundColor(AppColors.secondaryText)
                    Text("Just now")
                        .font(AppTypography.caption2)
                        .foregroundColor(AppColors.secondaryText)
                }
            }

            Spacer()

            Button {
                withAnimation(AppAnimations.spring()) {
                    lockStatus.toggle()
                    AppHaptics.lock()
                    if lockStatus == .unlocking {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                            withAnimation {
                                lockStatus = .unlocked
                                isAnimating = true
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                    isAnimating = false
                                }
                            }
                        }
                    } else if lockStatus == .locked {
                        isAnimating = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                            isAnimating = false
                        }
                    }
                }
            } label: {
                ZStack {
                    RoundedRectangle(cornerRadius: AppRadius.small)
                        .fill(lockStatusColor.opacity(0.2))
                        .frame(width: 62, height: 62)
                    VStack(spacing: AppSpacing.xxxs) {
                        Image(systemName: lockStatus == .locked ? AppIcons.lock : AppIcons.unlock)
                            .font(.title2)
                            .foregroundColor(lockStatusColor)
                        Text(lockStatus == .locked ? "Lock" : "Unlock")
                            .font(AppTypography.caption)
                            .fontWeight(.medium)
                            .foregroundColor(lockStatusColor)
                    }
                }
            }
            .buttonStyle(ScaleButtonStyle())
        }
        .padding(AppSpacing.sm)
        .background(AppColors.card)
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.medium))
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.medium)
                .stroke(lockStatusColor.opacity(0.2), lineWidth: 1)
        )
        .shadow(AppShadows.card)
    }

    private var lockStatusColor: Color {
        switch lockStatus {
        case .locked: return AppColors.success
        case .unlocking: return AppColors.warning
        case .unlocked: return AppColors.error
        }
    }

    private var lockIcon: String {
        switch lockStatus {
        case .locked: return AppIcons.lock
        case .unlocking: return "lock.rotation"
        case .unlocked: return AppIcons.unlock
        }
    }

    private var lockStatusText: String {
        switch lockStatus {
        case .locked: return "Secured"
        case .unlocking: return "Locking…"
        case .unlocked: return "Unlocked"
        }
    }
}




// MARK: - Preview
#Preview {
    DashboardView()
}
