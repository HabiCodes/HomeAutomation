//BondedDevicesView.swift

import SwiftUI

struct BondedDevicesView: View {
    @ObservedObject private var bleManager = BLEManager.shared
    @State private var selectedDevice: BLEDevice? = nil
    @State private var deviceToDelete: BLEDevice? = nil
    @State private var showDeleteConfirm = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "0A0E1A").ignoresSafeArea()
                
                if bleManager.bondedDevices.isEmpty {
                    emptyBondedState
                } else {
                    ScrollView {
                        VStack(spacing: 0) {
                            // Stats summary
                            bondedSummary
                                .padding(.horizontal)
                                .padding(.top)
                            
                            // Device list
                            LazyVStack(spacing: 10) {
                                ForEach(bleManager.bondedDevices) { device in
                                    BondedDeviceRow(device: device)
                                        .onTapGesture { selectedDevice = device }
                                        .contextMenu {
                                            Button(role: .destructive) {
                                                deviceToDelete = device
                                                showDeleteConfirm = true
                                            } label: {
                                                Label("Remove Bond", systemImage: "link.badge.minus")
                                            }
                                            
                                            Button {
                                                bleManager.connect(to: device)
                                            } label: {
                                                Label("Connect", systemImage: "link.circle")
                                            }
                                        }
                                }
                            }
                            .padding()
                        }
                    }
                }
            }
            .navigationTitle("Bonded Devices")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if !bleManager.bondedDevices.isEmpty {
                        Text("\(bleManager.bondedDevices.count)")
                            .font(.caption.bold())
                            .foregroundColor(.cyan)
                            .frame(width: 24, height: 24)
                            .background(Color.cyan.opacity(0.2))
                            .clipShape(Circle())
                    }
                }
            }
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
                        withAnimation {
                            bleManager.removeBond(device)
                        }
                    }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will remove \(deviceToDelete?.name ?? "device") from bonded devices. You can re-bond it anytime.")
            }
        }
    }
    
    private var bondedSummary: some View {
        HStack(spacing: 12) {
            SummaryChip(
                value: "\(bleManager.bondedDevices.count)",
                label: "Bonded",
                icon: "link.circle.fill",
                color: .cyan
            )
            SummaryChip(
                value: "\(bleManager.bondedDevices.filter { $0.isConnected }.count)",
                label: "Connected",
                icon: "checkmark.circle.fill",
                color: .green
            )
            SummaryChip(
                value: "\(bleManager.bondedDevices.filter { !$0.isConnected }.count)",
                label: "Offline",
                icon: "minus.circle.fill",
                color: .gray
            )
        }
        .padding(.bottom, 8)
    }
    
    private var emptyBondedState: some View {
        VStack(spacing: 20) {
            Spacer()
            
            ZStack {
                Circle()
                    .fill(Color.cyan.opacity(0.08))
                    .frame(width: 120, height: 120)
                Image(systemName: "link.circle")
                    .font(.system(size: 50))
                    .foregroundColor(.cyan.opacity(0.5))
            }
            
            VStack(spacing: 8) {
                Text("No Bonded Devices")
                    .font(.title3.bold())
                    .foregroundColor(.white)
                Text("Bond devices from the Scanner tab to\nquickly reconnect to your home devices")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
            }
            
            Spacer()
        }
    }
}

// MARK: - Bonded Device Row
struct BondedDeviceRow: View {
    let device: BLEDevice
    @ObservedObject private var bleManager = BLEManager.shared
    
    var isConnected: Bool {
        bleManager.discoveredDevices.first(where: { $0.id == device.id })?.isConnected ?? device.isConnected
    }
    
    var body: some View {
        HStack(spacing: 14) {
            // Status indicator + Icon
            ZStack(alignment: .bottomTrailing) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(iconBackground)
                        .frame(width: 52, height: 52)
                    Image(systemName: device.deviceType.icon)
                        .font(.title3)
                        .foregroundColor(iconColor)
                }
                
                Circle()
                    .fill(isConnected ? Color.green : Color.gray)
                    .frame(width: 12, height: 12)
                    .overlay(Circle().stroke(Color(hex: "141C2E"), lineWidth: 2))
                    .offset(x: 4, y: 4)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(device.name)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
                HStack(spacing: 6) {
                    Text(device.deviceType.rawValue)
                        .font(.caption)
                        .foregroundColor(.gray)
                    Text("·")
                        .foregroundColor(.gray)
                    Text(isConnected ? "Connected" : "Not in range")
                        .font(.caption)
                        .foregroundColor(isConnected ? .green : .gray)
                }
            }
            
            Spacer()
            
            // Quick action
            Button {
                if isConnected {
                    bleManager.disconnect(from: device)
                } else {
                    bleManager.connect(to: device)
                }
            } label: {
                Text(isConnected ? "Disconnect" : "Connect")
                    .font(.caption.bold())
                    .foregroundColor(isConnected ? .red : .cyan)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(isConnected ? Color.red.opacity(0.12) : Color.cyan.opacity(0.12))
                    .clipShape(Capsule())
                    .overlay(
                        Capsule().stroke(isConnected ? Color.red.opacity(0.3) : Color.cyan.opacity(0.3), lineWidth: 1)
                    )
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(hex: "141C2E"))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(isConnected ? Color.green.opacity(0.25) : Color.white.opacity(0.06), lineWidth: 1)
                )
        )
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
}

// MARK: - Summary Chip
struct SummaryChip: View {
    let value: String
    let label: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundColor(color)
                .font(.subheadline)
            VStack(alignment: .leading, spacing: 0) {
                Text(value)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                Text(label)
                    .font(.system(size: 10))
                    .foregroundColor(.gray)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(12)
        .background(Color(hex: "141C2E"))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
