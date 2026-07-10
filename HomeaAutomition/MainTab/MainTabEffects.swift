//
//  MainTabEffects.swift
//  HomeaAutomition
//
//  Created by Habishek on 15/05/26.
//

import SwiftUI
import UIKit
import AudioToolbox

// MARK: - Haptics (System-aligned)
private enum Haptics {
    static func touch() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }
    static func commit() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred(intensity: 0.85)
    }
}

// MARK: - Spark Burst (Reward Particles)
private struct Spark: Identifiable {
    let id = UUID()
    let angle: Double
    var distance: CGFloat = 0
    var opacity: Double = 1
    var scale: CGFloat = 1
}

private struct SparkBurst: View {
    let trigger: Int
    let tint: Color

    @State private var sparks: [Spark] = []

    var body: some View {
        ZStack {
            ForEach(sparks) { spark in
                Circle()
                    .fill(tint)
                    .frame(width: 5, height: 5)
                    .offset(x: cos(spark.angle) * spark.distance,
                            y: sin(spark.angle) * spark.distance)
                    .opacity(spark.opacity)
                    .scaleEffect(spark.scale)
            }
        }
        .allowsHitTesting(false)
        .onChange(of: trigger) { _, newValue in
            guard newValue >= 0 else { return }
            fire()
        }
    }

    private func fire() {
        sparks = (0..<10).map { i in
            Spark(angle: (Double(i) / 10) * 2 * .pi + Double.random(in: -0.15...0.15))
        }
        withAnimation(.easeOut(duration: 0.55)) {
            for i in sparks.indices {
                sparks[i].distance = CGFloat.random(in: 22...32)
                sparks[i].opacity = 0
                sparks[i].scale = 0.2
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) {
            sparks.removeAll()
        }
    }
}

// MARK: - Custom Tab Bar (Production)
struct CustomTabBar: View {
    @Binding var selectedTab: Int
    @Namespace private var pillSpace
    @State private var burstTrigger = 0

    // Tab configuration – can be injected or hardcoded
    private let tabs: [(icon: String, title: String, tag: Int)] = [
        ("antenna.radiowaves.left.and.right", "Scanner", 0),
        ("link.circle.fill", "Bonded", 1),
        ("square.grid.2x2.fill", "Dashboard", 2),
        ("gearshape.fill", "Settings", 3)
    ]

    var body: some View {
        ZStack {
            // Glass background
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(.ultraThinMaterial)

            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(white: 0.08).opacity(0.75),
                            Color(white: 0.04).opacity(0.55)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            // Subtle neon edge
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [
                            AppColors.accent.opacity(0.5),
                            Color.blue.opacity(0.3),
                            Color.purple.opacity(0.25)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.2
                )

            HStack(spacing: 0) {
                ForEach(tabs, id: \.tag) { tab in
                    TabBarButton(
                        icon: tab.icon,
                        label: tab.title,
                        isSelected: selectedTab == tab.tag,
                        namespace: pillSpace,
                        burstTrigger: burstTrigger
                    ) {
                        guard selectedTab != tab.tag else { return }
                        Haptics.commit()
                        AudioServicesPlaySystemSound(1104) // iOS system tock
                        withAnimation(.interpolatingSpring(stiffness: 190, damping: 15)) {
                            selectedTab = tab.tag
                        }
                        burstTrigger += 1
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(.vertical, 10)
            .padding(.horizontal, 6)
        }
        .frame(height: 72)
        .padding(.horizontal, 12)
        .padding(.bottom, 12)
    }
}

// MARK: - Individual Tab Button
private struct TabBarButton: View {
    let icon: String
    let label: String
    let isSelected: Bool
    let namespace: Namespace.ID
    let burstTrigger: Int
    let action: () -> Void

    @State private var isPressed = false
    @State private var breathe: CGFloat = 1.0
    @State private var pillSquish: CGFloat = 1.0

    // MARK: - Body
    var body: some View {
        Button(action: action) {
            VStack(spacing: 5) {
                ZStack {
                    if isSelected {
                        // Liquid pill background
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [
                                        AppColors.accent.opacity(0.35),
                                        Color.purple.opacity(0.22)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .matchedGeometryEffect(id: "pill", in: namespace)
                            .frame(width: 56, height: 40)
                            .scaleEffect(x: 1, y: pillSquish, anchor: .bottom)
                            .shadow(color: AppColors.accent.opacity(0.35), radius: 8, y: 2)
                    }

                    // Icon
                    Image(systemName: icon)
                        .font(.system(size: isSelected ? 21 : 19, weight: .semibold))
                        .foregroundStyle(
                            isSelected
                            ? AnyShapeStyle(
                                LinearGradient(
                                    colors: [.white, AppColors.accent],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            : AnyShapeStyle(AppColors.secondaryText)
                        )
                        .symbolEffect(.bounce, value: isSelected)
                        .scaleEffect(isSelected ? breathe : 1.0)
                        .shadow(
                            color: isSelected ? AppColors.accent.opacity(0.7) : .clear,
                            radius: isSelected ? 10 : 0
                        )

                    SparkBurst(trigger: isSelected ? burstTrigger : -1, tint: AppColors.accent)
                }
                .frame(width: 56, height: 42)
                .scaleEffect(isPressed ? 0.88 : 1.0)

                // Label
                Text(label)
                    .font(.system(
                        size: isSelected ? 10.5 : 9,
                        weight: isSelected ? .bold : .medium,
                        design: .rounded
                    ))
                    .foregroundStyle(isSelected ? AppColors.accent : AppColors.secondaryText)
                    .opacity(isSelected ? 1 : 0.65)
            }
        }
        .buttonStyle(.plain)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    if !isPressed {
                        isPressed = true
                        Haptics.touch()
                    }
                }
                .onEnded { _ in isPressed = false }
        )
        .animation(.spring(response: 0.25, dampingFraction: 0.55), value: isPressed)
        .accessibilityLabel(label)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .onChange(of: isSelected) { _, selected in
            if selected {
                // Squash then spring back (liquid plop)
                pillSquish = 0.7
                withAnimation(.spring(response: 0.32, dampingFraction: 0.42)) {
                    pillSquish = 1.0
                }
                // Subtle breathing glow
                withAnimation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true)) {
                    breathe = 1.07
                }
            } else {
                breathe = 1.0
            }
        }
    }
}

// MARK: - Preview
#Preview {
    struct PreviewWrapper: View {
        @State private var selected = 0
        var body: some View {
            ZStack(alignment: .bottom) {
                Color(white: 0.05).ignoresSafeArea()
                CustomTabBar(selectedTab: $selected)
            }
        }
    }
    return PreviewWrapper()
}
