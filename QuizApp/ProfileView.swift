//
//  ProfileView.swift
//  QuizApp
//
//  Created by Talha Pakdil on 25.09.2025.
//

import SwiftUI

struct ProfileView: View {
    @ObservedObject var profileManager: UserProfileManager
    @State private var showSettings = false
    @State private var showAvatarSelection = false
    @State private var animateContent = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header Section
                    headerSection
                    
                    // Stats Section
                    statsSection
                    
                    // Achievements Section
                    achievementsSection
                    
                    // Settings Button
                    settingsButton
                }
                .padding(20)
            }
            .background(backgroundGradient)
            .navigationTitle("Profil")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Ayarlar") {
                        showSettings = true
                    }
                    .foregroundStyle(profileManager.currentProfile.settings.theme.primaryColor)
                }
            }
        }
        .sheet(isPresented: $showSettings) {
            SettingsView(profileManager: profileManager)
        }
        .sheet(isPresented: $showAvatarSelection) {
            AvatarSelectionView(profileManager: profileManager)
        }
        .onAppear {
            startAnimations()
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(spacing: 20) {
            // Avatar
            Button(action: {
                showAvatarSelection = true
            }) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    profileManager.currentProfile.settings.theme.primaryColor,
                                    profileManager.currentProfile.settings.theme.secondaryColor
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 120, height: 120)
                        .overlay(
                            Circle()
                                .stroke(.white.opacity(0.3), lineWidth: 4)
                        )
                        .shadow(
                            color: profileManager.currentProfile.settings.theme.primaryColor.opacity(0.3),
                            radius: 15,
                            x: 0,
                            y: 8
                        )
                    
                    Image(systemName: profileManager.currentProfile.avatar)
                        .font(.system(size: 50, weight: .medium))
                        .foregroundStyle(.white)
                }
            }
            .scaleEffect(animateContent ? 1.0 : 0.8)
            .opacity(animateContent ? 1.0 : 0.0)
            .animation(.easeOut(duration: 0.6), value: animateContent)
            
            // User Info
            VStack(spacing: 8) {
                Text(profileManager.currentProfile.username)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundStyle(.primary)
                
                Text(profileManager.currentProfile.email.isEmpty ? "Misafir Kullanıcı" : profileManager.currentProfile.email)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                
                Text("Üyelik: \(profileManager.currentProfile.joinDate, formatter: dateFormatter)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .scaleEffect(animateContent ? 1.0 : 0.9)
            .opacity(animateContent ? 1.0 : 0.0)
            .animation(.easeOut(duration: 0.6).delay(0.2), value: animateContent)
        }
    }
    
    // MARK: - Stats Section
    private var statsSection: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: "chart.bar.fill")
                    .font(.title2)
                    .foregroundStyle(profileManager.currentProfile.settings.theme.primaryColor)
                
                Text("İstatistikler")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(.primary)
                
                Spacer()
            }
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                statCard(
                    title: "Toplam Skor",
                    value: "\(profileManager.currentProfile.totalScore)",
                    icon: "star.fill",
                    color: .yellow
                )
                
                statCard(
                    title: "Oyun Sayısı",
                    value: "\(profileManager.currentProfile.gamesPlayed)",
                    icon: "gamecontroller.fill",
                    color: .blue
                )
                
                statCard(
                    title: "Favori Kategori",
                    value: profileManager.currentProfile.favoriteCategory,
                    icon: "heart.fill",
                    color: .red
                )
                
                statCard(
                    title: "Başarımlar",
                    value: "\(profileManager.currentProfile.achievements.count)",
                    icon: "trophy.fill",
                    color: .orange
                )
            }
        }
        .opacity(animateContent ? 1.0 : 0.0)
        .offset(y: animateContent ? 0 : 20)
        .animation(.easeOut(duration: 0.6).delay(0.4), value: animateContent)
    }
    
    // MARK: - Stat Card
    private func statCard(title: String, value: String, icon: String, color: Color) -> some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(.primary)
            
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(color.opacity(0.3), lineWidth: 1)
                )
        )
        .shadow(
            color: color.opacity(0.1),
            radius: 8,
            x: 0,
            y: 4
        )
    }
    
    // MARK: - Achievements Section
    private var achievementsSection: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: "trophy.fill")
                    .font(.title2)
                    .foregroundStyle(.orange)
                
                Text("Başarımlar")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(.primary)
                
                Spacer()
            }
            
            if profileManager.currentProfile.achievements.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "trophy")
                        .font(.system(size: 40))
                        .foregroundStyle(.secondary)
                    
                    Text("Henüz başarım yok")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                    
                    Text("Quiz oynayarak başarımlar kazanın!")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(20)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(.ultraThinMaterial)
                )
            } else {
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 12) {
                    ForEach(profileManager.currentProfile.achievements, id: \.self) { achievementName in
                        if let achievement = Achievement.achievements.first(where: { $0.name == achievementName }) {
                            achievementCard(achievement)
                        }
                    }
                }
            }
        }
        .opacity(animateContent ? 1.0 : 0.0)
        .offset(y: animateContent ? 0 : 20)
        .animation(.easeOut(duration: 0.6).delay(0.6), value: animateContent)
    }
    
    // MARK: - Achievement Card
    private func achievementCard(_ achievement: Achievement) -> some View {
        VStack(spacing: 8) {
            Image(systemName: achievement.icon)
                .font(.title2)
                .foregroundStyle(achievement.color)
            
            Text(achievement.name)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(.primary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(achievement.color.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(achievement.color.opacity(0.3), lineWidth: 1)
                )
        )
    }
    
    // MARK: - Settings Button
    private var settingsButton: some View {
        Button(action: {
            showSettings = true
        }) {
            HStack {
                Image(systemName: "gearshape.fill")
                    .font(.title2)
                
                Text("Ayarlar")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
            }
            .foregroundStyle(.white)
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        LinearGradient(
                            colors: [
                                profileManager.currentProfile.settings.theme.primaryColor,
                                profileManager.currentProfile.settings.theme.secondaryColor
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
            )
            .shadow(
                color: profileManager.currentProfile.settings.theme.primaryColor.opacity(0.3),
                radius: 10,
                x: 0,
                y: 5
            )
        }
        .opacity(animateContent ? 1.0 : 0.0)
        .offset(y: animateContent ? 0 : 20)
        .animation(.easeOut(duration: 0.6).delay(0.8), value: animateContent)
    }
    
    // MARK: - Background
    private var backgroundGradient: some View {
        LinearGradient(
            gradient: Gradient(colors: [
                Color(.systemBackground),
                profileManager.currentProfile.settings.theme.primaryColor.opacity(0.05),
                Color(.systemBackground)
            ]),
            startPoint: .top,
            endPoint: .bottom
        )
    }
    
    // MARK: - Helper Methods
    private func startAnimations() {
        withAnimation {
            animateContent = true
        }
    }
    
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.locale = Locale(identifier: "tr_TR")
        return formatter
    }()
}

#Preview {
    ProfileView(profileManager: UserProfileManager())
}
