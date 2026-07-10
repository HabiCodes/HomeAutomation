
// AppAnimations.swift
// HomeConnect – Premium Home Automation
//
// Centralized animation system for consistent, premium motion.
// All animations should be referenced through AppAnimations.

import SwiftUI

/// The primary animation system for the application.
/// Provides reusable animations, durations, and transitions.
enum AppAnimations {
    
    // MARK: - Durations (milliseconds)
    enum Duration {
        /// 100 ms – Instant, nearly imperceptible
        static let instant: Double = 0.10
        /// 150 ms – Very fast (micro‑interactions)
        static let veryFast: Double = 0.15
        /// 250 ms – Fast (standard feedback)
        static let fast: Double = 0.25
        /// 350 ms – Moderate (transitions)
        static let moderate: Double = 0.35
        /// 500 ms – Slow (noticeable animations)
        static let slow: Double = 0.50
        /// 700 ms – Very slow (hero animations)
        static let verySlow: Double = 0.70
    }
    
    // MARK: - Spring Animations
    /// Standard spring for most interactive components.
    /// - Returns: A spring animation with moderate stiffness and damping.
    static func spring() -> Animation {
        .spring(response: 0.35, dampingFraction: 0.8, blendDuration: 0.1)
    }
    
    /// Snappy spring – quick and responsive (for button taps).
    static func snappySpring() -> Animation {
        .spring(response: 0.25, dampingFraction: 0.7, blendDuration: 0)
    }
    
    /// Smooth spring – gentle and fluid (for transitions).
    static func smoothSpring() -> Animation {
        .spring(response: 0.45, dampingFraction: 0.9, blendDuration: 0.2)
    }
    
    /// Bouncy spring – minimal bounce (for playful but not childish feedback).
    static func bouncySpring() -> Animation {
        .spring(response: 0.4, dampingFraction: 0.6, blendDuration: 0.1)
    }
    
    // MARK: - Ease Curves
    /// Ease‑in‑out for standard fading and opacity transitions.
    static let easeInOut: Animation = .easeInOut(duration: Duration.moderate)
    
    /// Ease‑in for appearing elements.
    static let easeIn: Animation = .easeIn(duration: Duration.fast)
    
    /// Ease‑out for disappearing elements.
    static let easeOut: Animation = .easeOut(duration: Duration.fast)
    
    /// Linear for continuous, non‑eased animations (e.g., progress).
    static let linear: Animation = .linear(duration: Duration.slow)
    
    // MARK: - Semantic Animations
    /// Animation for button press (scale down).
    static let buttonPress: Animation = snappySpring()
    
    /// Animation for card press (light scale or elevation).
    static let cardPress: Animation = spring()
    
    /// Animation for page transitions (navigation).
    static let pageTransition: Animation = smoothSpring()
    
    /// Animation for toggling a device state.
    static let deviceToggle: Animation = spring()
    
    /// Animation for status updates (e.g., online/offline change).
    static let statusUpdate: Animation = easeInOut
    
    /// Animation for loading spinners or progress.
    static let loading: Animation = linear.repeatForever(autoreverses: false)
    
    /// Animation for modal sheet presentation.
    static let modalPresentation: Animation = smoothSpring()
    
    /// Animation for a success confirmation.
    static let success: Animation = bouncySpring()
    
    /// Animation for warning or error feedback.
    static let warning: Animation = spring()
    static let error: Animation = spring()
    
    // MARK: - Transitions
    /// Fade transition for appearing/disappearing.
    static let fadeTransition = AnyTransition.opacity.animation(easeInOut)
    
    /// Scale transition (pop effect) combined with opacity.
    static let scaleTransition = AnyTransition.scale(scale: 0.92)
        .combined(with: .opacity)
        .animation(spring())
    
    /// Slide transition for modal or sheet presentation.
    static let slideTransition = AnyTransition.move(edge: .bottom)
        .combined(with: .opacity)
        .animation(smoothSpring())
    
    /// Custom transition for device state toggles.
    static let deviceStateTransition = AnyTransition.asymmetric(
        insertion: .scale(scale: 0.8).combined(with: .opacity),
        removal: .scale(scale: 0.9).combined(with: .opacity)
    ).animation(deviceToggle)
}

// MARK: - SwiftUI View Modifiers
extension View {
    /// Applies a standard tap animation (scale effect).
    func standardTapAnimation() -> some View {
        self.scaleEffect(0.94)
            .animation(AppAnimations.buttonPress, value: true)
    }
    
    /// Applies a card press animation (subtle scale).
    func cardPressAnimation() -> some View {
        self.scaleEffect(0.98)
            .animation(AppAnimations.cardPress, value: true)
    }
}

// MARK: - Usage Recommendations
/*
 // Button animation example:
 Button("Press") { }
     .buttonStyle(ScaleButtonStyle()) // uses snappySpring internally
 
 // Transition usage:
 .transition(AppAnimations.fadeTransition)
 .animation(AppAnimations.easeInOut, value: someState)
 
 // Device toggle:
 withAnimation(AppAnimations.deviceToggle) {
     device.isOn.toggle()
 }
 
 // Loading spinner:
 Image(systemName: "arrow.triangle.2.circlepath")
     .rotationEffect(.degrees(isLoading ? 360 : 0))
     .animation(AppAnimations.loading, value: isLoading)
 
 Always prefer semantic animation names over raw numbers.
 */
