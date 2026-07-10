
// AppTypography.swift
// HomeConnect – Premium Home Automation
//
// Centralized typography system following Apple's Human Interface Guidelines.
// All text styles support Dynamic Type for accessibility.

import SwiftUI

/// The primary typography system for the application.
/// All text should be styled using these semantic constants.
enum AppTypography {
    
    // MARK: - Base Text Styles (Apple HIG)
    /// Large Display – For hero sections and onboarding (`.largeTitle`)
    static let largeDisplay = Font.largeTitle.weight(.bold)
    /// Display – For primary screen titles (`.title`)
    static let display = Font.title.weight(.bold)
    /// Large Title – For section headers (`.title2`)
    static let largeTitle = Font.title2.weight(.bold)
    /// Title – For sub‑section headers (`.title3`)
    static let title = Font.title3.weight(.bold)
    /// Title 2 – For card titles and minor headers (`.headline`)
    static let title2 = Font.headline.weight(.semibold)
    /// Title 3 – For smaller headers (`.subheadline` with semibold)
    static let title3 = Font.subheadline.weight(.semibold)
    /// Headline – For important text (`.headline`)
    static let headline = Font.headline
    /// Subheadline – For secondary text (`.subheadline`)
    static let subheadline = Font.subheadline
    /// Body – For standard content (`.body`)
    static let body = Font.body
    /// Callout – For supplementary text (`.callout`)
    static let callout = Font.callout
    /// Footnote – For annotations (`.footnote`)
    static let footnote = Font.footnote
    /// Caption – For labels and metadata (`.caption`)
    static let caption = Font.caption
    /// Caption 2 – For small badges (`.caption2`)
    static let caption2 = Font.caption2
    
    // MARK: - Semantic Aliases (Context‑based)
    /// Primary screen title (e.g., "Dashboard")
    static let screenTitle = display
    /// Section header (e.g., "Lights", "Climate")
    static let sectionHeader = largeTitle
    /// Card title (e.g., device name)
    static let cardTitle = title2
    /// Standard body text
    static let bodyText = body
    /// Secondary body text (e.g., device status)
    static let secondaryText = subheadline
    /// Tertiary text (e.g., timestamps, minor info)
    static let tertiaryText = caption
    /// Small text (e.g., badge labels)
    static let badgeText = caption2.weight(.medium)
    /// Button label
    static let button = body.weight(.semibold)
    /// Navigation bar title
    static let navigationTitle = display
    /// Metric value (large number)
    static let metricValue = title.weight(.bold)
    /// Metric label (small description)
    static let metricLabel = caption
    /// Status badge text
    static let statusBadge = caption2.weight(.medium)
    /// Empty state title
    static let emptyStateTitle = largeTitle
    /// Empty state description
    static let emptyStateDescription = body
    /// Dialog/alert title
    static let dialogTitle = title
    /// Dialog message
    static let dialogMessage = body
}

// MARK: - SwiftUI View Modifier
extension View {
    /// Applies the screen title typography.
    func screenTitleStyle() -> some View {
        self.font(AppTypography.screenTitle)
    }
    
    /// Applies the section header typography.
    func sectionHeaderStyle() -> some View {
        self.font(AppTypography.sectionHeader)
    }
    
    /// Applies the card title typography.
    func cardTitleStyle() -> some View {
        self.font(AppTypography.cardTitle)
    }
    
    /// Applies the body text typography.
    func bodyTextStyle() -> some View {
        self.font(AppTypography.bodyText)
    }
    
    /// Applies the badge typography.
    func badgeTextStyle() -> some View {
        self.font(AppTypography.badgeText)
    }
    
    /// Applies the metric value typography.
    func metricValueStyle() -> some View {
        self.font(AppTypography.metricValue)
    }
}

// MARK: - Usage Recommendations
/*
 // Example usage:
 Text("Dashboard")
     .font(AppTypography.screenTitle)
 
 // Or via modifier:
 Text("Lights")
     .sectionHeaderStyle()
 
 // For custom weights/designs, use the base styles:
 Text("Custom")
     .font(AppTypography.headline.weight(.regular))
 
 All text automatically respects the user's Dynamic Type settings.
 */
