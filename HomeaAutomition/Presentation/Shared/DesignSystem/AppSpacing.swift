
// AppSpacing.swift
// HomeConnect – Premium Home Automation
//
// A centralized, 8‑point grid spacing system following Apple HIG.
// All spacing values should be referenced through AppSpacing.

import SwiftUI

/// The primary spacing system for the application.
/// All spacing constants are based on an 8‑point grid for visual consistency.
enum AppSpacing {
    // MARK: - Base Spacing Values (8‑point grid)
    /// 4 pt – Minimal spacing (tightest)
    static let xxxs: CGFloat = 4
    /// 8 pt – Very small spacing
    static let xxs: CGFloat = 8
    /// 12 pt – Small spacing
    static let xs: CGFloat = 12
    /// 16 pt – Medium spacing (standard for many UI elements)
    static let sm: CGFloat = 16
    /// 20 pt – Large spacing
    static let md: CGFloat = 20
    /// 24 pt – Extra large spacing
    static let lg: CGFloat = 24
    /// 32 pt – XX large spacing
    static let xl: CGFloat = 32
    /// 40 pt – XXX large spacing
    static let xxl: CGFloat = 40
    /// 48 pt – Large section spacing
    static let xxxl: CGFloat = 48
    /// 64 pt – Hero/header spacing
    static let hero: CGFloat = 64
    /// 80 pt – Very large spacing
    static let huge: CGFloat = 80
    /// 96 pt – Maximum spacing (full sections)
    static let max: CGFloat = 96
}

// MARK: - Convenience Layout Helpers
extension AppSpacing {
    /// Standard screen padding (horizontal)
    static let screenHorizontal: CGFloat = sm
    /// Standard screen padding (vertical)
    static let screenVertical: CGFloat = sm
    
    /// Padding for modal sheets
    static let modalPadding: CGFloat = lg
    
    /// Padding for cards
    static let cardPadding: CGFloat = sm
    /// Spacing between stacked cards
    static let cardStackSpacing: CGFloat = sm
    
    /// Section header spacing (top)
    static let sectionHeaderTop: CGFloat = md
    /// Section header spacing (bottom)
    static let sectionHeaderBottom: CGFloat = xs
    
    /// List row spacing
    static let listRowSpacing: CGFloat = xxs
    
    /// Stack spacing (VStack/HStack default)
    static let stackSpacing: CGFloat = sm
    /// Dense stack spacing (tight UI)
    static let stackSpacingDense: CGFloat = xxs
    /// Loose stack spacing (more breathing room)
    static let stackSpacingLoose: CGFloat = md
    
    /// Button content padding (horizontal)
    static let buttonHorizontalPadding: CGFloat = md
    /// Button content padding (vertical)
    static let buttonVerticalPadding: CGFloat = xs
    
    /// Navigation bar spacing
    static let navigationBarSpacing: CGFloat = sm
    
    /// Floating card padding (e.g., floating action buttons)
    static let floatingCardPadding: CGFloat = sm
    
    /// Hero section padding (large banners)
    static let heroSectionPadding: CGFloat = xl
    
    /// Safe area insets (use cautiously; prefer system safe area)
    static let safeAreaInset: CGFloat = 0 // handled by system
}

// MARK: - SwiftUI View Modifiers (optional but useful)
extension View {
    
    
    /// Applies modal sheet padding.
    func modalPadding() -> some View {
        self.padding(AppSpacing.modalPadding)
    }
}
