// ScannerView.swift
import SwiftUI
import CoreBluetooth

// MARK: - Main Scanner View
struct ScannerView: View {
    @ObservedObject private var bleManager = BLEManager.shared
    @State private var selectedDevice: BLEDevice? = nil
    @State private var filterText = ""

    var filteredDevices: [BLEDevice] {
        if filterText.isEmpty { return bleManager.discoveredDevices }
        return bleManager.discoveredDevices.filter {
            $0.name.localizedCaseInsensitiveContains(filterText) ||
            $0.deviceType.rawValue.localizedCaseInsensitiveContains(filterText)
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppColors.background.ignoresSafeArea()

                VStack(spacing: 0) {
                    BluetoothStatusView(state: bleManager.bluetoothState, isScanning: bleManager.isScanning)

                    if bleManager.bluetoothState != .poweredOn {
                        BluetoothOffBanner()
                    }

                    ScannerButton(isScanning: bleManager.isScanning,
                                  bluetoothOn: bleManager.bluetoothState == .poweredOn,
                                  scanAction: toggleScan)

                    if !bleManager.discoveredDevices.isEmpty {
                        SearchBar(text: $filterText)
                            .padding(.horizontal)
                            .padding(.top, AppSpacing.xs)
                    }

                    if bleManager.discoveredDevices.isEmpty && !bleManager.isScanning {
                        EmptyStateView(bluetoothOn: bleManager.bluetoothState == .poweredOn,
                                       scanAction: toggleScan)
                    } else {
                        ScrollView {
                            LazyVStack(spacing: AppSpacing.sm) {
                                ForEach(filteredDevices) { device in
                                    DeviceCard(
                                        configuration: deviceCardConfiguration(from: device),
                                        onPrimaryAction: { selectedDevice = device },
                                        onFavoriteTapped: nil,
                                        onTap: { selectedDevice = device }
                                    )
                                }
                            }
                            .padding(.horizontal)
                            .padding(.top, AppSpacing.xs)
                            .padding(.bottom, AppSpacing.lg)
                        }
                    }
                }
            }
            .navigationBarHidden(true)
            .sheet(item: $selectedDevice) { device in
                DeviceDetailView(device: device)
            }
        }
    }

    // MARK: - Helpers
    private func deviceCardConfiguration(from device: BLEDevice) -> DeviceCardConfiguration {
        let status: DeviceStatus = device.isConnected ? .online : .offline
        let signalStrength: SignalStrength = {
            switch device.signalStrength {
            case .excellent: return .excellent
            case .good:      return .good
            case .fair:      return .fair
            case .poor:      return .poor
            }
        }()
        let room: String = {
            switch device.deviceType {
            case .light: return "Living Room"
            case .thermostat: return "Hallway"
            case .lock: return "Front Door"
            case .switch_: return "Kitchen"
            default: return "Home"
            }
        }()
        let battery = Int.random(in: 20...100)
        let firmware = "1.\(Int.random(in: 0...3)).\(Int.random(in: 0...9))"

        return DeviceCardConfiguration(
            id: device.id,
            name: device.name,
            room: room,
            deviceType: mapDeviceType(device.deviceType),
            status: status,
            batteryLevel: battery,
            signalStrength: signalStrength,
            firmware: firmware,
            lastUpdated: Date(),
            isFavorite: false,
            isPowerOn: device.isConnected,
            primaryActionTitle: "Details",
            primaryActionIsDestructive: false
        )
    }

    private func mapDeviceType(_ type: BLEDevice.DeviceType) -> DeviceType {
        switch type {
        case .light:     return .light
        case .thermostat:return .thermostat
        case .lock:      return .lock
        case .switch_:   return .switch
        case .sensor:    return .sensor
        default:         return .unknown
        }
    }

    private func toggleScan() {
        if bleManager.bluetoothState != .poweredOn { return }
        if bleManager.isScanning {
            bleManager.stopScan()
        } else {
            bleManager.startScan()
        }
    }
}

// MARK: - Subviews (all using Design System)

struct BluetoothStatusView: View {
    let state: CBManagerState
    let isScanning: Bool

    var body: some View {
        HStack {
            HStack(spacing: AppSpacing.xxs) {
                Circle()
                    .fill(state == .poweredOn ? AppColors.success : AppColors.error)
                    .frame(width: 8, height: 8)
                Text(stateText)
                    .font(.caption)
                    .foregroundColor(AppColors.secondaryText)
            }
            Spacer()
            if isScanning {
                HStack(spacing: AppSpacing.xxs) {
                    ProgressView()
                        .scaleEffect(0.7)
                        .tint(AppColors.accent)
                    Text("Scanning...")
                        .font(.caption)
                        .foregroundColor(AppColors.accent)
                }
            }
        }
        .padding(.horizontal)
        .padding(.vertical, AppSpacing.xxs)
    }

    private var stateText: String {
        switch state {
        case .poweredOn: return "Bluetooth On"
        case .poweredOff: return "Bluetooth Off"
        case .unauthorized: return "Unauthorized"
        case .unsupported: return "Unsupported"
        case .resetting: return "Resetting..."
        default: return "Unknown"
        }
    }
}

struct BluetoothOffBanner: View {
    var body: some View {
        HStack(spacing: AppSpacing.sm) {
            Image(systemName: "bluetooth.slash")
                .font(.title2)
                .foregroundColor(AppColors.warning)
            VStack(alignment: .leading, spacing: 2) {
                Text("Bluetooth is Off")
                    .font(.subheadline.bold())
                    .foregroundColor(AppColors.primaryText)
                Text("Turn on Bluetooth to scan for nearby home devices")
                    .font(.caption)
                    .foregroundColor(AppColors.secondaryText)
            }
            Spacer()
            Button {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            } label: {
                Text("Enable")
                    .font(.caption.bold())
                    .foregroundColor(AppColors.primaryText)
                    .padding(.horizontal, AppSpacing.xs)
                    .padding(.vertical, AppSpacing.xxs)
                    .background(AppColors.warning)
                    .clipShape(Capsule())
            }
            .buttonStyle(ScaleButtonStyle())
        }
        .padding()
        .background(AppColors.warningBackground)
        .overlay(Rectangle().frame(height: 0.5).foregroundColor(AppColors.warning.opacity(0.3)), alignment: .bottom)
    }
}

struct ScannerButton: View {
    let isScanning: Bool
    let bluetoothOn: Bool
    let scanAction: () -> Void

    var body: some View {
        VStack(spacing: AppSpacing.sm) {
            Button(action: scanAction) {
                ZStack {
                    Circle()
                        .fill(AppColors.secondaryBackground)
                        .frame(width: 72, height: 72)
                        .shadow(color: isScanning ? AppColors.accent.opacity(0.4) : AppColors.cardShadow, radius: 12)
                    VStack(spacing: AppSpacing.xxxs) {
                        Image(systemName: isScanning ? "stop.fill" : "antenna.radiowaves.left.and.right")
                            .font(.title)
                            .foregroundColor(bluetoothOn ? AppColors.accent : AppColors.secondaryText)
                        Text(isScanning ? "Stop" : "Scan")
                            .font(.caption2)
                            .fontWeight(.medium)
                            .foregroundColor(AppColors.secondaryText)
                    }
                }
            }
            .disabled(!bluetoothOn)
            .buttonStyle(ScaleButtonStyle())

            if isScanning {
                Text("Searching for devices…")
                    .font(.caption)
                    .foregroundColor(AppColors.accent)
            } else if !bluetoothOn {
                Text("Enable Bluetooth to scan")
                    .font(.caption)
                    .foregroundColor(AppColors.secondaryText)
            } else {
                Text("Tap Scan to discover devices")
                    .font(.caption)
                    .foregroundColor(AppColors.secondaryText)
            }
        }
        .padding(.vertical, AppSpacing.sm)
    }
}

struct SearchBar: View {
    @Binding var text: String

    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(AppColors.secondaryText)
                .font(.subheadline)
            TextField("Search devices", text: $text)
                .foregroundColor(AppColors.primaryText)
                .font(.subheadline)
                .disableAutocorrection(true)
                .autocapitalization(.none)
            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(AppColors.secondaryText)
                        .font(.subheadline)
                }
            }
        }
        .padding(AppSpacing.xs)
        .background(AppColors.secondaryBackground)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(AppColors.borderLight, lineWidth: 1)
        )
    }
}

struct EmptyStateView: View {
    let bluetoothOn: Bool
    let scanAction: () -> Void

    var body: some View {
        VStack(spacing: AppSpacing.md) {
            Spacer()
            Image(systemName: bluetoothOn ? "homekit" : "bluetooth.slash")
                .font(.system(size: 56))
                .foregroundColor(AppColors.secondaryText.opacity(0.5))
            Text(bluetoothOn ? "No Devices Found" : "Bluetooth Required")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(AppColors.primaryText)
            Text(bluetoothOn
                 ? "Make sure your smart home devices are powered on and in pairing mode."
                 : "Enable Bluetooth in Settings to discover nearby devices.")
                .font(.body)
                .foregroundColor(AppColors.secondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, AppSpacing.xl)
            if bluetoothOn {
                Button("Scan Now", action: scanAction)
                    .primaryButton()
                    .padding(.top, AppSpacing.xs)
            }
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Preview
#Preview {
    ScannerView()
}
