//
//  UserProfile.swift
//  QuizApp
//
//  Created by Talha Pakdil on 25.09.2025.
//

import Foundation
import SwiftUI
import Combine

// MARK: - User Profile
struct UserProfile: Codable {
    var username: String
    var email: String
    var avatar: String
    var joinDate: Date
    var totalScore: Int
    var gamesPlayed: Int
    var favoriteCategory: String
    var achievements: [String]
    var settings: UserSettings
    
    init(username: String, email: String = "") {
        self.username = username
        self.email = email
        self.avatar = "person.circle.fill"
        self.joinDate = Date()
        self.totalScore = 0
        self.gamesPlayed = 0
        self.favoriteCategory = "Hayvanlar"
        self.achievements = []
        self.settings = UserSettings()
    }
}

// MARK: - User Settings
struct UserSettings: Codable {
    var theme: AppTheme
    var soundEnabled: Bool
    var hapticEnabled: Bool
    var notificationsEnabled: Bool
    var difficulty: QuizDifficulty
    var language: AppLanguage
    
    init() {
        self.theme = .system
        self.soundEnabled = true
        self.hapticEnabled = true
        self.notificationsEnabled = true
        self.difficulty = .medium
        self.language = .turkish
    }
}

// MARK: - App Theme
enum AppTheme: String, CaseIterable, Codable {
    case system = "system"
    case light = "light"
    case dark = "dark"
    case blue = "blue"
    case purple = "purple"
    case green = "green"
    case orange = "orange"
    
    var displayName: String {
        switch self {
        case .system: return "Sistem"
        case .light: return "Açık"
        case .dark: return "Koyu"
        case .blue: return "Mavi"
        case .purple: return "Mor"
        case .green: return "Yeşil"
        case .orange: return "Turuncu"
        }
    }
    
    var primaryColor: Color {
        switch self {
        case .system: return .blue
        case .light: return .blue
        case .dark: return .white
        case .blue: return .blue
        case .purple: return .purple
        case .green: return .green
        case .orange: return .orange
        }
    }
    
    var secondaryColor: Color {
        switch self {
        case .system: return .purple
        case .light: return .purple
        case .dark: return .gray
        case .blue: return .cyan
        case .purple: return .pink
        case .green: return .mint
        case .orange: return .yellow
        }
    }
}

// MARK: - Quiz Difficulty
enum QuizDifficulty: String, CaseIterable, Codable {
    case easy = "easy"
    case medium = "medium"
    case hard = "hard"
    case mixed = "mixed"
    
    var displayName: String {
        switch self {
        case .easy: return "Kolay"
        case .medium: return "Orta"
        case .hard: return "Zor"
        case .mixed: return "Karışık"
        }
    }
    
    var color: Color {
        switch self {
        case .easy: return .green
        case .medium: return .orange
        case .hard: return .red
        case .mixed: return .blue
        }
    }
}

// MARK: - App Language
enum AppLanguage: String, CaseIterable, Codable {
    case turkish = "tr"
    case english = "en"
    
    var displayName: String {
        switch self {
        case .turkish: return "Türkçe"
        case .english: return "English"
        }
    }
    
    var flag: String {
        switch self {
        case .turkish: return "🇹🇷"
        case .english: return "🇺🇸"
        }
    }
}

// MARK: - Avatar Options
struct AvatarOption: Identifiable {
    let id = UUID()
    let name: String
    let systemImage: String
    let color: Color
    
    static let options = [
        AvatarOption(name: "Kişi", systemImage: "person.circle.fill", color: .blue),
        AvatarOption(name: "Beyin", systemImage: "brain.head.profile", color: .purple),
        AvatarOption(name: "Yıldız", systemImage: "star.circle.fill", color: .yellow),
        AvatarOption(name: "Kalp", systemImage: "heart.circle.fill", color: .red),
        AvatarOption(name: "Güneş", systemImage: "sun.max.circle.fill", color: .orange),
        AvatarOption(name: "Ay", systemImage: "moon.circle.fill", color: .indigo),
        AvatarOption(name: "Bulut", systemImage: "cloud.circle.fill", color: .gray),
        AvatarOption(name: "Ateş", systemImage: "flame.circle.fill", color: .red),
        AvatarOption(name: "Su", systemImage: "drop.circle.fill", color: .cyan),
        AvatarOption(name: "Ağaç", systemImage: "tree.circle.fill", color: .green)
    ]
}

// MARK: - Achievement
struct Achievement: Identifiable {
    let id = UUID()
    let name: String
    let description: String
    let icon: String
    let color: Color
    let requirement: Int
    
    static let achievements = [
        Achievement(name: "İlk Adım", description: "İlk quizinizi tamamladınız", icon: "play.circle.fill", color: .blue, requirement: 1),
        Achievement(name: "Hız Canavarı", description: "10 quiz tamamladınız", icon: "bolt.circle.fill", color: .yellow, requirement: 10),
        Achievement(name: "Quiz Ustası", description: "50 quiz tamamladınız", icon: "crown.fill", color: .purple, requirement: 50),
        Achievement(name: "Mükemmel", description: "100% doğru cevap verdiniz", icon: "checkmark.seal.fill", color: .green, requirement: 100),
        Achievement(name: "Hızlı Düşünür", description: "5 saniyede cevap verdiniz", icon: "timer", color: .orange, requirement: 5),
        Achievement(name: "Kategori Ustası", description: "Tüm kategorilerde oynadınız", icon: "grid.circle.fill", color: .indigo, requirement: 6)
    ]
}

// MARK: - User Profile Manager
class UserProfileManager: ObservableObject {
    @Published var currentProfile: UserProfile
    @Published var isLoggedIn: Bool = false
    
    private let userDefaults = UserDefaults.standard
    private let profileKey = "userProfile"
    
    init() {
        self.currentProfile = UserProfile(username: "Misafir")
        self.isLoggedIn = false
        
        // DEBUG: Her zaman login ekranını göster
        print("🔍 DEBUG: Always showing login screen")
        
        // Eğer kaydedilmiş profil varsa onu temizle
        if loadProfile() != nil {
            print("🔍 DEBUG: Clearing saved profile")
            userDefaults.removeObject(forKey: profileKey)
        }
    }
    
    func login(username: String, email: String = "") {
        currentProfile = UserProfile(username: username, email: email)
        isLoggedIn = true
        saveProfile()
    }
    
    func logout() {
        currentProfile = UserProfile(username: "Misafir")
        isLoggedIn = false
        saveProfile()
    }
    
    func resetProfile() {
        userDefaults.removeObject(forKey: profileKey)
        currentProfile = UserProfile(username: "Misafir")
        isLoggedIn = false
        print("🔍 Profile reset - showing login")
    }
    
    func clearAllUserDefaults() {
        let domain = Bundle.main.bundleIdentifier!
        userDefaults.removePersistentDomain(forName: domain)
        userDefaults.synchronize()
        currentProfile = UserProfile(username: "Misafir")
        isLoggedIn = false
        print("🔍 All UserDefaults cleared - showing login")
    }
    
    func updateProfile(_ profile: UserProfile) {
        currentProfile = profile
        saveProfile()
    }
    
    func updateSettings(_ settings: UserSettings) {
        currentProfile.settings = settings
        saveProfile()
    }
    
    func addScore(_ score: Int) {
        currentProfile.totalScore += score
        currentProfile.gamesPlayed += 1
        checkAchievements()
        saveProfile()
    }
    
    func updateFavoriteCategory(_ category: String) {
        currentProfile.favoriteCategory = category
        saveProfile()
    }
    
    private func checkAchievements() {
        let newAchievements = Achievement.achievements.filter { achievement in
            !currentProfile.achievements.contains(achievement.name) &&
            currentProfile.gamesPlayed >= achievement.requirement
        }
        
        for achievement in newAchievements {
            currentProfile.achievements.append(achievement.name)
        }
    }
    
    private func saveProfile() {
        if let encoded = try? JSONEncoder().encode(currentProfile) {
            userDefaults.set(encoded, forKey: profileKey)
        }
    }
    
    private func loadProfile() -> UserProfile? {
        guard let data = userDefaults.data(forKey: profileKey),
              let profile = try? JSONDecoder().decode(UserProfile.self, from: data) else {
            return nil
        }
        return profile
    }
}
