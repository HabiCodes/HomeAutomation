//HomeAutoApp.swift



import SwiftUI
import CoreBluetooth
import Combine

struct Tab1: View {
    @StateObject private var bleManager = BLEManager.shared
    @State private var selectedTab = 0
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Color(white: 0.02).ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Content area - fills available space
                Group {
                    switch selectedTab {
                    case 0:
                        ScannerView()
                    case 1:
                        BondedDevicesView()
                    case 2:
                        DashboardView()
                    case 3:
                        SettingsView()
                    default:
                        ScannerView()
                    }
                }
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .move(edge: .trailing)),
                    removal: .opacity.combined(with: .move(edge: .leading))
                ))
                .animation(.easeInOut(duration: 0.3), value: selectedTab)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            // Custom tab bar at bottom
            VStack(spacing: 0) {
                Spacer()
                CustomTabBar(selectedTab: $selectedTab)
            }
            .ignoresSafeArea(edges: .bottom)
        }
        .preferredColorScheme(.dark)
        .alert("Bluetooth Error", isPresented: .constant(bleManager.errorMessage != nil)) {
            Button("OK") { bleManager.errorMessage = nil }
            if bleManager.bluetoothState != .poweredOn {
                Button("Open Settings") {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                    bleManager.errorMessage = nil
                }
            }
        } message: {
            Text(bleManager.errorMessage ?? "")
        }
    }
}
#Preview {
    Tab1()
}
