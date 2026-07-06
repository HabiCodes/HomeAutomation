//
//  Settings.swift
//  HomeaAutomition
//
//  Created by Habishek on 07/05/26.
//

import Foundation
import SwiftUI
import CoreBluetooth




// MARK: - Settings View
//SettingsView.swift 

struct SettingsView: View {
    @ObservedObject private var bleManager = BLEManager.shared
    @AppStorage("autoConnect") var autoConnect = true
    @AppStorage("scanTimeout") var scanTimeout = 30.0
    @AppStorage("notifications") var notifications = true
    @AppStorage("darkMode") var darkMode = true
    @AppStorage("selectedTabType") private var selectedTabType = 0
    @State private var showTabPicker = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "0A0E1A").ignoresSafeArea()
                
                List {
                    // Bluetooth Section
                    Section {
                        SettingsRow(icon: "antenna.radiowaves.left.and.right", iconColor: .cyan, title: "Bluetooth Status") {
                            Text(bleManager.bluetoothState == .poweredOn ? "On" : "Off")
                                .foregroundColor(bleManager.bluetoothState == .poweredOn ? .green : .red)
                                .font(.subheadline)
                        }
                        
                        SettingsRow(icon: "arrow.triangle.2.circlepath", iconColor: .blue, title: "Auto Connect") {
                            Toggle("", isOn: $autoConnect)
                                .tint(.cyan)
                                .labelsHidden()
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            SettingsRow(icon: "timer", iconColor: .purple, title: "Scan Timeout: \(Int(scanTimeout))s") {
                                EmptyView()
                            }
                            Slider(value: $scanTimeout, in: 10...60, step: 5)
                                .tint(.purple)
                                .padding(.leading, 40)
                        }
                    } header: {
                        Text("Bluetooth")
                            .foregroundColor(.gray)
                    }
                    .listRowBackground(Color(hex: "141C2E"))
                    
                   
                    Section {
                        SettingsRow(icon: "bell.fill", iconColor: .orange, title: "Device Alerts") {
                            Toggle("", isOn: $notifications)
                                .tint(.cyan)
                                .labelsHidden()
                        }
                    } header: {
                        Text("Notifications")
                            .foregroundColor(.gray)
                    }
                    .listRowBackground(Color(hex: "141C2E"))
                    
                    // Bonded Devices Stats
                    Section {
                        SettingsRow(icon: "link.circle.fill", iconColor: .cyan, title: "Bonded Devices") {
                            Text("\(bleManager.bondedDevices.count)")
                                .foregroundColor(.gray)
                        }
                        
                        Button {
                            bleManager.bondedDevices.removeAll()
                        } label: {
                            SettingsRow(icon: "trash.fill", iconColor: .red, title: "Clear All Bonds") {
                                EmptyView()
                            }
                        }
                    } header: {
                        Text("Device Management")
                            .foregroundColor(.gray)
                    }
                    .listRowBackground(Color(hex: "141C2E"))
                    
                    Section {
                        
                        Button {
                            showTabPicker = true
                        } label: {
                            
                            SettingsRow(
                                icon: "gearshape.fill",
                                iconColor: .green,
                                title: "Change Tab Type"
                            ) {
                                Text(selectedTabType == 0 ? "Tab 1" : (selectedTabType == 1 ? "Tab 2" : "Tab 3"))
                                    .foregroundColor(.gray)
                            }
                        }
                        
                    } header: {
                        Text("Manage App")
                    }
                    .confirmationDialog(
                        "Select Tab Style",
                        isPresented: $showTabPicker
                    ) {
                        
                        Button("Tab 1") {
                            selectedTabType = 0
                        }
                        
                        Button("Tab 2") {
                            selectedTabType = 1
                        }
                        Button("Tab 3") {
                            selectedTabType = 2
                        }
                        
                        Button("Cancel", role: .cancel) { }
                    }
                    .listRowBackground(Color(hex: "141C2E"))
            
                    
                    
                    // About
                    Section {
                        SettingsRow(icon: "info.circle.fill", iconColor: .gray, title: "Version") {
                            Text("1.0.0")
                                .foregroundColor(.gray)
                        }
                        SettingsRow(icon: "homekit", iconColor: .cyan, title: "HomeConnect") {
                            Text("BLE Home Automation")
                                .foregroundColor(.gray)
                                .font(.caption)
                        }
                    } header: {
                        Text("About")
                            .foregroundColor(.gray)
                    }
                    .listRowBackground(Color(hex: "141C2E"))
                }
                .scrollContentBackground(.hidden)
                .background(Color(hex: "0A0E1A"))
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

// MARK: - Settings Row
struct SettingsRow<Content: View>: View {
    let icon: String
    let iconColor: Color
    let title: String
    let content: () -> Content
    
    init(icon: String, iconColor: Color, title: String, @ViewBuilder content: @escaping () -> Content) {
        self.icon = icon
        self.iconColor = iconColor
        self.title = title
        self.content = content
    }
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 7)
                    .fill(iconColor.opacity(0.2))
                    .frame(width: 30, height: 30)
                Image(systemName: icon)
                    .font(.system(size: 14))
                    .foregroundColor(iconColor)
            }
            Text(title)
                .foregroundColor(.white)
                .font(.subheadline)
            Spacer()
            content()
        }
    }
}




struct MonospacedButtonStyle: ButtonStyle {
  func makeBody(configuration: Configuration) -> some View {
    configuration.label
      .padding()
      .foregroundStyle(.tint)
      .background(.yellow, in: Capsule())
      .fontDesign(.monospaced)
  }
}

