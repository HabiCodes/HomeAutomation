//
//  BondedDevicesView.swift
//  HomeaAutomition
//
//  Created by Habishek on 07/05/26.
//  Production‑grade bonded devices management.
//

import SwiftUI

// MARK: - Main View
struct BondedDevicesView: View {
    @ObservedObject private var bleManager = BLEManager.shared
    @State private var selectedDevice: BLEDevice?
    @State private var deviceToDelete: BLEDevice?
    @State private var showDeleteConfirm = false
    @State private var searchText = ""
    @State private var selectedFilter: DeviceFilter = .all
    @State private var sortOption: SortOption = .recentlyConnected

    // MARK: - Computed
    private var filteredDevices: [BLEDevice] {
        var devices = bleManager.bondedDevices

        // Filter
        switch selectedFilter {
        case .all: break
        case .connected: devices = devices.filter { $0.isConnected }
        case .offline: devices = devices.filter { !$0.isConnected }
        case .lights: devices = devices.filter { $0.deviceType == .light }
        case .locks: devices = devices.filter { $0.deviceType == .lock }
        case .sensors: devices = devices.filter { $0.deviceType == .sensor }
        case .switches: devices = devices.filter { $0.deviceType == .switch_ }
        case .favorites: devices = devices.filter { $0.isBonded } // mock favorite
        }

        // Search
        if !searchText.isEmpty {
            devices = devices.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.deviceType.rawValue.localizedCaseInsensitiveContains(searchText) ||
                roomName(for: $0).localizedCaseInsensitiveContains(searchText)
            }
        }

        // Sort
        switch sortOption {
        case .recentlyConnected:
            devices.sort { $0.lastSeen > $1.lastSeen }
        case .alphabetical:
            devices.sort { $0.name < $1.name }
        case .signalStrength:
            devices.sort { $0.rssi > $1.rssi }
        case .room:
            devices.sort { roomName(for: $0) < roomName(for: $1) }
        case .status:
            devices.sort { $0.isConnected && !$1.isConnected }
        }

        return devices
    }

    private var onlineCount: Int { bleManager.bondedDevices.filter { $0.isConnected }.count }
    private var offlineCount: Int { bleManager.bondedDevices.filter { !$0.isConnected }.count }

    // MARK: - Body
    var body: some View {
        NavigationStack {
            ZStack {
                AppColors.background.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Header summary
                    BondedHeaderSummary(
                        total: bleManager.bondedDevices.count,
                        online: onlineCount,
                        offline: offlineCount,
                        lastSync: Date()
                    )
                    .padding(.horizontal)
                    .padding(.top, AppSpacing.xs)

                    // Search and filter
                    if !bleManager.bondedDevices.isEmpty {
                        VStack(spacing: AppSpacing.xs) {
                            // Uses your existing SearchBar
                            SearchBar(text: $searchText)
                                .padding(.horizontal)

                            FilterChips(selectedFilter: $selectedFilter)
                                .padding(.horizontal)
                        }
                        .padding(.bottom, AppSpacing.xs)
                    }

                    // Content
                    if bleManager.bondedDevices.isEmpty {
                        EmptyBondedState()
                            .padding(.top, AppSpacing.xl)
                    } else if filteredDevices.isEmpty {
                        EmptyFilterState()
                            .padding(.top, AppSpacing.xl)
                    } else {
                        ScrollView {
                            LazyVStack(spacing: AppSpacing.sm) {
                                // Sort menu
                                HStack {
                                    Spacer()
                                    Menu {
                                        ForEach(SortOption.allCases, id: \.self) { option in
                                            Button {
                                                withAnimation { sortOption = option }
                                            } label: {
                                                Label(option.rawValue, systemImage: sortOption == option ? "checkmark" : "")
                                            }
                                        }
                                    } label: {
                                        Label(sortOption.rawValue, systemImage: "arrow.up.arrow.down")
                                            .font(.caption)
                                            .foregroundColor(AppColors.secondaryText)
                                            .padding(.horizontal, AppSpacing.xs)
                                            .padding(.vertical, AppSpacing.xxs)
                                            .background(AppColors.card)
                                            .clipShape(Capsule())
                                    }
                                }
                                .padding(.horizontal)

                                ForEach(filteredDevices) { device in
                                    BondedDeviceCard(device: device)
                                        .onTapGesture { selectedDevice = device }
                                        .contextMenu {
                                            contextMenu(for: device)
                                        }
                                }
                            }
                            .padding(.horizontal)
                            .padding(.bottom, AppSpacing.xl)
                        }
                    }
                }
            }
            .navigationTitle("Bonded Devices")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(item: $selectedDevice) { device in
                DeviceDetailView(device: device)
            }
            .confirmationDialog(
                "Remove Bond",
                isPresented: $showDeleteConfirm,
                titleVisibility: .visible
            ) {
                Button("Remove Bond", role: .destructive) {
                    if let device = deviceToDelete {
                        withAnimation { bleManager.removeBond(device) }
                    }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will remove \(deviceToDelete?.name ?? "device") from bonded devices. You can re‑bond it anytime.")
            }
        }
    }

    // MARK: - Helpers
    private func roomName(for device: BLEDevice) -> String {
        if device.name.contains("Living") { return "Living Room" }
        if device.name.contains("Bed") { return "Bedroom" }
        if device.name.contains("Kitchen") { return "Kitchen" }
        if device.name.contains("Door") { return "Front Door" }
        return "Home"
    }

    @ViewBuilder
    private func contextMenu(for device: BLEDevice) -> some View {
        if device.isConnected {
            Button {
                bleManager.disconnect(from: device)
            } label: {
                Label("Disconnect", systemImage: "xmark.circle")
            }
        } else {
            Button {
                bleManager.connect(to: device)
            } label: {
                Label("Connect", systemImage: "link.circle")
            }
        }
        Button {
            // Mock favorite toggle – you can add a real property later
        } label: {
            Label("Favorite", systemImage: "star")
        }
        Button(role: .destructive) {
            deviceToDelete = device
            showDeleteConfirm = true
        } label: {
            Label("Remove Bond", systemImage: "link.badge.minus")
        }
    }
}

// MARK: - Filter and Sort Enums
enum DeviceFilter: String, CaseIterable {
    case all = "All"
    case connected = "Connected"
    case offline = "Offline"
    case lights = "Lights"
    case locks = "Locks"
    case sensors = "Sensors"
    case switches = "Switches"
    case favorites = "Favorites"
}

enum SortOption: String, CaseIterable {
    case recentlyConnected = "Recent"
    case alphabetical = "A–Z"
    case signalStrength = "Signal"
    case room = "Room"
    case status = "Status"
}

// MARK: - Header Summary
struct BondedHeaderSummary: View {
    let total: Int
    let online: Int
    let offline: Int
    let lastSync: Date

    var body: some View {
        HStack(spacing: AppSpacing.sm) {
            SummaryCard(
                value: "\(total)",
                title: "Trusted",
                icon: "checkmark.seal.fill",
                color: AppColors.accent
            )
            SummaryCard(
                value: "\(online)",
                title: "Online",
                icon: "wifi",
                color: AppColors.success
            )
            SummaryCard(
                value: "\(offline)",
                title: "Offline",
                icon: "wifi.slash",
                color: AppColors.secondaryText
            )
            SummaryCard(
                value: lastSync.timeAgoDisplay(),
                title: "Sync",
                icon: "clock.arrow.circlepath",
                color: AppColors.secondaryText
            )
        }
        .padding(.vertical, AppSpacing.xxs)
    }
}

// MARK: - Summary Card (screen‑specific)
struct SummaryCard: View {
    let value: String
    let title: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: AppSpacing.xxs) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(color)
            Text(value)
                .font(AppTypography.metricValue)
                .foregroundColor(AppColors.primaryText)
                .lineLimit(1)
            Text(title)
                .font(AppTypography.metricLabel)
                .foregroundColor(AppColors.secondaryText)
                .lineLimit(1)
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

// MARK: - Filter Chips
struct FilterChips: View {
    @Binding var selectedFilter: DeviceFilter

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: AppSpacing.xxs) {
                ForEach(DeviceFilter.allCases, id: \.self) { filter in
                    FilterChip(
                        title: filter.rawValue,
                        isSelected: selectedFilter == filter
                    ) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            selectedFilter = filter
                        }
                    }
                }
            }
            .padding(.vertical, AppSpacing.xxs)
        }
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .fontWeight(isSelected ? .semibold : .regular)
                .padding(.horizontal, AppSpacing.sm)
                .padding(.vertical, AppSpacing.xxs)
                .background(
                    isSelected ? AppColors.accent.opacity(0.2) : AppColors.secondaryBackground
                )
                .foregroundColor(isSelected ? AppColors.accent : AppColors.secondaryText)
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .stroke(isSelected ? AppColors.accent.opacity(0.3) : AppColors.borderLight, lineWidth: 0.5)
                )
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Bonded Device Card
struct BondedDeviceCard: View {
    let device: BLEDevice
    @ObservedObject private var bleManager = BLEManager.shared

    private var isConnected: Bool {
        bleManager.discoveredDevices.first(where: { $0.id == device.id })?.isConnected ?? device.isConnected
    }

    // Mock data
    private var room: String {
        if device.name.contains("Living") { return "Living Room" }
        if device.name.contains("Bed") { return "Bedroom" }
        if device.name.contains("Kitchen") { return "Kitchen" }
        if device.name.contains("Door") { return "Front Door" }
        return "Home"
    }
    private var batteryLevel: Int { Int.random(in: 20...100) }
    private var signalStrength: BLEDevice.SignalStrength { device.signalStrength }
    private var firmware: String { "1.\(Int.random(in: 0...3)).\(Int.random(in: 0...9))" }
    private var lastSeen: String { "Just now" }

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
            // Top row
            HStack(spacing: AppSpacing.sm) {
                ZStack(alignment: .bottomTrailing) {
                    RoundedRectangle(cornerRadius: AppRadius.medium)
                        .fill(iconBackground)
                        .frame(width: 48, height: 48)
                    Image(systemName: device.deviceType.icon)
                        .font(.title3)
                        .foregroundColor(iconColor)
                    Circle()
                        .fill(isConnected ? AppColors.success : AppColors.secondaryText)
                        .frame(width: 12, height: 12)
                        .overlay(Circle().stroke(AppColors.card, lineWidth: 2))
                        .offset(x: 4, y: 4)
                }

                VStack(alignment: .leading, spacing: AppSpacing.xxxs) {
                    Text(device.name)
                        .font(AppTypography.cardTitle)
                        .foregroundColor(AppColors.primaryText)
                        .lineLimit(1)
                    Text(room)
                        .font(.caption)
                        .foregroundColor(AppColors.secondaryText)
                        .lineLimit(1)
                    HStack(spacing: AppSpacing.xxs) {
                        Text(device.deviceType.rawValue)
                            .font(.caption2)
                            .foregroundColor(AppColors.secondaryText)
                        Text("·")
                            .foregroundColor(AppColors.secondaryText)
                        Text(isConnected ? "Connected" : "Offline")
                            .font(.caption2)
                            .foregroundColor(isConnected ? AppColors.success : AppColors.secondaryText)
                    }
                }
                Spacer()
                Image(systemName: device.isBonded ? "star.fill" : "star")
                    .font(.caption)
                    .foregroundColor(device.isBonded ? .yellow : AppColors.secondaryText.opacity(0.3))
            }

            // Metadata row
            HStack(spacing: AppSpacing.md) {
                HStack(spacing: 2) {
                    SignalBarsView(strength: signalStrength)
                    Text(String(describing: signalStrength).capitalized)
                        .font(.caption2)
                        .foregroundColor(AppColors.secondaryText)
                }
                HStack(spacing: 2) {
                    Image(systemName: batteryIcon)
                        .font(.system(size: 10))
                        .foregroundColor(batteryColor)
                    Text("\(batteryLevel)%")
                        .font(.caption2)
                        .foregroundColor(AppColors.secondaryText)
                }
                HStack(spacing: 2) {
                    Image(systemName: "cpu")
                        .font(.system(size: 9))
                    Text(firmware)
                        .font(.caption2)
                        .foregroundColor(AppColors.secondaryText)
                }
                Spacer()
                HStack(spacing: 2) {
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.system(size: 9))
                    Text(lastSeen)
                        .font(.caption2)
                        .foregroundColor(AppColors.secondaryText)
                }
            }

            Divider().background(AppColors.borderLight)

            // Primary action button
            Button {
                if isConnected {
                    bleManager.disconnect(from: device)
                } else {
                    bleManager.connect(to: device)
                }
            } label: {
                HStack {
                    Image(systemName: isConnected ? "xmark.circle.fill" : "link.circle.fill")
                    Text(isConnected ? "Disconnect" : "Connect")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, AppSpacing.xxs)
                .background(
                    isConnected
                    ? AppColors.error.opacity(0.12)
                    : AppColors.accent.opacity(0.12)
                )
                .foregroundColor(isConnected ? AppColors.error : AppColors.accent)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(
                            isConnected ? AppColors.error.opacity(0.2) : AppColors.accent.opacity(0.2),
                            lineWidth: 1
                        )
                )
            }
            .buttonStyle(ScaleButtonStyle())
        }
        .padding(AppSpacing.sm)
        .background(AppColors.card)
        .clipShape(RoundedRectangle(cornerRadius: AppRadius.medium))
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.medium)
                .stroke(isConnected ? AppColors.success.opacity(0.2) : AppColors.borderLight, lineWidth: 1)
        )
        .shadow(AppShadows.card)
    }

    private var iconBackground: Color {
        switch device.deviceType {
        case .light: return Color.yellow.opacity(0.15)
        case .thermostat: return Color.orange.opacity(0.15)
        case .lock: return Color.blue.opacity(0.15)
        case .sensor: return Color.green.opacity(0.15)
        case .switch_: return Color.purple.opacity(0.15)
        case .unknown: return Color.gray.opacity(0.15)
        }
    }

    private var iconColor: Color {
        switch device.deviceType {
        case .light: return .yellow
        case .thermostat: return .orange
        case .lock: return .blue
        case .sensor: return .green
        case .switch_: return .purple
        case .unknown: return .gray
        }
    }

    private var batteryIcon: String {
        switch batteryLevel {
        case 0...20: return "battery.0"
        case 21...40: return "battery.25"
        case 41...60: return "battery.50"
        case 61...80: return "battery.75"
        default: return "battery.100"
        }
    }

    private var batteryColor: Color {
        switch batteryLevel {
        case 0...20: return AppColors.error
        case 21...40: return AppColors.warning
        default: return AppColors.success
        }
    }
}

// MARK: - Empty States
struct EmptyBondedState: View {
    var body: some View {
        VStack(spacing: AppSpacing.md) {
            Spacer()
            ZStack {
                Circle()
                    .fill(AppColors.accent.opacity(0.08))
                    .frame(width: 120, height: 120)
                Image(systemName: "link.circle")
                    .font(.system(size: 50))
                    .foregroundColor(AppColors.accent.opacity(0.5))
            }
            VStack(spacing: AppSpacing.xxs) {
                Text("No Bonded Devices")
                    .font(AppTypography.emptyStateTitle)
                    .foregroundColor(AppColors.primaryText)
                Text("Bond devices from the Scanner tab to\nquickly reconnect to your home devices.")
                    .font(AppTypography.emptyStateDescription)
                    .foregroundColor(AppColors.secondaryText)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, AppSpacing.xl)

            Button {
                NotificationCenter.default.post(name: .switchToScanner, object: nil)
            } label: {
                Text("Go to Scanner")
                    .font(.headline)
                    .padding(.horizontal, AppSpacing.lg)
                    .padding(.vertical, AppSpacing.sm)
                    .background(AppColors.accent)
                    .foregroundColor(.white)
                    .clipShape(Capsule())
            }
            .buttonStyle(ScaleButtonStyle())
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct EmptyFilterState: View {
    var body: some View {
        VStack(spacing: AppSpacing.md) {
            Spacer()
            Image(systemName: "magnifyingglass")
                .font(.system(size: 50))
                .foregroundColor(AppColors.secondaryText.opacity(0.3))
            Text("No Results")
                .font(AppTypography.emptyStateTitle)
                .foregroundColor(AppColors.primaryText)
            Text("Try adjusting your search or filter criteria.")
                .font(AppTypography.emptyStateDescription)
                .foregroundColor(AppColors.secondaryText)
                .multilineTextAlignment(.center)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Notifications
extension Notification.Name {
    static let switchToScanner = Notification.Name("switchToScanner")
}

// MARK: - Date Extension
extension Date {
    func timeAgoDisplay() -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: self, relativeTo: Date())
    }
}

// MARK: - Preview
#Preview {
    BondedDevicesView()
}
