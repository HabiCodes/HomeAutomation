//ScannerVie.swift


import SwiftUI
import CoreBluetooth

struct ScannerView: View {
    @ObservedObject private var bleManager = BLEManager.shared
    @State private var selectedDevice: BLEDevice? = nil
    @State private var showDeviceDetail = false
    @State private var filterText = ""
    @State private var showBluetoothAlert = false
    @State private var pulseAnimation = false
    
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
                // Background
                Color(hex: "0A0E1A").ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Header Status Bar
                    bluetoothStatusBar
                    
                    // Bluetooth OFF warning
                    if bleManager.bluetoothState != .poweredOn {
                        bluetoothOffBanner
                    }
                    
                    // Scanner animation + button
                    scannerHeroSection
                    
                    // Filter bar
                    if !bleManager.discoveredDevices.isEmpty {
                        searchBar
                    }
                    
                    // Device list
                    deviceList
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    HStack(spacing: 6) {
                        Image(systemName: "homekit")
                            .foregroundColor(.cyan)
                            .font(.title3)
                        Text("HomeConnect")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Text("\(bleManager.discoveredDevices.count) found")
                        .font(.caption)
                        .foregroundColor(.cyan)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.cyan.opacity(0.15))
                        .clipShape(Capsule())
                }
            }
            .sheet(item: $selectedDevice) { device in
                DeviceDetailView(device: device)
            }
        }
    }
    
    // MARK: - Subviews
    
    private var bluetoothStatusBar: some View {
        HStack {
            HStack(spacing: 6) {
                Circle()
                    .fill(bleManager.bluetoothState == .poweredOn ? Color.green : Color.red)
                    .frame(width: 8, height: 8)
                    .overlay(
                        Circle()
                            .stroke(bleManager.bluetoothState == .poweredOn ? Color.green.opacity(0.4) : Color.red.opacity(0.4), lineWidth: 4)
                            .scaleEffect(pulseAnimation ? 1.5 : 1)
                            .opacity(pulseAnimation ? 0 : 1)
                            .animation(.easeOut(duration: 1).repeatForever(), value: pulseAnimation)
                    )
                Text(bluetoothStateText)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            Spacer()
            if bleManager.isScanning {
                HStack(spacing: 4) {
                    ProgressView()
                        .scaleEffect(0.7)
                        .tint(.cyan)
                    Text("Scanning...")
                        .font(.caption)
                        .foregroundColor(.cyan)
                }
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .onAppear { pulseAnimation = true }
    }
    
    private var bluetoothOffBanner: some View {
        HStack(spacing: 12) {
            Image(systemName: "bluetooth.slash")
                .font(.title2)
                .foregroundColor(.orange)
            VStack(alignment: .leading, spacing: 2) {
                Text("Bluetooth is Off")
                    .font(.subheadline.bold())
                    .foregroundColor(.white)
                Text("Turn on Bluetooth to scan for nearby home devices")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            Spacer()
            Button {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            } label: {
                Text("Enable")
                    .font(.caption.bold())
                    .foregroundColor(.black)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.orange)
                    .clipShape(Capsule())
            }
        }
        .padding()
        .background(Color.orange.opacity(0.12))
        .overlay(Rectangle().frame(height: 1), alignment: .bottom)
        .overlay(Rectangle().frame(height: 1), alignment: .top)
        .overlay(Color.orange.opacity(0.3).frame(height: 1), alignment: .bottom)
    }
    
    private var scannerHeroSection: some View {
        VStack(spacing: 16) {
            // Radar animation
            ZStack {
                // Radar rings
                ForEach(0..<3) { i in
                    Circle()
                        .stroke(Color.cyan.opacity(bleManager.isScanning ? 0.15 : 0.05), lineWidth: 1)
                        .frame(width: CGFloat(80 + i * 40), height: CGFloat(80 + i * 40))
                        .scaleEffect(bleManager.isScanning ? (pulseAnimation ? 1.1 : 1.0) : 1.0)
                        .animation(
                            bleManager.isScanning ?
                            .easeInOut(duration: 1.2).repeatForever().delay(Double(i) * 0.3) : .default,
                            value: pulseAnimation
                        )
                }
                
                // Scan button
                Button {
                    if bleManager.bluetoothState != .poweredOn {
                        bleManager.errorMessage = "Please turn on Bluetooth to scan for nearby devices."
                        return
                    }
                    if bleManager.isScanning {
                        bleManager.stopScan()
                    } else {
                        bleManager.startScan()
                    }
                } label: {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: bleManager.isScanning
                                        ? [Color.cyan.opacity(0.8), Color.blue.opacity(0.8)]
                                        : [Color(hex: "1A2035"), Color(hex: "121828")],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 80, height: 80)
                            .shadow(color: bleManager.isScanning ? .cyan.opacity(0.5) : .clear, radius: 20)
                        
                        VStack(spacing: 4) {
                            Image(systemName: bleManager.isScanning ? "stop.fill" : "antenna.radiowaves.left.and.right")
                                .font(.title2)
                                .foregroundColor(.white)
                            Text(bleManager.isScanning ? "STOP" : "SCAN")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(.white.opacity(0.8))
                        }
                    }
                }
                .disabled(bleManager.bluetoothState != .poweredOn && bleManager.bluetoothState != .unknown)
            }
            .padding(.vertical, 8)
            
            if bleManager.isScanning {
                Text("Searching for BLE devices nearby...")
                    .font(.caption)
                    .foregroundColor(.cyan.opacity(0.8))
            } else if bleManager.discoveredDevices.isEmpty {
                Text("Tap SCAN to discover home devices")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
        .padding(.vertical, 12)
    }
    
    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
                .font(.subheadline)
            TextField("Filter devices...", text: $filterText)
                .foregroundColor(.white)
                .font(.subheadline)
        }
        .padding(10)
        .background(Color(hex: "141C2E"))
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.white.opacity(0.08), lineWidth: 1))
        .padding(.horizontal)
        .padding(.bottom, 8)
    }
    
    private var deviceList: some View {
        Group {
            if filteredDevices.isEmpty && !bleManager.isScanning {
                emptyState
            } else {
                ScrollView {
                    LazyVStack(spacing: 10) {
                        ForEach(filteredDevices) { device in
                            DeviceRowView(device: device)
                                .onTapGesture {
                                    selectedDevice = device
                                }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 20)
                }
            }
        }
    }
    
    private var emptyState: some View {
        VStack(spacing: 12) {
            Spacer()
            Image(systemName: bleManager.bluetoothState == .poweredOn ? "wifi.slash" : "bluetooth")
                .font(.system(size: 48))
                .foregroundColor(.gray.opacity(0.5))
            Text(bleManager.bluetoothState == .poweredOn ? "No devices found" : "Bluetooth required")
                .font(.headline)
                .foregroundColor(.gray)
            Text(bleManager.bluetoothState == .poweredOn
                 ? "Make sure your smart home devices are powered on and in pairing mode"
                 : "Enable Bluetooth in Settings to discover nearby devices")
                .font(.caption)
                .foregroundColor(.gray.opacity(0.7))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Spacer()
        }
    }
    
    private var bluetoothStateText: String {
        switch bleManager.bluetoothState {
        case .poweredOn: return "Bluetooth On"
        case .poweredOff: return "Bluetooth Off"
        case .unauthorized: return "Unauthorized"
        case .unsupported: return "Unsupported"
        case .resetting: return "Resetting..."
        default: return "Unknown"
        }
    }
}
