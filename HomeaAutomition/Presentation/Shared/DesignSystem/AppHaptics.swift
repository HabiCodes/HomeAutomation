// AppHaptics.swift
// HomeConnect – Premium Home Automation
//
// Centralized haptic feedback system using Apple's UIFeedbackGenerator APIs.
// All haptic interactions should be triggered through AppHaptics.

import UIKit

/// The primary haptic feedback system for the application.
/// Provides simple, unified access to all haptic feedback types.
enum AppHaptics {
    
    // MARK: - Generators (lazy, reused)
    private static let lightGenerator = UIImpactFeedbackGenerator(style: .light)
    private static let mediumGenerator = UIImpactFeedbackGenerator(style: .medium)
    private static let heavyGenerator = UIImpactFeedbackGenerator(style: .heavy)
    private static let selectionGenerator = UISelectionFeedbackGenerator()
    private static let notificationGenerator = UINotificationFeedbackGenerator()
    
    // MARK: - Preparation
    /// Prepares all generators for immediate feedback. Call during scrolling or before heavy interaction.
    static func prepareAll() {
        lightGenerator.prepare()
        mediumGenerator.prepare()
        heavyGenerator.prepare()
        selectionGenerator.prepare()
        notificationGenerator.prepare()
    }
    
    // MARK: - Selection
    /// Light feedback for selecting items (e.g., picking from a list).
    static func selection() {
        selectionGenerator.selectionChanged()
    }
    
    // MARK: - Impact Feedback
    /// Light impact (e.g., button press, small interaction).
    static func lightImpact() {
        lightGenerator.impactOccurred()
    }
    
    /// Medium impact (e.g., card selection, toggle).
    static func mediumImpact() {
        mediumGenerator.impactOccurred()
    }
    
    /// Heavy impact (e.g., significant action, confirmation).
    static func heavyImpact() {
        heavyGenerator.impactOccurred()
    }
    
    /// Custom impact intensity (0.0 - 1.0) using medium generator.
    static func impact(intensity: CGFloat) {
        guard intensity >= 0, intensity <= 1 else { return }
        mediumGenerator.impactOccurred(intensity: intensity)
    }
    
    // MARK: - Notification Feedback
    /// Success feedback (e.g., action completed).
    static func successNotification() {
        notificationGenerator.notificationOccurred(.success)
    }
    
    /// Warning feedback (e.g., action needs attention).
    static func warningNotification() {
        notificationGenerator.notificationOccurred(.warning)
    }
    
    /// Error feedback (e.g., action failed).
    static func errorNotification() {
        notificationGenerator.notificationOccurred(.error)
    }
    
    // MARK: - Semantic Actions (Context-Specific)
    /// Toggling a device on/off (medium impact).
    static func deviceToggle() {
        mediumImpact()
    }
    
    /// Device connected (success notification).
    static func deviceConnected() {
        successNotification()
    }
    
    /// Device disconnected (warning notification).
    static func deviceDisconnected() {
        warningNotification()
    }
    
    /// Device powered on (light impact).
    static func deviceOn() {
        lightImpact()
    }
    
    /// Device powered off (light impact).
    static func deviceOff() {
        lightImpact()
    }
    
    /// Lock action (heavy impact).
    static func lock() {
        heavyImpact()
    }
    
    /// Unlock action (medium impact).
    static func unlock() {
        mediumImpact()
    }
    
    /// Delete action (error notification + heavy impact).
    static func delete() {
        errorNotification()
        heavyImpact()
    }
    
    /// Favorite toggled (selection feedback).
    static func favorite() {
        selection()
    }
    
    // MARK: - Convenience for Common UI Interactions
    /// Button press (light impact).
    static func buttonPress() {
        lightImpact()
    }
    
    /// Card selection (medium impact).
    static func cardSelect() {
        mediumImpact()
    }
    
    /// Page transition (light impact).
    static func pageTransition() {
        lightImpact()
    }
    
    /// Successful form submission (success notification).
    static func formSubmit() {
        successNotification()
    }
    
    /// Form validation error (error notification).
    static func formError() {
        errorNotification()
    }
}
