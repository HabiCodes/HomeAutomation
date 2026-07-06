//
//  Dashboard.swift
//  HomeaAutomition
//
//  Created by Habishek on 07/05/26.
//

import Foundation
import SwiftUI
import CoreBluetooth

struct DashboardView: View {
    @ObservedObject private var bleManager = BLEManager.shared
    @State private var lights = [
        SmartDevice(name: "Living Room", type: .light, isOn: true, value: 75),
        SmartDevice(name: "Bedroom", type: .light, isOn: false, value: 0),
        SmartDevice(name: "Kitchen", type: .light, isOn: true, value: 100),
    ]
    @State private var thermostatTemp: Double = 22
    @State private var lockLocked = true
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "0A0E1A").ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                       
                        welcomeHeader
                            .padding(.top, 4)
                        
                       
                        quickStats
                        
                      
                        sectionHeader("Lights", icon: "lightbulb.fill", color: .yellow)
                        lightsGrid
                        
                        // Thermostat section
                        sectionHeader("Climate", icon: "thermometer", color: .orange)
                        thermostatCard
                        
                        // Lock section
                        sectionHeader("Security", icon: "lock.fill", color: .blue)
                        lockCard
                        
                        Spacer(minLength: 30)
                    }
                    .padding(.horizontal)
                }
            }
            .navigationTitle("Dashboard")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    HStack(spacing: 4) {
                        Circle()
                            .fill(bleManager.bluetoothState == .poweredOn ? Color.green : Color.red)
                            .frame(width: 8, height: 8)
                        Text("BLE")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
            }
        }
    }
    
    private var welcomeHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Good \(timeOfDay)!")
                    .font(.title3)
                    .foregroundColor(.gray)
                Text("My Home")
                    .font(.largeTitle.bold())
                    .foregroundColor(.white)
            }
            Spacer()
            ZStack {
                Circle()
                    .fill(Color(hex: "141C2E"))
                    .frame(width: 50, height: 50)
                Image(systemName: "house.fill")
                    .font(.title2)
                    .foregroundColor(.cyan)
            }
        }
    }
    
    private var quickStats: some View {
        HStack(spacing: 12) {
            QuickStatCard(
                value: "\(lights.filter { $0.isOn }.count)/\(lights.count)",
                label: "Lights On",
                icon: "lightbulb.fill",
                color: .yellow
            )
            QuickStatCard(
                value: "\(Int(thermostatTemp))°C",
                label: "Temperature",
                icon: "thermometer",
                color: .orange
            )
            QuickStatCard(
                value: lockLocked ? "Locked" : "Open",
                label: "Front Door",
                icon: lockLocked ? "lock.fill" : "lock.open.fill",
                color: lockLocked ? .green : .red
            )
        }
    }
    
    private var lightsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            ForEach($lights) { $device in
                LightControlCard(device: $device)
            }
        }
    }
    
    private var thermostatCard: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Living Room")
                        .font(.headline)
                        .foregroundColor(.white)
                    Text("Auto mode")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                Spacer()
                Text("\(Int(thermostatTemp))°C")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(.orange)
            }
            
            Slider(value: $thermostatTemp, in: 16...30, step: 0.5)
                .tint(.orange)
            
            HStack {
                Text("16°C")
                    .font(.caption)
                    .foregroundColor(.gray)
                Spacer()
                Text("30°C")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .background(Color(hex: "141C2E"))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.orange.opacity(0.2), lineWidth: 1)
        )
    }
    
    private var lockCard: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(lockLocked ? Color.green.opacity(0.15) : Color.red.opacity(0.15))
                    .frame(width: 60, height: 60)
                Image(systemName: lockLocked ? "lock.fill" : "lock.open.fill")
                    .font(.title2)
                    .foregroundColor(lockLocked ? .green : .red)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Front Door")
                    .font(.headline)
                    .foregroundColor(.white)
                Text(lockLocked ? "Secured" : "Unlocked — tap to lock")
                    .font(.caption)
                    .foregroundColor(lockLocked ? .gray : .red)
            }
            
            Spacer()
            
            Toggle("", isOn: $lockLocked)
                .tint(.green)
                .labelsHidden()
        }
        .padding()
        .background(Color(hex: "141C2E"))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(lockLocked ? Color.green.opacity(0.2) : Color.red.opacity(0.3), lineWidth: 1)
        )
    }
    
    private func sectionHeader(_ title: String, icon: String, color: Color) -> some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(color)
            Text(title)
                .font(.headline)
                .foregroundColor(.white)
            Spacer()
        }
    }
    
    private var timeOfDay: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 { return "Morning" }
        else if hour < 17 { return "Afternoon" }
        else { return "Evening" }
    }
}

struct SmartDevice: Identifiable {
    let id = UUID()
    var name: String
    var type: BLEDevice.DeviceType
    var isOn: Bool
    var value: Double
}


struct LightControlCard: View {
    @Binding var device: SmartDevice
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "lightbulb.fill")
                    .foregroundColor(device.isOn ? .yellow : .gray)
                Spacer()
                Toggle("", isOn: $device.isOn)
                    .tint(.yellow)
                    .labelsHidden()
                    .scaleEffect(0.8)
            }
            
            Text(device.name)
                .font(.subheadline.bold())
                .foregroundColor(.white)
            
            if device.isOn {
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(Int(device.value))%")
                        .font(.caption)
                        .foregroundColor(.yellow)
                    Slider(value: $device.value, in: 0...100)
                        .tint(.yellow)
                }
            } else {
                Text("Off")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
        .padding(14)
        .background(
            device.isOn
            ? Color.yellow.opacity(0.1)
            : Color(hex: "141C2E")
        )
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(device.isOn ? Color.yellow.opacity(0.3) : Color.white.opacity(0.06), lineWidth: 1)
        )
    }
}

// MARK: - Quick Stat Card
struct QuickStatCard: View {
    let value: String
    let label: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .foregroundColor(color)
                .font(.title3)
            Text(value)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.white)
            Text(label)
                .font(.system(size: 9))
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(12)
        .background(Color(hex: "141C2E"))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
