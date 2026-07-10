
// AppLayout.swift
// HomeConnect – Premium Home Automation
//
// Centralized layout system for consistent sizing, spacing, and insets.
// All layout values should be referenced through AppLayout.

import SwiftUI

/// The primary layout system for the application.
/// Provides reusable constants and helpers for screen layout, padding, and sizing.
enum AppLayout {
    
    // MARK: - Screen Padding (Based on AppSpacing)
    /// Standard horizontal padding for screens.
    static let screenHorizontal: CGFloat = AppSpacing.sm
    /// Standard vertical padding for screens.
    static let screenVertical: CGFloat = AppSpacing.sm
    
    /// Compact horizontal padding (for tight spaces).
    static let compactHorizontal: CGFloat = AppSpacing.xs
    /// Compact vertical padding.
    static let compactVertical: CGFloat = AppSpacing.xs
    
    /// Wide horizontal padding (for large content areas).
    static let wideHorizontal: CGFloat = AppSpacing.md
    /// Wide vertical padding.
    static let wideVertical: CGFloat = AppSpacing.md
    
    // MARK: - Card Layout
    /// Standard card corner radius (from AppRadius).
    static let cardCornerRadius = AppRadius.card
    /// Standard card padding.
    static let cardPadding = AppSpacing.cardPadding
    /// Standard card spacing between elements.
    static let cardSpacing = AppSpacing.stackSpacing
    
    // MARK: - Section Spacing
    /// Spacing between sections in a scroll view.
    static let sectionSpacing = AppSpacing.md
    /// Spacing between section header and its content.
    static let sectionHeaderBottom = AppSpacing.xs
    
    // MARK: - Grid & List
    /// Default grid spacing (for LazyVGrid).
    static let gridSpacing = AppSpacing.sm
    /// List row spacing.
    static let listRowSpacing = AppSpacing.xxs
    /// List item padding.
    static let listItemPadding = AppSpacing.xs
    
    // MARK: - Navigation
    /// Navigation bar height (standard 44pt for most devices; we keep it semantic).
    static let navigationBarHeight: CGFloat = 44
    /// Toolbar height (standard).
    static let toolbarHeight: CGFloat = 44
    /// Header height (for large title).
    static let headerHeight: CGFloat = 52
    /// Footer height (for bottom content).
    static let footerHeight: CGFloat = 44
    
    // MARK: - Floating Elements
    /// Padding around floating action buttons.
    static let floatingButtonPadding = AppSpacing.md
    /// Bottom inset for floating button from safe area.
    static let floatingButtonBottomInset = AppSpacing.lg
    
    // MARK: - Modal & Sheets
    /// Inset for bottom sheets (padding from screen edges).
    static let sheetInsets = AppSpacing.sm
    /// Modal horizontal padding.
    static let modalPadding = AppSpacing.lg
    /// Maximum width for modal content (to avoid stretching on large screens).
    static let modalMaxWidth: CGFloat = 500
    
    // MARK: - Content Width
    /// Maximum content width for readable line lengths (recommended 45-75 characters).
    static let maxContentWidth: CGFloat = 600
    
    /// Standard card width (for grid layouts, will fill flexible).
    static let cardWidth: CGFloat = .infinity
    
    // MARK: - Device-specific Adjustments
    /// Returns whether the current device is iPad.
    static var isPad: Bool { UIDevice.current.userInterfaceIdiom == .pad }
    
    /// Returns whether the current device is in landscape orientation.
    static var isLandscape: Bool {
        let orientation = UIDevice.current.orientation
        return orientation.isLandscape
    }
    
    /// Returns the appropriate horizontal padding for the current device and orientation.
    static var adaptiveHorizontalPadding: CGFloat {
        if isPad { return AppSpacing.md }
        if isLandscape { return AppSpacing.lg }
        return screenHorizontal
    }
}

// MARK: - View Modifiers for Layout
extension View {
    /// Applies standard screen padding (horizontal and vertical).
    func screenPadding() -> some View {
        self.padding(.horizontal, AppLayout.screenHorizontal)
            .padding(.vertical, AppLayout.screenVertical)
    }
    
    /// Applies compact padding (tight layout).
    func compactPadding() -> some View {
        self.padding(.horizontal, AppLayout.compactHorizontal)
            .padding(.vertical, AppLayout.compactVertical)
    }
    
    /// Applies wide padding (spacious layout).
    func widePadding() -> some View {
        self.padding(.horizontal, AppLayout.wideHorizontal)
            .padding(.vertical, AppLayout.wideVertical)
    }
    
    /// Applies adaptive padding based on device and orientation.
    func adaptivePadding() -> some View {
        self.padding(.horizontal, AppLayout.adaptiveHorizontalPadding)
            .padding(.vertical, AppLayout.screenVertical)
    }
    
    /// Applies standard card padding (for all edges).
    func cardPadding() -> some View {
        self.padding(AppLayout.cardPadding)
    }
    
    /// Applies standard section spacing between views.
    func sectionSpacing() -> some View {
        self.padding(.bottom, AppLayout.sectionSpacing)
    }
    
    /// Limits the content width to the maximum readable width.
    func maxContentWidth() -> some View {
        self.frame(maxWidth: AppLayout.maxContentWidth)
    }
    
    /// Centers the view horizontally with maximum content width.
    func centeredMaxContentWidth() -> some View {
        HStack {
            Spacer()
            self.maxContentWidth()
            Spacer()
        }
    }
}

// MARK: - Geometry Helpers (for dynamic sizing)
extension GeometryProxy {
    /// Returns the safe area insets.
    var safeAreaInsets: EdgeInsets {
        return self.safeAreaInsets
    }
    
    /// Returns the width of the content area (screen width minus safe area).
    var contentWidth: CGFloat {
        return self.size.width - self.safeAreaInsets.leading - self.safeAreaInsets.trailing
    }
    
    /// Returns the height of the content area (screen height minus safe area).
    var contentHeight: CGFloat {
        return self.size.height - self.safeAreaInsets.top - self.safeAreaInsets.bottom
    }
}

// MARK: - Layout Guides (for complex layouts)
struct LayoutGuides {
    /// A view that provides a standard horizontal separator line.
    static let separator: some View = Rectangle()
        .fill(AppColors.borderLight)
        .frame(height: 0.5)
        .padding(.horizontal, AppLayout.screenHorizontal)
    
    /// A view that adds a standard section header spacing.
    static let sectionSpacer = Spacer(minLength: AppLayout.sectionSpacing)
}

// MARK: - Usage Recommendations
/*
 
 // Example 1: Screen with padding
 VStack {
     Text("Content")
 }
 .screenPadding()
 
 // Example 2: Card with proper spacing
 VStack {
     Text("Card Title")
         .cardPadding()
 }
 .background(AppColors.card)
 .cornerRadius(AppLayout.cardCornerRadius)
 .shadow(color: AppColors.cardShadow, radius: 4, x: 0, y: 2)
 
 // Example 3: Adaptive content
 VStack {
     Text("Responsive content")
 }
 .adaptivePadding()
 
 // Example 4: Max width for readability
 VStack(alignment: .leading) {
     Text("Long text that should not be too wide.")
 }
 .centeredMaxContentWidth()
 
 // Example 5: Using GeometryProxy in a view
 GeometryReader { geometry in
     VStack {
         Text("Content width: \(geometry.contentWidth)")
     }
 }
 
 Always prefer AppLayout values over hardcoded numbers.
 
 */
