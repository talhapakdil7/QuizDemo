//
//  MainTabView.swift
//  QuizApp
//
//  Created by Talha Pakdil on 25.09.2025.
//

import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var profileManager: UserProfileManager
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // Quiz Tab
            CategorySelectionView()
                .tabItem {
                    Image(systemName: selectedTab == 0 ? "brain.head.profile.fill" : "brain.head.profile")
                    Text("Quiz")
                }
                .tag(0)
            
            // Profile Tab
            ProfileView(profileManager: profileManager)
                .tabItem {
                    Image(systemName: selectedTab == 1 ? "person.circle.fill" : "person.circle")
                    Text("Profil")
                }
                .tag(1)
        }
        .accentColor(profileManager.currentProfile.settings.theme.primaryColor)
        .onAppear {
            setupTabBarAppearance()
        }
    }
    
    private func setupTabBarAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor.systemBackground
        
        // Selected tab color
        appearance.stackedLayoutAppearance.selected.iconColor = UIColor(profileManager.currentProfile.settings.theme.primaryColor)
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [
            .foregroundColor: UIColor(profileManager.currentProfile.settings.theme.primaryColor)
        ]
        
        // Unselected tab color
        appearance.stackedLayoutAppearance.normal.iconColor = UIColor.secondaryLabel
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [
            .foregroundColor: UIColor.secondaryLabel
        ]
        
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
}

#Preview {
    MainTabView()
        .environmentObject(UserProfileManager())
}
