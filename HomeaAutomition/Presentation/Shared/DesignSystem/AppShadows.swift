// AppShadows.swift
// HomeConnect – Premium Home Automation
//
// Centralized shadow system for subtle depth and visual hierarchy.
// All shadows should be applied through AppShadows for consistency.

import SwiftUI

/// Defines a semantic shadow style with customizable parameters.
struct AppShadowStyle {
    let color: Color
    let radius: CGFloat
    let x: CGFloat
    let y: CGFloat
    
    /// Applies this shadow to a view.
    func apply(to view: some View) -> some View {
        view.shadow(color: color, radius: radius, x: x, y: y)
    }
}

/// Central registry of all shadow styles used throughout the application.
enum AppShadows {
    
    // MARK: - Base Shadow Styles
    /// No shadow (clear).
    static let none = AppShadowStyle(
        color: .clear,
        radius: 0,
        x: 0,
        y: 0
    )
    
    /// Extra small shadow (subtle separation).
    static let extraSmall = AppShadowStyle(
        color: AppColors.cardShadow,
        radius: 2,
        x: 0,
        y: 1
    )
    
    /// Small shadow (light elevation).
    static let small = AppShadowStyle(
        color: AppColors.cardShadow,
        radius: 4,
        x: 0,
        y: 2
    )
    
    /// Medium shadow (standard card elevation).
    static let medium = AppShadowStyle(
        color: AppColors.cardShadow,
        radius: 8,
        x: 0,
        y: 4
    )
    
    /// Large shadow (prominent elevation).
    static let large = AppShadowStyle(
        color: AppColors.cardShadow,
        radius: 12,
        x: 0,
        y: 6
    )
    
    /// Floating shadow (for floating elements like FABs).
    static let floating = AppShadowStyle(
        color: AppColors.floatingShadow,
        radius: 12,
        x: 0,
        y: 8
    )
    
    // MARK: - Semantic Shadows (Context-Based)
    /// Shadow for standard cards (e.g., device cards, stat cards).
    static let card = extraSmall
    
    /// Shadow for elevated cards (e.g., highlighted cards, premium cards).
    static let cardElevated = small
    
    /// Shadow for dashboard cards (slightly more prominence).
    static let dashboardCard = small
    
    /// Shadow for device cards (consistent with card).
    static let deviceCard = extraSmall
    
    /// Shadow for buttons (pressed state uses less shadow).
    static let button = extraSmall
    static let buttonPressed = none
    static let buttonFloating = floating
    
    /// Shadow for navigation bars.
    static let navigation = extraSmall
    
    /// Shadow for toolbars.
    static let toolbar = extraSmall
    
    /// Shadow for sheets (bottom sheets, modals).
    static let sheet = large
    
    /// Shadow for popovers and context menus.
    static let popover = medium
    
    /// Shadow for dialogs and alerts.
    static let dialog = medium
    
    /// Shadow for toasts and notifications.
    static let toast = floating
    
    /// Shadow for bottom sheets.
    static let bottomSheet = large
    
    /// Shadow for search bars and input fields.
    static let searchBar = extraSmall
    static let inputField = extraSmall
    
    /// Shadow for section headers.
    static let sectionHeader = none
    
    /// Shadow for floating action buttons.
    static let floatingActionButton = floating
    
    /// Shadow for status cards (security, climate, etc.).
    static let statusCard = extraSmall
    
    /// Shadow for quick action cards.
    static let quickAction = extraSmall
    
    /// Shadow for icon containers.
    static let iconContainer = extraSmall
    
    /// Shadow for focused elements (keyboard navigation).
    static let focused = medium
}

// MARK: - View Modifiers
extension View {
    /// Applies a custom shadow style.
    func shadow(_ style: AppShadowStyle) -> some View {
        style.apply(to: self)
    }
    
    /// Applies the extraSmall shadow.
    func shadowExtraSmall() -> some View {
        self.shadow(AppShadows.extraSmall)
    }
    
    /// Applies the small shadow.
    func shadowSmall() -> some View {
        self.shadow(AppShadows.small)
    }
    
    /// Applies the medium shadow.
    func shadowMedium() -> some View {
        self.shadow(AppShadows.medium)
    }
    
    /// Applies the large shadow.
    func shadowLarge() -> some View {
        self.shadow(AppShadows.large)
    }
    
    /// Applies the floating shadow.
    func shadowFloating() -> some View {
        self.shadow(AppShadows.floating)
    }
    
    // MARK: - Semantic Modifiers
    /// Applies the standard card shadow.
    func cardShadow() -> some View {
        self.shadow(AppShadows.card)
    }
    
    /// Applies the elevated card shadow.
    func cardElevatedShadow() -> some View {
        self.shadow(AppShadows.cardElevated)
    }
    
    /// Applies the dashboard card shadow.
    func dashboardCardShadow() -> some View {
        self.shadow(AppShadows.dashboardCard)
    }
    
    /// Applies the device card shadow.
    func deviceCardShadow() -> some View {
        self.shadow(AppShadows.deviceCard)
    }
    
    /// Applies the button shadow.
    func buttonShadow() -> some View {
        self.shadow(AppShadows.button)
    }
    
    /// Applies the floating button shadow.
    func floatingButtonShadow() -> some View {
        self.shadow(AppShadows.floatingActionButton)
    }
    
    /// Applies the sheet shadow.
    func sheetShadow() -> some View {
        self.shadow(AppShadows.sheet)
    }
    
    /// Applies the popover shadow.
    func popoverShadow() -> some View {
        self.shadow(AppShadows.popover)
    }
    
    /// Applies the toast shadow.
    func toastShadow() -> some View {
        self.shadow(AppShadows.toast)
    }
}

// MARK: - Usage Recommendations
/*
 // Example 1: Card with standard shadow
 VStack {
     Text("Device Card")
 }
 .cardShadow()
 .background(AppColors.card)
 .cornerRadius(AppRadius.card)
 
 // Example 2: Floating action button
 Button { } label: {
     Image(systemName: "plus")
 }
 .floatingButtonShadow()
 .frame(width: 56, height: 56)
 .background(AppColors.accent)
 .clipShape(Circle())
 
 // Example 3: Custom shadow style
 Text("Custom")
     .shadow(AppShadows.medium)
 
 // Example 4: Button with pressed shadow
 Button("Press") { }
     .buttonShadow()
     .scaleEffect(isPressed ? 0.96 : 1.0)
     .shadow(isPressed ? AppShadows.buttonPressed : AppShadows.button)
 
 // All shadows are centralized, adaptive, and consistent.
 // Prefer semantic modifiers (e.g., .cardShadow()) over raw styles.
 */
