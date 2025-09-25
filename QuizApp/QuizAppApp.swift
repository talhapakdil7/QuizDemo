//
//  QuizAppApp.swift
//  QuizApp
//
//  Created by Talha Pakdil on 25.09.2025.
//

import SwiftUI
import CoreData

@main
struct QuizAppApp: App {
    let persistenceController = PersistenceController.shared
    @StateObject private var profileManager = UserProfileManager()

    var body: some Scene {
        WindowGroup {
            if profileManager.isLoggedIn {
                MainTabView()
                    .environmentObject(profileManager)
                    .environment(\.managedObjectContext, persistenceController.container.viewContext)
                    .onAppear {
                        print("🚀 App showing MainTabView - User is logged in")
                    }
            } else {
                LoginView()
                    .environmentObject(profileManager)
                    .environment(\.managedObjectContext, persistenceController.container.viewContext)
                    .onAppear {
                        print("🚀 App showing LoginView - User is not logged in")
                    }
            }
        }
    }
}
