//
//  Tab2.swift
//  HomeaAutomition
//
//  Created by Habishek on 15/05/26.
//
//
//  Tab2.swift
//  HomeaAutomition
//
//  Created by Habishek on 15/05/26.
//  Rewired to actually use CustomTabBar (it wasn't being used before —
//  this file was still using the native TabView/.tabItem underneath).
//

import Foundation
import SwiftUI
import CoreBluetooth
import UIKit

struct Tab2: View {
    @StateObject private var bleManager = BLEManager.shared
    @State private var selectedTab = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch selectedTab {
                case 0: ScannerView()
                case 1: BondedDevicesView()
                case 2: DashboardView()
                default: SettingsView()
                }
            }
            .id(selectedTab)
            .transition(
                .asymmetric(
                    insertion: .opacity.combined(with: .scale(scale: 0.98)),
                    removal: .opacity
                )
            )
            .animation(.easeOut(duration: 0.28), value: selectedTab)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .ignoresSafeArea(edges: .bottom)

            CustomTabBar(selectedTab: $selectedTab)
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
    Tab2()
}
