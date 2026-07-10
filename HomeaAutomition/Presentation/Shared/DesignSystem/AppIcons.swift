
// AppIcons.swift
// HomeConnect – Premium Home Automation
//
// Centralized SF Symbol mappings for consistent icon usage across the app.
// Never hardcode symbol names – always reference AppIcons.

import SwiftUI

/// Central registry of all SF Symbol names used throughout the application.
/// This enables easy icon replacement, consistent naming, and future custom asset support.
enum AppIcons {
    
    // MARK: - Navigation & Core
    static let home = "house.fill"
    static let dashboard = "square.grid.2x2.fill"
    static let devices = "ipad.and.iphone"
    static let bluetooth = "antenna.radiowaves.left.and.right"
    static let scanner = "viewfinder"
    static let rooms = "door.left.hand.open"
    static let automation = "play.circle.fill"
    static let settings = "gearshape.fill"
    static let profile = "person.circle.fill"
    static let notifications = "bell.fill"
    
    // MARK: - Actions
    static let search = "magnifyingglass"
    static let add = "plus.circle.fill"
    static let delete = "trash.fill"
    static let edit = "pencil"
    static let favorite = "star.fill"
    static let unfavorite = "star"
    static let connect = "link.circle.fill"
    static let disconnect = "xmark.circle.fill"
    static let share = "square.and.arrow.up"
    
    // MARK: - Status & Connectivity
    static let online = "checkmark.circle.fill"
    static let offline = "xmark.circle.fill"
    static let connecting = "clock.fill"
    static let updating = "arrow.triangle.2.circlepath"
    static let warning = "exclamationmark.triangle.fill"
    static let error = "exclamationmark.circle.fill"
    static let loading = "arrow.triangle.2.circlepath"
    static let success = "checkmark.circle.fill"
    static let battery = "battery.100"
    static let signal = "wifi"
    static let signalExcellent = "wifi"
    static let signalGood = "wifi"
    static let signalFair = "wifi.exclamationmark"
    static let signalPoor = "wifi.slash"
    
    // MARK: - Security
    static let lock = "lock.fill"
    static let unlock = "lock.open.fill"
    static let lockClosed = "lock.fill"
    static let lockOpen = "lock.open.fill"
    static let secure = "shield.fill"
    
    // MARK: - Device Types
    static let light = "lightbulb.fill"
    static let `switch` = "powerplug.fill"
    static let sensor = "sensor.fill"
    static let thermostat = "thermometer"
    static let camera = "video.fill"
    static let garage = "car.garage"
    static let curtain = "curtains"
    static let fan = "fan"
    static let outlet = "powerplug.fill"
    static let tv = "tv.fill"
    static let speaker = "speaker.wave.2.fill"
    static let airConditioner = "snowflake"
    static let unknown = "questionmark.circle.fill"
    
    // MARK: - Room & Environment
    static let livingRoom = "sofa.fill"
    static let bedroom = "bed.double.fill"
    static let kitchen = "fork.knife"
    static let bathroom = "drop.fill"
    static let garageIcon = "car.garage"
    static let garden = "leaf.fill"
    
    // MARK: - Climate
    static let temperature = "thermometer.medium"
    static let humidity = "humidity.fill"
    static let heating = "flame.fill"
    static let cooling = "snowflake"
    static let auto = "arrow.triangle.2.circlepath"
    
    // MARK: - Media
    static let play = "play.fill"
    static let pause = "pause.fill"
    static let stop = "stop.fill"
    static let volume = "speaker.wave.2.fill"
    
    // MARK: - Time
    static let clock = "clock"
    static let calendar = "calendar"
    static let history = "clock.arrow.circlepath"
    
    // MARK: - Utility
    static let checkmark = "checkmark"
    static let chevronRight = "chevron.right"
    static let chevronLeft = "chevron.left"
    static let chevronUp = "chevron.up"
    static let chevronDown = "chevron.down"
    static let info = "info.circle.fill"
    static let help = "questionmark.circle.fill"
    static let close = "xmark.circle.fill"
    static let menu = "line.horizontal.3"
    static let more = "ellipsis.circle.fill"
    static let refresh = "arrow.clockwise"
    static let sync = "arrow.triangle.2.circlepath"
    
    // MARK: - Device Power States
    static let powerOn = "power.circle.fill"
    static let powerOff = "power.circle"
    static let power = "power"
    
    // MARK: - Scene & Modes
    static let day = "sun.max.fill"
    static let night = "moon.fill"
    static let away = "figure.walk"
    static let homeMode = "house.fill"
    static let vacation = "beach.umbrella.fill"
    static let movie = "film.fill"
    static let reading = "book.fill"
    static let cooking = "fork.knife"
}

// MARK: - Convenience View Extensions
extension Image {
    /// Creates an Image using an AppIcons constant.
    init(icon: String) {
        self.init(systemName: icon)
    }
}

// MARK: - Usage Recommendations
/*
 // Example 1: Creating an icon
 Image(systemName: AppIcons.light)
     .foregroundColor(AppColors.accent)
 
 // Example 2: Using the convenience initializer
 Image(icon: AppIcons.lock)
     .foregroundColor(AppColors.success)
 
 // Example 3: Changing status icon
 Image(systemName: isConnected ? AppIcons.online : AppIcons.offline)
     .foregroundColor(isConnected ? AppColors.success : AppColors.secondaryText)
 
 // All icons are centralized – future symbol replacements or custom assets require only one change.
 */
