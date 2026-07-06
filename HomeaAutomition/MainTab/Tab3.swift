//
//  Tab3.swift
//  HomeaAutomition
//
//  Created by Habishek on 15/05/26.
//

import SwiftUI

struct Tab3: View {
    
    @State private var selectedTab = 0
    
    private let backgroundColor = Color(hex: "0B0B0F")
    private let tabBarColor = Color(hex: "1A1B20")
    private let activeColor = Color(hex: "F6C344")
    
    var body: some View {
        
        ZStack(alignment: .bottom) {
            
            // MARK: - Screens
            
            Group {
                switch selectedTab {
                    
                case 0:
                    DashboardView()
                    
                case 1:
                    ScannerView()
                    
                case 2:
                    BondedDevicesView()
                    
                case 3:
                    SettingsView()
                    
                default:
                    DashboardView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(backgroundColor)
            
            
            // MARK: - Luxury Floating TabBar
            
            HStack(spacing: 0) {
                
                tabButton(
                    index: 0,
                    icon: "house.fill",
                    title: "Home"
                )
                
                tabButton(
                    index: 1,
                    icon: "dot.radiowaves.left.and.right",
                    title: "Scanner"
                )
                
                tabButton(
                    index: 2,
                    icon: "link.circle.fill",
                    title: "Devices"
                )
                
                tabButton(
                    index: 3,
                    icon: "gearshape.fill",
                    title: "Settings"
                )
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 14)
            .background(
                ZStack {
                    
                    RoundedRectangle(cornerRadius: 34)
                        .fill(tabBarColor)
                    
                    RoundedRectangle(cornerRadius: 34)
                        .stroke(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.12),
                                    Color.clear
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            ),
                            lineWidth: 1
                        )
                }
            )
            .shadow(
                color: .black.opacity(0.45),
                radius: 25,
                x: 0,
                y: 15
            )
            .padding(.horizontal, 16)
            .padding(.bottom, 12)
        }
        .ignoresSafeArea()
    }
    
    
    // MARK: - Tab Button
    
    @ViewBuilder
    func tabButton(
        index: Int,
        icon: String,
        title: String
    ) -> some View {
        
        Button {
            
            withAnimation(.spring(
                response: 0.35,
                dampingFraction: 0.8
            )) {
                selectedTab = index
            }
            
        } label: {
            
            VStack(spacing: 6) {
                
                ZStack {
                    
                    if selectedTab == index {
                        
                        RoundedRectangle(cornerRadius: 12)
                            .fill(activeColor.opacity(0.18))
                            .frame(width: 42, height: 32)
                    }
                    
                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(
                            selectedTab == index
                            ? activeColor
                            : .white.opacity(0.5)
                        )
                }
                
                Text(title)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(
                        selectedTab == index
                        ? activeColor
                        : .white.opacity(0.45)
                    )
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
        }
        .buttonStyle(.plain)
    }
}



#Preview {
    Tab3()
}
