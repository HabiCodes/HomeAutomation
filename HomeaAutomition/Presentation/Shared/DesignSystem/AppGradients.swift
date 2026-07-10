
// AppGradients.swift
// HomeConnect – Premium Home Automation
//
// Centralized gradient system for elegant and subtle visual depth.
// All gradients use AppColors and adapt to Light/Dark mode automatically.

import SwiftUI

/// Primary gradient system for the application.
/// All gradients should be subtle, elegant, and enhance the UI without distraction.
enum AppGradients {
    
    // MARK: - Semantic Gradients (Linear)
    /// Primary accent gradient (light to slightly deeper accent).
    static let primary = LinearGradient(
        colors: [
            AppColors.accent,
            AppColors.accentPressed
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    /// Secondary gradient (surface to card, subtle depth).
    static let secondary = LinearGradient(
        colors: [
            AppColors.secondaryBackground,
            AppColors.card
        ],
        startPoint: .top,
        endPoint: .bottom
    )
    
    /// Background gradient (gentle elevation from background to secondary).
    static let background = LinearGradient(
        colors: [
            AppColors.background,
            AppColors.secondaryBackground
        ],
        startPoint: .top,
        endPoint: .bottom
    )
    
    /// Surface gradient (for cards with light elevation).
    static let surface = LinearGradient(
        colors: [
            AppColors.card,
            AppColors.secondaryBackground
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    /// Hero gradient (for large banners, subtle and welcoming).
    static let hero = LinearGradient(
        colors: [
            AppColors.elevatedBackground,
            AppColors.background
        ],
        startPoint: .top,
        endPoint: .bottom
    )
    
    /// Accent gradient (enhanced accent for highlights).
    static let accent = LinearGradient(
        colors: [
            AppColors.accent,
            AppColors.accentPressed
        ],
        startPoint: .top,
        endPoint: .bottom
    )
    
    /// Success gradient (positive feedback).
    static let success = LinearGradient(
        colors: [
            AppColors.success,
            AppColors.success.opacity(0.7)
        ],
        startPoint: .top,
        endPoint: .bottom
    )
    
    /// Warning gradient (attention‑grabbing but not alarming).
    static let warning = LinearGradient(
        colors: [
            AppColors.warning,
            AppColors.warning.opacity(0.7)
        ],
        startPoint: .top,
        endPoint: .bottom
    )
    
    /// Error gradient (critical feedback).
    static let error = LinearGradient(
        colors: [
            AppColors.error,
            AppColors.error.opacity(0.7)
        ],
        startPoint: .top,
        endPoint: .bottom
    )
    
    // MARK: - Device-Type Gradients
    /// Lighting gradient (warm, inviting).
    static let lighting = LinearGradient(
        colors: [
            Color.yellow,
            Color.yellow.opacity(0.5)
        ],
        startPoint: .top,
        endPoint: .bottom
    )
    
    /// Security gradient (calm, trustworthy).
    static let security = LinearGradient(
        colors: [
            AppColors.deviceLock,
            AppColors.deviceLock.opacity(0.6)
        ],
        startPoint: .top,
        endPoint: .bottom
    )
    
    /// Climate gradient (cool and fresh).
    static let climate = LinearGradient(
        colors: [
            AppColors.deviceThermostat,
            AppColors.deviceThermostat.opacity(0.6)
        ],
        startPoint: .top,
        endPoint: .bottom
    )
    
    /// Automation gradient (modern and efficient).
    static let automation = LinearGradient(
        colors: [
            AppColors.accent,
            AppColors.deviceSwitch.opacity(0.7)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    // MARK: - Premium Card Gradient (subtle shimmer)
    static let premiumCard = LinearGradient(
        colors: [
            AppColors.card,
            AppColors.card.opacity(0.9)
        ],
        startPoint: .top,
        endPoint: .bottom
    )
    
    // MARK: - Radial Gradients (for depth and focal points)
    /// Subtle radial highlight (for overlays).
    static let radialHighlight = RadialGradient(
        colors: [
            AppColors.accent.opacity(0.08),
            AppColors.accent.opacity(0.0)
        ],
        center: .center,
        startRadius: 0,
        endRadius: 120
    )
    
    /// Light source (for hero elements).
    static let lightSource = RadialGradient(
        colors: [
            AppColors.primaryText.opacity(0.05),
            AppColors.primaryText.opacity(0.0)
        ],
        center: .top,
        startRadius: 0,
        endRadius: 200
    )
    
    // MARK: - Angular Gradient (for circular progress, dials)
    /// Subtle angular gradient for dials or circular indicators.
    static let angularAccent = AngularGradient(
        colors: [
            AppColors.accent,
            AppColors.accentPressed,
            AppColors.accent
        ],
        center: .center,
        startAngle: .zero,
        endAngle: .degrees(360)
    )
    
    /// Angular success (for completion rings).
    static let angularSuccess = AngularGradient(
        colors: [
            AppColors.success,
            AppColors.success.opacity(0.6),
            AppColors.success
        ],
        center: .center,
        startAngle: .zero,
        endAngle: .degrees(360)
    )
}

// MARK: - Convenience View Modifier
extension View {
    /// Applies the primary gradient as a background.
    func primaryGradient() -> some View {
        self.background(AppGradients.primary)
    }
    
    /// Applies the hero gradient as a background.
    func heroGradient() -> some View {
        self.background(AppGradients.hero)
    }
    
    /// Applies a subtle surface gradient background.
    func surfaceGradient() -> some View {
        self.background(AppGradients.surface)
    }
}

// MARK: - Usage Recommendations
/*
 // Example 1: Button with gradient
 Button("Start") { }
     .primaryGradient()
     .cornerRadius(AppRadius.button)
 
 // Example 2: Hero banner
 VStack {
     Text("Welcome Home")
 }
 .heroGradient()
 .frame(height: 200)
 
 // Example 3: Card with subtle gradient
 VStack {
     Text("Premium Card")
 }
 .surfaceGradient()
 .cornerRadius(AppRadius.card)
 
 // Example 4: Radial highlight overlay
 Circle()
     .fill(AppGradients.radialHighlight)
     .frame(width: 200, height: 200)
 
 // All gradients adapt to Light/Dark mode because they use AppColors,
 // which are dynamic. Use them sparingly to maintain elegance.
 */
