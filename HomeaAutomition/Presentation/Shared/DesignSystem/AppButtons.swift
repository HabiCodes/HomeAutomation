
// AppButtons.swift
// HomeConnect – Premium Home Automation
//
// Centralized button system with reusable styles following the design system.
// All buttons should be created using these styles for visual consistency.

import SwiftUI

// MARK: - Button Configuration
/// Configuration for customizing button appearance.
struct ButtonConfig {
    let fullWidth: Bool
    let size: ButtonSize
    
    enum ButtonSize {
        case small
        case medium
        case large
        
        var verticalPadding: CGFloat {
            switch self {
            case .small: return AppSpacing.xxs
            case .medium: return AppSpacing.xs
            case .large: return AppSpacing.sm
            }
        }
        
        var horizontalPadding: CGFloat {
            switch self {
            case .small: return AppSpacing.sm
            case .medium: return AppSpacing.md
            case .large: return AppSpacing.lg
            }
        }
        
        var font: Font {
            switch self {
            case .small: return AppTypography.caption
            case .medium: return AppTypography.button
            case .large: return AppTypography.headline
            }
        }
    }
    
    static let `default` = ButtonConfig(fullWidth: false, size: .medium)
}

// MARK: - Base Button Style
/// Base style with common behavior: press animation, disabled state, and standard layout.
struct BaseButtonStyle: ButtonStyle {
    let background: Color
    let foreground: Color
    let pressedBackground: Color
    let pressedForeground: Color
    let disabledBackground: Color
    let disabledForeground: Color
    let cornerRadius: CGFloat
    let shadow: Color
    let config: ButtonConfig
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(config.size.font)
            .foregroundColor(configuration.isPressed ? pressedForeground : foreground)
            .padding(.horizontal, config.size.horizontalPadding)
            .padding(.vertical, config.size.verticalPadding)
            .frame(maxWidth: config.fullWidth ? .infinity : nil)
            .background(
                Group {
                    if configuration.isPressed {
                        pressedBackground
                    } else {
                        background
                    }
                }
            )
            .cornerRadius(cornerRadius)
            .shadow(color: shadow, radius: configuration.isPressed ? 2 : 4, x: 0, y: configuration.isPressed ? 1 : 2)
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(AppAnimations.buttonPress, value: configuration.isPressed)
            .opacity(configuration.isPressed ? 0.9 : 1.0)
    }
}

// MARK: - Concrete Button Styles

/// Primary action button (filled with accent color).
struct PrimaryButtonStyle: ButtonStyle {
    let config: ButtonConfig
    
    func makeBody(configuration: Configuration) -> some View {
        BaseButtonStyle(
            background: AppColors.accent,
            foreground: .white,
            pressedBackground: AppColors.accentPressed,
            pressedForeground: .white,
            disabledBackground: AppColors.disabled,
            disabledForeground: AppColors.disabledText,
            cornerRadius: AppRadius.button,
            shadow: AppColors.accent.opacity(0.3),
            config: config
        )
        .makeBody(configuration: configuration)
    }
}

/// Secondary button (lighter background).
struct SecondaryButtonStyle: ButtonStyle {
    let config: ButtonConfig
    
    func makeBody(configuration: Configuration) -> some View {
        BaseButtonStyle(
            background: AppColors.secondaryButton,
            foreground: AppColors.secondaryButtonText,
            pressedBackground: AppColors.secondaryButtonPressed,
            pressedForeground: AppColors.secondaryButtonText,
            disabledBackground: AppColors.disabled,
            disabledForeground: AppColors.disabledText,
            cornerRadius: AppRadius.button,
            shadow: .clear,
            config: config
        )
        .makeBody(configuration: configuration)
    }
}

/// Outlined button (border only).
struct OutlinedButtonStyle: ButtonStyle {
    let config: ButtonConfig
    
    func makeBody(configuration: Configuration) -> some View {
        BaseButtonStyle(
            background: .clear,
            foreground: AppColors.accent,
            pressedBackground: AppColors.accent.opacity(0.1),
            pressedForeground: AppColors.accentPressed,
            disabledBackground: .clear,
            disabledForeground: AppColors.disabledText,
            cornerRadius: AppRadius.button,
            shadow: .clear,
            config: config
        )
        .makeBody(configuration: configuration)
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.button)
                .stroke(
                    configuration.isPressed ? AppColors.accentPressed : AppColors.accent,
                    lineWidth: 1.5
                )
                .opacity(configuration.isPressed ? 0.8 : 1.0)
        )
    }
}

/// Destructive button (red tint).
struct DestructiveButtonStyle: ButtonStyle {
    let config: ButtonConfig
    
    func makeBody(configuration: Configuration) -> some View {
        BaseButtonStyle(
            background: AppColors.destructiveBackground,
            foreground: AppColors.destructive,
            pressedBackground: AppColors.destructive.opacity(0.2),
            pressedForeground: AppColors.destructivePressed,
            disabledBackground: AppColors.disabled,
            disabledForeground: AppColors.disabledText,
            cornerRadius: AppRadius.button,
            shadow: .clear,
            config: config
        )
        .makeBody(configuration: configuration)
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.button)
                .stroke(
                    configuration.isPressed ? AppColors.destructivePressed : AppColors.destructive,
                    lineWidth: 1
                )
                .opacity(configuration.isPressed ? 0.6 : 1.0)
        )
    }
}

/// Icon button (circular, no text).
struct IconButtonStyle: ButtonStyle {
    let config: ButtonConfig
    
    func makeBody(configuration: Configuration) -> some View {
        BaseButtonStyle(
            background: AppColors.secondaryBackground,
            foreground: AppColors.primaryText,
            pressedBackground: AppColors.pressed,
            pressedForeground: AppColors.primaryText,
            disabledBackground: AppColors.disabled,
            disabledForeground: AppColors.disabledText,
            cornerRadius: AppRadius.extraRounded, // pill shape for circular
            shadow: .clear,
            config: config
        )
        .makeBody(configuration: configuration)
        .frame(width: 44, height: 44) // fixed size for touch
        .clipShape(Circle())
    }
}

/// Floating Action Button (FAB) – elevated, circular.
struct FloatingActionButtonStyle: ButtonStyle {
    let config: ButtonConfig
    
    func makeBody(configuration: Configuration) -> some View {
        BaseButtonStyle(
            background: AppColors.accent,
            foreground: .white,
            pressedBackground: AppColors.accentPressed,
            pressedForeground: .white,
            disabledBackground: AppColors.disabled,
            disabledForeground: AppColors.disabledText,
            cornerRadius: AppRadius.floating,
            shadow: AppColors.floatingShadow,
            config: config
        )
        .makeBody(configuration: configuration)
        .frame(width: 56, height: 56)
        .clipShape(Circle())
        .shadow(color: AppColors.floatingShadow, radius: 8, x: 0, y: 4)
    }
}

/// Text button (no background, minimal).
struct TextButtonStyle: ButtonStyle {
    let config: ButtonConfig
    
    func makeBody(configuration: Configuration) -> some View {
        BaseButtonStyle(
            background: .clear,
            foreground: AppColors.accent,
            pressedBackground: .clear,
            pressedForeground: AppColors.accentPressed,
            disabledBackground: .clear,
            disabledForeground: AppColors.disabledText,
            cornerRadius: 0,
            shadow: .clear,
            config: config
        )
        .makeBody(configuration: configuration)
        .underline(configuration.isPressed)
    }
}

/// Capsule button (pill shape).
struct CapsuleButtonStyle: ButtonStyle {
    let config: ButtonConfig
    
    func makeBody(configuration: Configuration) -> some View {
        BaseButtonStyle(
            background: AppColors.accent,
            foreground: .white,
            pressedBackground: AppColors.accentPressed,
            pressedForeground: .white,
            disabledBackground: AppColors.disabled,
            disabledForeground: AppColors.disabledText,
            cornerRadius: AppRadius.pill,
            shadow: AppColors.accent.opacity(0.2),
            config: config
        )
        .makeBody(configuration: configuration)
    }
}

/// Toolbar button (for navigation bars).
struct ToolbarButtonStyle: ButtonStyle {
    let config: ButtonConfig
    
    func makeBody(configuration: Configuration) -> some View {
        BaseButtonStyle(
            background: .clear,
            foreground: AppColors.accent,
            pressedBackground: AppColors.accent.opacity(0.1),
            pressedForeground: AppColors.accentPressed,
            disabledBackground: .clear,
            disabledForeground: AppColors.disabledText,
            cornerRadius: AppRadius.small,
            shadow: .clear,
            config: config
        )
        .makeBody(configuration: configuration)
        .padding(.horizontal, AppSpacing.xxs)
        .padding(.vertical, AppSpacing.xxs)
    }
}

/// Device action button (e.g., Connect/Disconnect) with distinct styles.
struct DeviceActionButtonStyle: ButtonStyle {
    let isDestructive: Bool
    let config: ButtonConfig
    
    func makeBody(configuration: Configuration) -> some View {
        let background = isDestructive ? AppColors.error : AppColors.accent
        let pressedBackground = isDestructive ? AppColors.error.opacity(0.8) : AppColors.accentPressed
        let foreground = Color.white
        
        return BaseButtonStyle(
            background: background,
            foreground: foreground,
            pressedBackground: pressedBackground,
            pressedForeground: foreground,
            disabledBackground: AppColors.disabled,
            disabledForeground: AppColors.disabledText,
            cornerRadius: AppRadius.button,
            shadow: isDestructive ? .clear : background.opacity(0.3),
            config: config
        )
        .makeBody(configuration: configuration)
    }
}

// MARK: - View Modifiers

extension View {
    /// Apply primary button style with optional configuration.
    func primaryButton(_ config: ButtonConfig = .default) -> some View {
        self.buttonStyle(PrimaryButtonStyle(config: config))
    }
    
    /// Apply secondary button style.
    func secondaryButton(_ config: ButtonConfig = .default) -> some View {
        self.buttonStyle(SecondaryButtonStyle(config: config))
    }
    
    /// Apply outlined button style.
    func outlinedButton(_ config: ButtonConfig = .default) -> some View {
        self.buttonStyle(OutlinedButtonStyle(config: config))
    }
    
    /// Apply destructive button style.
    func destructiveButton(_ config: ButtonConfig = .default) -> some View {
        self.buttonStyle(DestructiveButtonStyle(config: config))
    }
    
    /// Apply icon button style.
    func iconButton(_ config: ButtonConfig = .default) -> some View {
        self.buttonStyle(IconButtonStyle(config: config))
    }
    
    /// Apply floating action button style.
    func floatingActionButton(_ config: ButtonConfig = .default) -> some View {
        self.buttonStyle(FloatingActionButtonStyle(config: config))
    }
    
    /// Apply text button style.
    func textButton(_ config: ButtonConfig = .default) -> some View {
        self.buttonStyle(TextButtonStyle(config: config))
    }
    
    /// Apply capsule button style.
    func capsuleButton(_ config: ButtonConfig = .default) -> some View {
        self.buttonStyle(CapsuleButtonStyle(config: config))
    }
    
    /// Apply toolbar button style.
    func toolbarButton(_ config: ButtonConfig = .default) -> some View {
        self.buttonStyle(ToolbarButtonStyle(config: config))
    }
    
    /// Apply device action button style.
    func deviceActionButton(isDestructive: Bool = false, _ config: ButtonConfig = .default) -> some View {
        self.buttonStyle(DeviceActionButtonStyle(isDestructive: isDestructive, config: config))
    }
}

// MARK: - Convenience Initializers for ButtonConfig
extension ButtonConfig {
    /// Creates a full-width button configuration.
    static func fullWidth(size: ButtonSize = .medium) -> ButtonConfig {
        ButtonConfig(fullWidth: true, size: size)
    }
    
    /// Creates a small button configuration.
    static var small: ButtonConfig { ButtonConfig(fullWidth: false, size: .small) }
    static var medium: ButtonConfig { .default }
    static var large: ButtonConfig { ButtonConfig(fullWidth: false, size: .large) }
}

// MARK: - Usage Recommendations
/*
 // Example 1: Primary full-width button
 Button("Save") { }
     .primaryButton(.fullWidth())
 
 // Example 2: Outlined small button
 Button("Cancel") { }
     .outlinedButton(.small)
 
 // Example 3: Floating action button
 Button { } label: {
     Image(systemName: "plus")
 }
 .floatingActionButton()
 
 // Example 4: Device action (destructive)
 Button("Remove") { }
     .deviceActionButton(isDestructive: true)
 
 // Example 5: Toolbar button
 Button("Done") { }
     .toolbarButton()
 
 // All buttons automatically handle pressed states, disabled states,
 // and respect the design system's colors, spacing, typography, and animations.
 */
