//
//  MainTabEffects.swift
//  HomeaAutomition
//
//  Created by Habishek on 15/05/26.
//

import Foundation

import SwiftUI
import CoreBluetooth
import Combine


// MARK: - Custom Tab Bar Replacement
struct CustomTabBar: View {
    @Binding var selectedTab: Int
    
    let tabs = [
        ("antenna.radiowaves.left.and.right", "Scanner", 0),
        ("link.circle.fill", "Bonded", 1),
        ("square.grid.2x2.fill", "Dashboard", 2),
        ("gearshape.fill", "Settings", 3)
    ]
    
    @State private var wavePhase: CGFloat = 0
    
    var body: some View {
  
        // Tab Bar Container Only
        ZStack {
            // Glassmorphic background
            RoundedRectangle(cornerRadius: 28)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(white: 0.1).opacity(0.7),
                            Color(white: 0.06).opacity(0.5)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            // Neon border glow
            RoundedRectangle(cornerRadius: 28)
                .stroke(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color.cyan.opacity(0.5),
                            Color.blue.opacity(0.3),
                            Color.purple.opacity(0.2),
                            Color.cyan.opacity(0.1)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.5
                )
            
            // Wave indicator under active tab
            VStack {
                Spacer()
                WaveIndicator(selectedTab: selectedTab, wavePhase: wavePhase)
                    .frame(height: 8)
                    .frame(maxWidth: .infinity)
                Spacer()
            }
            
            // Tab items
            HStack(spacing: 0) {
                ForEach(tabs, id: \.2) { icon, label, tag in
                    TabBarItem(
                        icon: icon,
                        label: label,
                        tag: tag,
                        isSelected: selectedTab == tag,
                        action: {
                            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                                selectedTab = tag
                            }
                        }
                    )
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(.vertical, 10)
            .padding(.horizontal, 6)
        }
        .frame(height: 70)
        .padding(.horizontal, 12)
        .padding(.vertical, 12)
        .onReceive(
            Timer.publish(every: 0.016, on: .main, in: .common).autoconnect()
        ) { _ in
            wavePhase = (wavePhase + 0.08).truncatingRemainder(dividingBy: .pi * 2)
        }
    }
}

// MARK: - Wave Indicator
struct WaveIndicator: View {
    let selectedTab: Int
    let wavePhase: CGFloat
    
    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let tabCount: CGFloat = 4
            let tabWidth = width / tabCount
            let selectedIndex = CGFloat(selectedTab)
            let centerX = (selectedIndex + 0.5) * tabWidth
            ZStack {
                // Animated wave shape
                WavePath(phase: wavePhase, centerX: centerX, screenWidth: width)
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color.cyan.opacity(0.4),
                                Color.blue.opacity(0.3),
                                Color.purple.opacity(0.2)
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            .allowsHitTesting(false)
        }
    }
}

// MARK: - Wave Path Shape
struct WavePath: Shape {
    let phase: CGFloat
    let centerX: CGFloat
    let screenWidth: CGFloat
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = 100
        let height = rect.height
        let startX = centerX - CGFloat(width / 2)
        
        path.move(to: CGPoint(x: startX, y: height / 2))
        
        for i in 0..<width {
            let x = startX + CGFloat(i)
            let normalizedX = CGFloat(i) / CGFloat(width)
            let waveAmount = sin((normalizedX * .pi) + phase) * 3 * (1 - abs(normalizedX - 0.5) * 2)
            let y = height / 2 + waveAmount
            path.addLine(to: CGPoint(x: x, y: y))
        }
        
        path.addLine(to: CGPoint(x: startX + CGFloat(width), y: height))
        path.addLine(to: CGPoint(x: startX, y: height))
        path.closeSubpath()
        
        return path
    }
}

// MARK: - Individual Tab Item
struct TabBarItem: View {
    let icon: String
    let label: String
    let tag: Int
    let isSelected: Bool
    let action: () -> Void
    
    @State private var isPressed = false
    @State private var glowIntensity: CGFloat = 0
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                ZStack {
                    // Holographic glow ring
                    if isSelected {
                        Circle()
                            .stroke(
                                AngularGradient(
                                    gradient: Gradient(colors: [
                                        .cyan,
                                        .blue,
                                        .purple,
                                        .cyan
                                    ]),
                                    center: .center
                                ),
                                lineWidth: 2
                            )
                            .frame(width: 48, height: 48)
                            .opacity(0.6)
                            .blur(radius: 0.5)
                            .scaleEffect(1.15 + sin(Date().timeIntervalSince1970 * 2) * 0.08)
                            .transition(.scale)
                    }
                    
                    // Icon with neon glow
                    Image(systemName: icon)
                        .font(.system(size: isSelected ? 22 : 20, weight: .semibold))
                        .foregroundColor(isSelected ? .cyan : .gray)
                        .shadow(color: isSelected ? Color.cyan.opacity(0.8) : .clear, radius: isSelected ? 12 : 0)
                        .scaleEffect(isSelected ? 1.15 : 1.0)
                        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
                    
                    // Ripple on press
                    if isPressed {
                        Circle()
                            .stroke(Color.cyan.opacity(0.4), lineWidth: 2)
                            .frame(width: 56, height: 56)
                            .scaleEffect(1.5)
                            .opacity(0)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                .frame(height: 48)
                
                Text(label)
                    .font(.system(size: isSelected ? 11 : 9.5, weight: .semibold, design: .rounded))
                    .foregroundColor(isSelected ? .cyan : .gray)
                    .lineLimit(1)
                    .opacity(isSelected ? 1 : 0.7)
                    .animation(.easeInOut(duration: 0.2), value: isSelected)
            }
        }
        .pressEvents(onPress: { isPressed = true }, onRelease: { isPressed = false })
        .onChange(of: isSelected) { _, newValue in
            if newValue {
                triggerBreathing()
            }
        }
    }
    
    private func triggerBreathing() {
        glowIntensity = 1.0
        withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
            glowIntensity = 0.4
        }
    }
}

// MARK: - Press Events Modifier
extension View {
    func pressEvents(onPress: @escaping () -> Void, onRelease: @escaping () -> Void) -> some View {
        modifier(PressEventsModifier(onPress: onPress, onRelease: onRelease))
    }
}
struct PressEventsModifier: ViewModifier {
    let onPress: () -> Void
    let onRelease: () -> Void
    
    func body(content: Content) -> some View {
        content
            .simultaneousGesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in
                        onPress()
                    }
                    .onEnded { _ in
                        onRelease()
                    }
                
            )
        
    }
    
}

