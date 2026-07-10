//
//  Tab3.swift
//  HomeaAutomition
//
//  Created by Habishek on 15/05/26.
//
//
//  Tab3.swift
//  HomeaAutomition
//
//  Created by Habishek on 15/05/26.
//

import SwiftUI

// MARK: - Main Tab Container
struct Tab3: View {
    @State private var selectedTab = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            // Content views
            Group {
                switch selectedTab {
                case 0: DashboardView()
                case 1: ScannerView()
                case 2: BondedDevicesView()
                case 3: SettingsView()
                default: DashboardView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(AppColors.background)
            .animation(.easeInOut(duration: 0.2), value: selectedTab)

            // Custom tab bar (no activeColor argument)
            CustomTabBar(selectedTab: $selectedTab)
        }
        .ignoresSafeArea()
    }
}


// MARK: - Preview
#Preview {
    Tab3()
}
