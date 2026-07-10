//
//  SettingsView.swift
//  HomeaAutomition
//
//  Created by Habishek on 07/05/26.
//  Production‑grade settings screen.
//

import SwiftUI
import CoreBluetooth

// MARK: - Main Settings View
struct SettingsView: View {
    @ObservedObject private var bleManager = BLEManager.shared
    @State private var searchText = ""
    @State private var showAdvanced = false

    // Mock settings state
    @AppStorage("autoConnect") private var autoConnect = true
    @AppStorage("scanTimeout") private var scanTimeout: Double = 30.0
    @AppStorage("theme") private var theme = "Dark"
    @AppStorage("accentColor") private var accentColor = "Default"
    @AppStorage("reducedMotion") private var reducedMotion = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppSpacing.lg) {
                    // Header
                    SettingsHeader()
                        .padding(.horizontal, AppLayout.screenHorizontal)

                    // Search Bar
                    SearchBar(text: $searchText)
                        .padding(.horizontal, AppLayout.screenHorizontal)

                    // Bluetooth Status Card (compact)
                    BluetoothStatusCard()
                        .padding(.horizontal, AppLayout.screenHorizontal)

                    // Sections
                    VStack(spacing: AppSpacing.md) {
                        settingsSection(title: "Home", icon: "house.fill", accent: .blue) {
                            SettingsRow(
                                icon: "house.fill",
                                title: "My Home",
                                subtitle: "Living Room, Kitchen",
                                trailing: .chevron
                            )
                            SettingsRow(
                                icon: "door.left.hand.open",
                                title: "Rooms",
                                subtitle: "4 rooms",
                                trailing: .chevron
                            )
                            SettingsRow(
                                icon: "person.2.fill",
                                title: "Family Members",
                                subtitle: "2 members",
                                trailing: .chevron
                            )
                        }

                        settingsSection(title: "Devices", icon: "ipad.and.iphone", accent: .cyan) {
                            SettingsRow(
                                icon: "checkmark.circle.fill",
                                title: "Trusted Devices",
                                subtitle: "\(bleManager.bondedDevices.count) devices",
                                trailing: .chevron
                            )
                            SettingsRow(
                                icon: "wifi",
                                title: "Connected Devices",
                                subtitle: "\(bleManager.bondedDevices.filter { $0.isConnected }.count) online",
                                trailing: .chevron
                            )
                            SettingsRow(
                                icon: "plus.circle.fill",
                                title: "Add Device",
                                trailing: .chevron
                            )
                        }

                        settingsSection(title: "Automation", icon: "play.circle.fill", accent: .purple) {
                            SettingsRow(
                                icon: "clock.fill",
                                title: "Scenes",
                                subtitle: "4 scenes",
                                trailing: .chevron
                            )
                            SettingsRow(
                                icon: "calendar",
                                title: "Schedules",
                                subtitle: "2 schedules",
                                trailing: .chevron
                            )
                            SettingsRow(
                                icon: "bolt.fill",
                                title: "Shortcuts",
                                trailing: .chevron
                            )
                        }

                        settingsSection(title: "Notifications", icon: "bell.fill", accent: .red) {
                            SettingsRow(
                                icon: "bell.fill",
                                title: "Push Notifications",
                                trailing: .toggle(isOn: .constant(true))
                            )
                            SettingsRow(
                                icon: "exclamationmark.triangle.fill",
                                title: "Critical Alerts",
                                subtitle: "Security, Safety",
                                trailing: .toggle(isOn: .constant(true))
                            )
                            SettingsRow(
                                icon: "arrow.triangle.2.circlepath",
                                title: "Firmware Updates",
                                trailing: .toggle(isOn: .constant(false))
                            )
                        }

                        settingsSection(title: "Appearance", icon: "paintbrush.fill", accent: .orange) {
                            SettingsRow(
                                icon: "circle.lefthalf.filled",
                                title: "Theme",
                                subtitle: theme,
                                trailing: .chevron
                            )
                            SettingsRow(
                                icon: "paintpalette.fill",
                                title: "Accent Color",
                                subtitle: accentColor,
                                trailing: .chevron
                            )
                            SettingsRow(
                                icon: "textformat.size",
                                title: "Dynamic Type",
                                subtitle: "System",
                                trailing: .chevron
                            )
                            SettingsRow(
                                icon: "hand.point.up.left",
                                title: "Reduced Motion",
                                trailing: .toggle(isOn: $reducedMotion)
                            )
                        }

                        settingsSection(title: "Security", icon: "lock.fill", accent: .green) {
                            SettingsRow(
                                icon: "faceid",
                                title: "Face ID",
                                subtitle: "Unlock app",
                                trailing: .toggle(isOn: .constant(true))
                            )
                            SettingsRow(
                                icon: "lock.circle.fill",
                                title: "Require Authentication",
                                subtitle: "For sensitive actions",
                                trailing: .toggle(isOn: .constant(false))
                            )
                            SettingsRow(
                                icon: "shield.fill",
                                title: "Privacy",
                                trailing: .chevron
                            )
                        }

                        settingsSection(title: "About", icon: "info.circle.fill", accent: .gray) {
                            SettingsRow(
                                icon: "app.badge.fill",
                                title: "Version",
                                subtitle: "1.2.0 (Build 42)",
                                trailing: .none
                            )
                            SettingsRow(
                                icon: "doc.text.fill",
                                title: "Privacy Policy",
                                trailing: .chevron
                            )
                            SettingsRow(
                                icon: "doc.plaintext.fill",
                                title: "Terms of Service",
                                trailing: .chevron
                            )
                            SettingsRow(
                                icon: "list.bullet.rectangle.fill",
                                title: "Licenses",
                                trailing: .chevron
                            )
                        }

                        settingsSection(title: "Support", icon: "questionmark.circle.fill", accent: .yellow) {
                            SettingsRow(
                                icon: "questionmark.circle.fill",
                                title: "Help Center",
                                trailing: .chevron
                            )
                            SettingsRow(
                                icon: "envelope.fill",
                                title: "Contact Support",
                                trailing: .chevron
                            )
                            SettingsRow(
                                icon: "exclamationmark.bubble.fill",
                                title: "Report Issue",
                                trailing: .chevron
                            )
                            SettingsRow(
                                icon: "star.fill",
                                title: "Rate App",
                                trailing: .chevron
                            )
                        }

                        // Advanced / Developer (collapsible)
                        DisclosureGroup(
                            isExpanded: $showAdvanced,
                            content: {
                                VStack(spacing: AppSpacing.xxs) {
                                    SettingsRow(
                                        icon: "antenna.radiowaves.left.and.right",
                                        title: "Bluetooth",
                                        subtitle: bleManager.bluetoothState == .poweredOn ? "On" : "Off",
                                        trailing: .chevron
                                    )
                                    SettingsRow(
                                        icon: "link.circle.fill",
                                        title: "Auto-Connect",
                                        trailing: .toggle(isOn: $autoConnect)
                                    )
                                    SettingsRow(
                                        icon: "timer",
                                        title: "Scan Timeout",
                                        subtitle: "\(Int(scanTimeout))s",
                                        trailing: .chevron
                                    )
                                    SettingsRow(
                                        icon: "arrow.clockwise",
                                        title: "Reset All Settings",
                                        trailing: .none,
                                        isDestructive: true
                                    )
                                }
                                .padding(.vertical, AppSpacing.xxs)
                            },
                            label: {
                                HStack {
                                    Image(systemName: "gearshape.2.fill")
                                        .foregroundColor(AppColors.secondaryText)
                                    Text("Advanced")
                                        .font(AppTypography.headline)
                                        .foregroundColor(AppColors.primaryText)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.caption)
                                        .rotationEffect(.degrees(showAdvanced ? 90 : 0))
                                        .animation(AppAnimations.spring(), value: showAdvanced)
                                }
                            }
                        )
                        .padding(AppSpacing.sm)
                        .background(AppColors.card)
                        .clipShape(RoundedRectangle(cornerRadius: AppRadius.medium))
                        .overlay(
                            RoundedRectangle(cornerRadius: AppRadius.medium)
                                .stroke(AppColors.borderLight, lineWidth: 0.5)
                        )
                        .shadow(AppShadows.card)
                        .padding(.horizontal, AppLayout.screenHorizontal)
                        .padding(.vertical, AppSpacing.xxs)
                    }
                }
                .padding(.bottom, AppSpacing.xl)
            }
            .background(AppColors.background.ignoresSafeArea())
            .navigationBarHidden(true)
            .navigationTitle("")
        }
    }

    // MARK: - Helper: Section Builder
    @ViewBuilder
    private func settingsSection<Content: View>(
        title: String,
        icon: String,
        accent: Color,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.xxs) {
            SectionHeader(title: title, icon: icon, accent: accent)
                .padding(.horizontal, AppLayout.screenHorizontal)

            VStack(spacing: 0) {
                content()
            }
            .background(AppColors.card)
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.medium))
            .overlay(
                RoundedRectangle(cornerRadius: AppRadius.medium)
                    .stroke(AppColors.borderLight, lineWidth: 0.5)
            )
            .shadow(AppShadows.card)
            .padding(.horizontal, AppLayout.screenHorizontal)
        }
    }
}

// MARK: - Settings Header
struct SettingsHeader: View {
    var body: some View {
        HStack(spacing: AppSpacing.sm) {
            ZStack {
                Circle()
                    .fill(AppColors.accent.opacity(0.12))
                    .frame(width: 60, height: 60)
                Image(systemName: "homekit")
                    .font(.title)
                    .foregroundColor(AppColors.accent)
            }

            VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                Text("HomeConnect")
                    .font(AppTypography.display)
                    .foregroundColor(AppColors.primaryText)
                Text("Version 1.2.0")
                    .font(AppTypography.caption)
                    .foregroundColor(AppColors.secondaryText)
                Text("Manage your home experience")
                    .font(AppTypography.subheadline)
                    .foregroundColor(AppColors.secondaryText)
            }

            Spacer()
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

// MARK: - Bluetooth Status Card (Compact)
struct BluetoothStatusCard: View {
    @ObservedObject private var bleManager = BLEManager.shared

    var body: some View {
        HStack(spacing: AppSpacing.sm) {
            Image(systemName: AppIcons.bluetooth)
                .font(.title2)
                .foregroundColor(bleManager.bluetoothState == .poweredOn ? AppColors.accent : AppColors.secondaryText)

            VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                Text("Bluetooth")
                    .font(AppTypography.headline)
                    .foregroundColor(AppColors.primaryText)
                Text(bleManager.bluetoothState == .poweredOn ? "Active" : "Inactive")
                    .font(AppTypography.caption)
                    .foregroundColor(bleManager.bluetoothState == .poweredOn ? AppColors.success : AppColors.secondaryText)
            }

            Spacer()

            NavigationLink {
                // Placeholder for Bluetooth detail view
                Text("Bluetooth Settings")
                    .font(AppTypography.screenTitle)
                    .foregroundColor(AppColors.primaryText)
            } label: {
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(AppColors.secondaryText)
                    .padding(.leading, AppSpacing.xs)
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

// MARK: - Settings Row Component (Reusable)
enum SettingsTrailing {
    case none
    case chevron
    case toggle(isOn: Binding<Bool>)
    case badge(text: String)
}

struct SettingsRow: View {
    let icon: String
    let title: String
    var subtitle: String? = nil
    var trailing: SettingsTrailing = .chevron
    var isDestructive: Bool = false

    var body: some View {
        HStack(spacing: AppSpacing.sm) {
            // Icon
            Image(systemName: icon)
                .font(.system(size: 18, weight: .medium))
                .frame(width: 24, height: 24)
                .foregroundColor(isDestructive ? AppColors.error : AppColors.accent)

            // Text
            VStack(alignment: .leading, spacing: AppSpacing.xxxs) {
                Text(title)
                    .font(AppTypography.body)
                    .foregroundColor(isDestructive ? AppColors.error : AppColors.primaryText)
                if let subtitle = subtitle {
                    Text(subtitle)
                        .font(AppTypography.caption)
                        .foregroundColor(AppColors.secondaryText)
                }
            }

            Spacer()

            // Trailing content
            switch trailing {
            case .none:
                EmptyView()
            case .chevron:
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(AppColors.secondaryText)
            case .toggle(let isOn):
                Toggle("", isOn: isOn)
                    .tint(AppColors.accent)
                    .labelsHidden()
                    .scaleEffect(0.9)
            case .badge(let text):
                Text(text)
                    .font(AppTypography.caption)
                    .padding(.horizontal, AppSpacing.xxs)
                    .padding(.vertical, AppSpacing.xxxs)
                    .background(AppColors.accent.opacity(0.12))
                    .foregroundColor(AppColors.accent)
                    .clipShape(Capsule())
            }
        }
        .padding(.horizontal, AppSpacing.sm)
        .padding(.vertical, AppSpacing.xxs)
        .contentShape(Rectangle())
        .background(
            // Subtle selection feedback (for future)
            Color.clear
        )
        .onTapGesture {
            // For rows with chevron or toggle, this would navigate or toggle.
            // We'll rely on NavigationLink or separate tap handling outside.
        }
    }
}



// MARK: - Preview
#Preview {
    SettingsView()
}
