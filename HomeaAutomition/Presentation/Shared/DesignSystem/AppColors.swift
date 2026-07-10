
// AppColors.swift
// HomeConnect - Premium Home Automation
//
// Centralized color system for the entire application.
// Supports both Dark and Light appearances with a cohesive, elegant palette.
// Designed for accessibility, scalability, and premium feel.

import SwiftUI
import UIKit

// MARK: - HEX Color Initializer
extension Color {
    /// Initialize a Color from a hex string (supports 3, 6, and 8 character formats)
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - App Colors
struct AppColors {
    // MARK: - Dynamic Color Helper
    private static func dynamicColor(dark: String, light: String) -> Color {
        Color(UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark ? UIColor(hex: dark) : UIColor(hex: light)
        })
    }

    private static func dynamicColor(dark: UIColor, light: UIColor) -> Color {
        Color(UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark ? dark : light
        })
    }
}

// MARK: - Backgrounds
extension AppColors {
    /// Primary application background (dark: 0A0E1A, light: F2F2F7)
    static let background = dynamicColor(dark: "0A0E1A", light: "F2F2F7")
    /// Secondary background (dark: 121828, light: FFFFFF)
    static let secondaryBackground = dynamicColor(dark: "121828", light: "FFFFFF")
    /// Elevated background (dark: 1A2035, light: F8F9FA)
    static let elevatedBackground = dynamicColor(dark: "1A2035", light: "F8F9FA")
    /// Sheet background (dark: 1A2035, light: FFFFFF)
    static let sheetBackground = dynamicColor(dark: "1A2035", light: "FFFFFF")
}

// MARK: - Surfaces
extension AppColors {
    /// Card surface (dark: 1A2035, light: FFFFFF)
    static let card = dynamicColor(dark: "1A2035", light: "FFFFFF")
    /// Secondary card surface (dark: 222A3E, light: F5F6FA)
    static let secondaryCard = dynamicColor(dark: "222A3E", light: "F5F6FA")
    /// Selected surface (dark: 2A3348, light: E5E9F0)
    static let selected = dynamicColor(dark: "2A3348", light: "E5E9F0")
    /// Pressed surface (dark: 2A3348, light: E5E9F0)
    static let pressed = dynamicColor(dark: "2A3348", light: "E5E9F0")
}

// MARK: - Borders
extension AppColors {
    /// Light border (dark: rgba(255,255,255,0.06), light: rgba(0,0,0,0.06))
    static let borderLight = dynamicColor(dark: UIColor.white.withAlphaComponent(0.06), light: UIColor.black.withAlphaComponent(0.06))
    /// Medium border (dark: rgba(255,255,255,0.12), light: rgba(0,0,0,0.12))
    static let borderMedium = dynamicColor(dark: UIColor.white.withAlphaComponent(0.12), light: UIColor.black.withAlphaComponent(0.12))
    /// Strong border (dark: rgba(255,255,255,0.2), light: rgba(0,0,0,0.2))
    static let borderStrong = dynamicColor(dark: UIColor.white.withAlphaComponent(0.2), light: UIColor.black.withAlphaComponent(0.2))
}

// MARK: - Text
extension AppColors {
    /// Primary text color (dark: white, light: black)
    static let primaryText = dynamicColor(dark: "#FFFFFF", light: "#000000")
    /// Secondary text color (dark: gray, light: dark gray)
    static let secondaryText = dynamicColor(dark: "#8E8E93", light: "#3C3C43")
    /// Tertiary text color (dark: light gray, light: medium gray)
    static let tertiaryText = dynamicColor(dark: "#6C6C70", light: "#6C6C70")
    /// Disabled text color (dark: rgba(255,255,255,0.3), light: rgba(0,0,0,0.3))
    static let disabledText = dynamicColor(dark: UIColor.white.withAlphaComponent(0.3), light: UIColor.black.withAlphaComponent(0.3))
}

// MARK: - Brand / Accent
extension AppColors {
    /// Premium accent color - a refined blue-cyan (dark: #2D9CDB, light: #007AFF)
    static let accent = dynamicColor(dark: "#2D9CDB", light: "#007AFF")
    /// Accent color with low opacity for backgrounds
    static let accentBackground = dynamicColor(
        dark: UIColor(hex: "#2D9CDB").withAlphaComponent(0.12),
        light: UIColor(hex: "#007AFF").withAlphaComponent(0.12)
    )
    /// Accent color for pressed states
    static let accentPressed = dynamicColor(dark: "#1A7BBF", light: "#0055CC")
}

// MARK: - Status Colors
extension AppColors {
    // Success
    static let success = dynamicColor(dark: "#34C759", light: "#34C759")
    static let successBackground = dynamicColor(
        dark: UIColor(hex: "#34C759").withAlphaComponent(0.15),
        light: UIColor(hex: "#34C759").withAlphaComponent(0.12)
    )

    // Warning
    static let warning = dynamicColor(dark: "#FF9500", light: "#FF9500")
    static let warningBackground = dynamicColor(
        dark: UIColor(hex: "#FF9500").withAlphaComponent(0.15),
        light: UIColor(hex: "#FF9500").withAlphaComponent(0.12)
    )

    // Error
    static let error = dynamicColor(dark: "#FF3B30", light: "#FF3B30")
    static let errorBackground = dynamicColor(
        dark: UIColor(hex: "#FF3B30").withAlphaComponent(0.15),
        light: UIColor(hex: "#FF3B30").withAlphaComponent(0.12)
    )

    // Information
    static let info = dynamicColor(dark: "#5AC8FA", light: "#5AC8FA")
    static let infoBackground = dynamicColor(
        dark: UIColor(hex: "#5AC8FA").withAlphaComponent(0.15),
        light: UIColor(hex: "#5AC8FA").withAlphaComponent(0.12)
    )

    // Connecting
    static let connecting = dynamicColor(dark: "#FF9500", light: "#FF9500")
    static let connectingBackground = dynamicColor(
        dark: UIColor(hex: "#FF9500").withAlphaComponent(0.15),
        light: UIColor(hex: "#FF9500").withAlphaComponent(0.12)
    )

    // Offline (muted gray)
    static let offline = dynamicColor(dark: "#8E8E93", light: "#8E8E93")
    static let offlineBackground = dynamicColor(
        dark: UIColor(hex: "#8E8E93").withAlphaComponent(0.15),
        light: UIColor(hex: "#8E8E93").withAlphaComponent(0.12)
    )

    // Updating
    static let updating = dynamicColor(dark: "#5AC8FA", light: "#5AC8FA")
    static let updatingBackground = dynamicColor(
        dark: UIColor(hex: "#5AC8FA").withAlphaComponent(0.15),
        light: UIColor(hex: "#5AC8FA").withAlphaComponent(0.12)
    )
}

// MARK: - Device Colors
extension AppColors {
    /// Light bulb – warm amber
    static let deviceLight = dynamicColor(dark: "#FBBF24", light: "#F59E0B")
    /// Lock – soft blue
    static let deviceLock = dynamicColor(dark: "#60A5FA", light: "#3B82F6")
    /// Sensor – soft green
    static let deviceSensor = dynamicColor(dark: "#34D399", light: "#10B981")
    /// Switch – soft purple
    static let deviceSwitch = dynamicColor(dark: "#A78BFA", light: "#8B5CF6")
    /// Thermostat – soft orange
    static let deviceThermostat = dynamicColor(dark: "#FB923C", light: "#F97316")
    /// Camera – soft pink
    static let deviceCamera = dynamicColor(dark: "#F472B6", light: "#EC4899")
    /// Unknown – muted gray
    static let deviceUnknown = dynamicColor(dark: "#9CA3AF", light: "#6B7280")

    // Background versions (very subtle)
    static let deviceLightBackground = deviceLight.opacity(0.12)
    static let deviceLockBackground = deviceLock.opacity(0.12)
    static let deviceSensorBackground = deviceSensor.opacity(0.12)
    static let deviceSwitchBackground = deviceSwitch.opacity(0.12)
    static let deviceThermostatBackground = deviceThermostat.opacity(0.12)
    static let deviceCameraBackground = deviceCamera.opacity(0.12)
    static let deviceUnknownBackground = deviceUnknown.opacity(0.12)
}

// MARK: - Interactive Colors
extension AppColors {
    // Primary Button
    static let primaryButton = accent
    static let primaryButtonBackground = accentBackground
    static let primaryButtonPressed = accentPressed

    // Secondary Button
    static let secondaryButton = dynamicColor(dark: "#2A3348", light: "#E5E9F0")
    static let secondaryButtonText = primaryText
    static let secondaryButtonPressed = dynamicColor(dark: "#3A4358", light: "#D5D9E0")

    // Destructive
    static let destructive = error
    static let destructiveBackground = errorBackground
    static let destructivePressed = dynamicColor(dark: "#CC2D2A", light: "#CC2D2A")

    // Disabled
    static let disabled = dynamicColor(dark: "#3A3A44", light: "#D1D1D6")
   

    // Focused (for keyboard navigation)
    static let focused = accent

    // Hover (future-proof)
    static let hover = dynamicColor(
        dark: UIColor.white.withAlphaComponent(0.05),
        light: UIColor.black.withAlphaComponent(0.05)
    )
}

// MARK: - Gradients
extension AppColors {
    /// Primary gradient (accent → deeper blue)
    static let primaryGradient = LinearGradient(
        colors: [accent, dynamicColor(dark: "#1A7BBF", light: "#0055CC")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    /// Success gradient (green → teal)
    static let successGradient = LinearGradient(
        colors: [success, dynamicColor(dark: "#28A745", light: "#28A745")],
        startPoint: .top,
        endPoint: .bottom
    )

    /// Background gradient (subtle dark to slightly lighter)
    static let backgroundGradient = LinearGradient(
        colors: [background, secondaryBackground],
        startPoint: .top,
        endPoint: .bottom
    )

    /// Hero gradient (for onboarding or highlights)
    static let heroGradient = LinearGradient(
        colors: [
            dynamicColor(dark: "#1A2035", light: "#F2F2F7"),
            dynamicColor(dark: "#0A0E1A", light: "#E5E5EA")
        ],
        startPoint: .top,
        endPoint: .bottom
    )
}

// MARK: - Shadows
extension AppColors {
    /// Card shadow (dark: black with alpha 0.2, light: black with alpha 0.08)
    static let cardShadow = dynamicColor(
        dark: UIColor.black.withAlphaComponent(0.2),
        light: UIColor.black.withAlphaComponent(0.08)
    )

    /// Floating shadow (for modals, sheets, etc.)
    static let floatingShadow = dynamicColor(
        dark: UIColor.black.withAlphaComponent(0.3),
        light: UIColor.black.withAlphaComponent(0.15)
    )

    /// Glow shadow (very subtle, for accent elements)
    static let glowShadow = dynamicColor(
        dark: UIColor(hex: "#2D9CDB").withAlphaComponent(0.15),
        light: UIColor(hex: "#007AFF").withAlphaComponent(0.08)
    )
}

// MARK: - Overlays
extension AppColors {
    /// Modal overlay (dark: rgba(0,0,0,0.5), light: rgba(0,0,0,0.3))
    static let modalOverlay = dynamicColor(
        dark: UIColor.black.withAlphaComponent(0.5),
        light: UIColor.black.withAlphaComponent(0.3)
    )

    /// Loading overlay (dark: rgba(0,0,0,0.6), light: rgba(0,0,0,0.4))
    static let loadingOverlay = dynamicColor(
        dark: UIColor.black.withAlphaComponent(0.6),
        light: UIColor.black.withAlphaComponent(0.4)
    )

    /// Selection overlay (used for checkmarks, selected states)
    static let selectionOverlay = accent

    /// Disabled overlay (dark: rgba(255,255,255,0.05), light: rgba(0,0,0,0.05))
    static let disabledOverlay = dynamicColor(
        dark: UIColor.white.withAlphaComponent(0.05),
        light: UIColor.black.withAlphaComponent(0.05)
    )
}

// MARK: - UIKit UIColor Extension for internal use
extension UIColor {
    convenience init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            red: CGFloat(r) / 255,
            green: CGFloat(g) / 255,
            blue: CGFloat(b) / 255,
            alpha: CGFloat(a) / 255
        )
    }
}
