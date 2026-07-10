
// AppRadius.swift
// HomeConnect – Premium Home Automation
//
// A centralized corner radius system ensuring visual consistency across the app.
// All radius values should be referenced through AppRadius.

import SwiftUI

/// The primary corner radius system for the application.
/// Values follow an 8‑point grid scale where possible.
enum AppRadius {
    // MARK: - Base Radius Values
    /// 4 pt – Tiny radius (minimal rounding)
    static let tiny: CGFloat = 4
    
    /// 8 pt – Small radius (subtle rounding)
    static let small: CGFloat = 8
    
    /// 12 pt – Medium radius (standard for many UI elements)
    static let medium: CGFloat = 12
    
    /// 16 pt – Large radius (prominent rounding)
    static let large: CGFloat = 16
    
    /// 20 pt – Extra large radius (pill-like but not fully)
    static let extraLarge: CGFloat = 20
    
    /// 24 pt – Pill radius for large components
    static let pill: CGFloat = 24
    
    /// 28 pt – Rounded button or card style
    static let rounded: CGFloat = 28
    
    /// 32 pt – Very large rounding (soft containers)
    static let extraRounded: CGFloat = 32
    
    /// 40 pt – Maximum rounding before becoming a circle (for large views)
    static let max: CGFloat = 40
    
    // MARK: - Semantic Radiuses (Context‑based)
    /// Corner radius for standard cards
    static let card: CGFloat = medium
    
    /// Corner radius for buttons (primary, secondary)
    static let button: CGFloat = small
    
    /// Corner radius for modal sheets
    static let sheet: CGFloat = extraLarge
    
    /// Corner radius for dialog/popover backgrounds
    static let dialog: CGFloat = medium
    
    /// Corner radius for floating components (FAB, floating panels)
    static let floating: CGFloat = pill
    
    /// Corner radius for avatars and circular elements
    /// (Note: for true circles, use half the view's width/height instead)
    static let avatar: CGFloat = extraRounded
    
    /// Corner radius for status badges and chips
    static let badge: CGFloat = pill
}

// MARK: - SwiftUI View Modifier
extension View {
    /// Applies a corner radius using the `card` semantic radius.
    func cardCornerRadius() -> some View {
        self.cornerRadius(AppRadius.card)
    }
    
    /// Applies a corner radius using the `button` semantic radius.
    func buttonCornerRadius() -> some View {
        self.cornerRadius(AppRadius.button)
    }
    
    /// Applies a corner radius using the `sheet` semantic radius.
    func sheetCornerRadius() -> some View {
        self.cornerRadius(AppRadius.sheet)
    }
    
    /// Applies a custom radius from the system.
    /// - Parameter radius: One of the static constants from `AppRadius`.
    func radius(_ radius: CGFloat) -> some View {
        self.cornerRadius(radius)
    }
}

// MARK: - Usage Recommendations (Comments for developers)
/*
 
 Recommended Uses:
 
 - tiny (4):   Very small decorative elements, inner dividers.
 - small (8):  Buttons, small cards, input fields.
 - medium (12): Standard cards, list items, modal content.
 - large (16):  Primary cards, full‑screen containers.
 - extraLarge (20): Modal sheets, large panels.
 - pill (24):  Tabs, segmented controls, chips.
 - rounded (28): Floating action buttons, prominent CTAs.
 - extraRounded (32): Avatars, circular progress views.
 - max (40):   Large banners, hero images.
 
 For true circles, use `.clipShape(Circle())` instead of a fixed radius.
 
 Always prefer semantic constants (e.g., `AppRadius.card`) over
 literal values to maintain consistency.
 
 */
