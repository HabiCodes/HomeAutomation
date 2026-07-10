
// AppMaterials.swift
// HomeConnect – Premium Home Automation
//
// Centralized Material system for consistent blur and transparency effects.
// All materials should be referenced through AppMaterials.

import SwiftUI

/// The primary material system for the application.
/// Provides semantic materials for various UI contexts.
enum AppMaterials {
    
    // MARK: - Standard Materials (iOS 15+)
    /// Ultra‑thin material for subtle backgrounds (e.g., floating panels)
    static let ultraThin = AnyShapeStyle(.ultraThinMaterial)
    
    /// Thin material for secondary surfaces
    static let thin = AnyShapeStyle(.thinMaterial)
    
    /// Regular material for standard surfaces
    static let regular = AnyShapeStyle(.regularMaterial)
    
    /// Thick material for prominent surfaces
    static let thick = AnyShapeStyle(.thickMaterial)
    
    /// Ultra‑thick material for modal overlays
    static let ultraThick = AnyShapeStyle(.ultraThickMaterial)
    
    // MARK: - Semantic Materials (Context‑based)
    /// Material for standard cards and surfaces
    static let card = regular
    
    /// Material for modal sheets and popovers
    static let sheet = ultraThick
    
    /// Material for popups and tooltips
    static let popup = thick
    
    /// Material for overlay backgrounds (dimming)
    static let overlay = ultraThin
    
    /// Material for toolbar backgrounds
    static let toolbar = thin
    
    /// Material for navigation bars
    static let navigation = regular
    
    /// Material for floating action buttons and panels
    static let floating = ultraThin
    
    /// Subtle glass card material (very light blur)
    static let glass = thin
}

// MARK: - View Modifiers
extension View {
    /// Applies the card material with background color fallback.
    func cardMaterial() -> some View {
        self.background(AppMaterials.card)
            .background(AppColors.card)
    }
    
    /// Applies the sheet material with background color fallback.
    func sheetMaterial() -> some View {
        self.background(AppMaterials.sheet)
            .background(AppColors.sheetBackground)
    }
    
    /// Applies the popup material with background color fallback.
    func popupMaterial() -> some View {
        self.background(AppMaterials.popup)
            .background(AppColors.card)
    }
    
    /// Applies the floating material with background color fallback.
    func floatingMaterial() -> some View {
        self.background(AppMaterials.floating)
            .background(AppColors.secondaryBackground)
    }
    
    /// Applies the glass material (very subtle).
    func glassMaterial() -> some View {
        self.background(AppMaterials.glass)
            .background(AppColors.card.opacity(0.8))
    }
    
    /// Applies a custom material with background fallback.
    /// - Parameter material: The material style to apply.
    func material(_ material: AnyShapeStyle) -> some View {
        self.background(material)
            .background(AppColors.card)
    }
}

// MARK: - Material Background View (Alternative API)
struct MaterialBackground<Content: View>: View {
    let material: AnyShapeStyle
    let content: Content
    
    init(material: AnyShapeStyle = AppMaterials.card, @ViewBuilder content: () -> Content) {
        self.material = material
        self.content = content()
    }
    
    var body: some View {
        content
            .background(material)
            .background(AppColors.card)
    }
}

// MARK: - Usage Recommendations
/*
 
 // Example 1: Card with material
 VStack {
     Text("Device Card")
 }
 .cardMaterial()
 .cornerRadius(AppRadius.card)
 
 // Example 2: Floating panel
 VStack {
     Text("Floating Control")
 }
 .floatingMaterial()
 .cornerRadius(AppRadius.floating)
 
 // Example 3: Custom material
 VStack {
     Text("Custom Surface")
 }
 .material(AppMaterials.thin)
 .cornerRadius(AppRadius.medium)
 
 // Example 4: MaterialBackground (alternative API)
 MaterialBackground(material: AppMaterials.glass) {
     Text("Glass Card")
 }
 .cornerRadius(AppRadius.large)
 
 // Always provide a solid color fallback for older iOS versions
 // or when the material doesn't render as expected.
 
 // Use materials sparingly – they can reduce readability
 // if overused. Prefer solid colors for primary content.
 
 */

// MARK: - Preview
#Preview {
    VStack(spacing: AppSpacing.md) {
        Text("Card Material")
            .cardMaterial()
            .padding()
            .cornerRadius(AppRadius.medium)
        
        Text("Sheet Material")
            .sheetMaterial()
            .padding()
            .cornerRadius(AppRadius.medium)
        
        Text("Glass Material")
            .glassMaterial()
            .padding()
            .cornerRadius(AppRadius.medium)
    }
    .padding()
    .background(AppColors.background)
    .previewLayout(.sizeThatFits)
}
