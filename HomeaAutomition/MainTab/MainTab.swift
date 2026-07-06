//
//  MainTab.swift
//  HomeaAutomition
//
//  Created by Habishek on 15/05/26.
//

import Foundation
import SwiftUI


struct MainTab: View {
    
    @AppStorage("selectedTabType") private var selected = 0
    
    var body: some View {
        
        ZStack {
            
            switch selected {
            case 0:
                Tab1()
                
            case 1:
                Tab2()
              
            case 2:
                Tab3()
                
            default:
                Tab1()
            }
        }
    }
}
