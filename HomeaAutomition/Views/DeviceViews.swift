//DeviceViews

import SwiftUI

// MARK: - Device Row
struct DeviceRowView: View {
    let device: BLEDevice
    @ObservedObject private var bleManager = BLEManager.shared
    @State private var isAnimating = false
    
    var body: some View {
        HStack(spacing: 14) {
            // Device type icon
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(iconBackground)
                    .frame(width: 48, height: 48)
                Image(systemName: device.deviceType.icon)
                    .font(.title3)
                    .foregroundColor(iconColor)
            }
            
            // Device info
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(device.name)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                    if device.isConnected {
                        Text("CONNECTED")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(.green)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.green.opacity(0.15))
                            .clipShape(Capsule())
                    }
                    if device.isBonded {
                        Image(systemName: "link.circle.fill")
                            .font(.caption)
                            .foregroundColor(.cyan)
                    }
                }
                
                HStack(spacing: 8) {
                    Text(device.deviceType.rawValue)
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    Text("·")
                        .foregroundColor(.gray)
                    
                    Text(device.id.uuidString.prefix(8).uppercased())
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundColor(.gray)
                }
            }
            
            Spacer()
            
            // RSSI signal
            VStack(spacing: 4) {
                SignalBarsView(strength: device.signalStrength)
                Text("\(device.rssi)")
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundColor(rssiColor)
            }
            
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.gray.opacity(0.5))
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(hex: "141C2E"))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(device.isConnected ? Color.green.opacity(0.4) : Color.white.opacity(0.06), lineWidth: 1)
                )
        )
        .shadow(color: device.isConnected ? .green.opacity(0.1) : .clear, radius: 8)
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
    
    private var rssiColor: Color {
        switch device.signalStrength {
        case .excellent: return .green
        case .good: return .cyan
        case .fair: return .yellow
        case .poor: return .red
        }
    }
}

// MARK: - Signal Bars
struct SignalBarsView: View {
    let strength: BLEDevice.SignalStrength
    
    var body: some View {
        HStack(alignment: .bottom, spacing: 2) {
            ForEach(0..<3) { i in
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(i < strength.bars ? barColor : Color.gray.opacity(0.3))
                    .frame(width: 4, height: CGFloat(6 + i * 4))
            }
        }
    }
    
    private var barColor: Color {
        switch strength {
        case .excellent: return .green
        case .good: return .cyan
        case .fair: return .yellow
        case .poor: return .red
        }
    }
}

// MARK: - Device Detail View
struct DeviceDetailView: View {
    let device: BLEDevice
    @ObservedObject private var bleManager = BLEManager.shared
    @Environment(\.dismiss) var dismiss
    @State private var isConnecting = false
    @State private var showBondSuccess = false
    
    var isConnected: Bool {
        bleManager.discoveredDevices.first(where: { $0.id == device.id })?.isConnected ?? false
    }
    
    var isBonded: Bool {
        bleManager.bondedDevices.contains(where: { $0.id == device.id })
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "0A0E1A").ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Device Hero
                        deviceHero
                        
                        // Info Cards
                        infoGrid
                        
                        // Advertisement Data
                        advertisementSection
                        
                        // Action Buttons
                        actionButtons
                        
                        Spacer(minLength: 40)
                    }
                    .padding()
                }
            }
            .navigationTitle(device.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundColor(.cyan)
                }
            }
            .overlay(
                Group {
                    if showBondSuccess {
                        VStack {
                            Spacer()
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                                Text("Device bonded successfully!")
                                    .font(.subheadline.bold())
                                    .foregroundColor(.white)
                            }
                            .padding()
                            .background(Color(hex: "141C2E"))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .shadow(radius: 10)
                            .padding(.bottom, 30)
                        }
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
            )
        }
    }
    
    private var deviceHero: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(iconBackground.opacity(0.2))
                    .frame(width: 100, height: 100)
                Circle()
                    .stroke(iconBackground.opacity(0.4), lineWidth: 1)
                    .frame(width: 100, height: 100)
                Image(systemName: device.deviceType.icon)
                    .font(.system(size: 40))
                    .foregroundColor(iconColor)
            }
            
            VStack(spacing: 4) {
                Text(device.name)
                    .font(.title2.bold())
                    .foregroundColor(.white)
                Text(device.deviceType.rawValue)
                    .font(.subheadline)
                    .foregroundColor(.gray)
                
                HStack(spacing: 6) {
                    SignalBarsView(strength: device.signalStrength)
                    Text("\(device.rssi) dBm")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color(hex: "141C2E"))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
    
    private var infoGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            InfoCard(title: "UUID", value: device.id.uuidString.prefix(8).uppercased() + "...", icon: "number")
            InfoCard(title: "RSSI", value: "\(device.rssi) dBm", icon: "antenna.radiowaves.left.and.right")
            InfoCard(title: "Status", value: isConnected ? "Connected" : "Nearby", icon: "circle.fill",
                     valueColor: isConnected ? .green : .yellow)
            InfoCard(title: "Bonded", value: isBonded ? "Yes" : "No", icon: "link.circle",
                     valueColor: isBonded ? .cyan : .gray)
        }
    }
    
    private var advertisementSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Advertisement Data")
                .font(.subheadline.bold())
                .foregroundColor(.gray)
            
            VStack(spacing: 8) {
                ForEach(Array(device.advertisementData.prefix(5)), id: \.key) { key, value in
                    HStack {
                        Text(formatAdKey(key))
                            .font(.caption)
                            .foregroundColor(.gray)
                        Spacer()
                        Text(formatAdValue(value))
                            .font(.system(size: 12, design: .monospaced))
                            .foregroundColor(.cyan)
                            .lineLimit(1)
                    }
                    .padding(.vertical, 4)
                    Divider().background(Color.white.opacity(0.06))
                }
                
                if device.advertisementData.isEmpty {
                    Text("No advertisement data")
                        .font(.caption)
                        .foregroundColor(.gray)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding()
                }
            }
        }
        .padding()
        .background(Color(hex: "141C2E"))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    
    private var actionButtons: some View {
        VStack(spacing: 12) {
            // Connect / Disconnect
            Button {
                isConnecting = true
                if isConnected {
                    bleManager.disconnect(from: device)
                } else {
                    bleManager.connect(to: device)
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    isConnecting = false
                }
            } label: {
                HStack {
                    if isConnecting {
                        ProgressView().tint(.white)
                    } else {
                        Image(systemName: isConnected ? "xmark.circle.fill" : "link.circle.fill")
                    }
                    Text(isConnected ? "Disconnect" : "Connect")
                        .font(.headline)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(isConnected ? Color.red.opacity(0.8) : Color.cyan)
                .foregroundColor(.white)
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            
            // Bond / Unbond
            Button {
                withAnimation(.spring()) {
                    if isBonded {
                        bleManager.removeBond(device)
                    } else {
                        bleManager.bondDevice(device)
                        showBondSuccess = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            withAnimation { showBondSuccess = false }
                        }
                    }
                }
            } label: {
                HStack {
                    Image(systemName: isBonded ? "link.badge.minus" : "link.badge.plus")
                    Text(isBonded ? "Remove Bond" : "Bond Device")
                        .font(.headline)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color(hex: "141C2E"))
                .foregroundColor(isBonded ? .red : .cyan)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(isBonded ? Color.red.opacity(0.5) : Color.cyan.opacity(0.5), lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
        }
    }
    
    private var iconBackground: Color {
        switch device.deviceType {
        case .light: return .yellow
        case .thermostat: return .orange
        case .lock: return .blue
        case .sensor: return .green
        case .switch_: return .purple
        case .unknown: return .gray
        }
    }
    
    private var iconColor: Color { iconBackground }
    
    private func formatAdKey(_ key: String) -> String {
        key.replacingOccurrences(of: "kCBAdvData", with: "")
           .replacingOccurrences(of: "CBAdvertisementData", with: "")
    }
    
    private func formatAdValue(_ value: Any) -> String {
        if let data = value as? Data { return data.hexString }
        if let str = value as? String { return str }
        if let num = value as? NSNumber { return num.stringValue }
        if let arr = value as? [Any] { return "[\(arr.count) items]" }
        return String(describing: value)
    }
}

// MARK: - Info Card
struct InfoCard: View {
    let title: String
    let value: String
    let icon: String
    var valueColor: Color = .white
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .font(.caption)
                    .foregroundColor(.gray)
                Text(title)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            Text(value)
                .font(.subheadline.bold())
                .foregroundColor(valueColor)
                .lineLimit(1)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(hex: "141C2E"))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Extensions
extension Data {
    var hexString: String {
        map { String(format: "%02X", $0) }.joined(separator: " ")
    }
}

extension Color {
    init(hex: String) {
        let scanner = Scanner(string: hex)
        var rgb: UInt64 = 0
        scanner.scanHexInt64(&rgb)
        let r = Double((rgb >> 16) & 0xFF) / 255
        let g = Double((rgb >> 8) & 0xFF) / 255
        let b = Double(rgb & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}
