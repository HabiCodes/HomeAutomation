//
//  Tab2.swift
//  HomeaAutomition
//
//  Created by Habishek on 15/05/26.
//

import Foundation
import SwiftUI
import CoreBluetooth
struct Tab2: View {
    @StateObject private var bleManager = BLEManager.shared
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            ScannerView()
                .tabItem {
                    Label("Scanner", systemImage: "antenna.radiowaves.left.and.right")
                }
                .tag(0)

            BondedDevicesView()
                .tabItem {
                    Label("Bonded", systemImage: "link.circle.fill")
                }
                .tag(1)

            DashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "square.grid.2x2.fill")
                }
                .tag(2)

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(3)
        }
        .accentColor(.cyan)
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
