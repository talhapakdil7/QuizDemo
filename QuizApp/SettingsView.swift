//
//  SettingsView.swift
//  QuizApp
//
//  Created by Talha Pakdil on 25.09.2025.
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var profileManager: UserProfileManager
    @Environment(\.dismiss) private var dismiss
    @State private var animateContent = false
    @State private var showFavoriteCategorySelection = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Theme Section
                    themeSection
                    
                    // Sound & Haptic Section
                    soundHapticSection
                    
                    // Notifications Section
                    notificationsSection
                    
                    // Favorite Category Section
                    favoriteCategorySection
                    
                    // Difficulty Section
                    difficultySection
                    
                    // Language Section
                    languageSection
                    
                    // About Section
                    aboutSection
                }
                .padding(20)
            }
            .background(backgroundGradient)
            .navigationTitle("Ayarlar")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Kapat") {
                        dismiss()
                    }
                    .foregroundStyle(profileManager.currentProfile.settings.theme.primaryColor)
                }
            }
        }
        .sheet(isPresented: $showFavoriteCategorySelection) {
            FavoriteCategorySelectionView(profileManager: profileManager)
        }
        .onAppear {
            startAnimations()
        }
    }
    
    // MARK: - Theme Section
    private var themeSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeader("Tema", icon: "paintbrush.fill", color: .purple)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(AppTheme.allCases, id: \.self) { theme in
                    themeCard(theme)
                }
            }
        }
        .opacity(animateContent ? 1.0 : 0.0)
        .offset(y: animateContent ? 0 : 20)
        .animation(.easeOut(duration: 0.6), value: animateContent)
    }
    
    // MARK: - Theme Card
    private func themeCard(_ theme: AppTheme) -> some View {
        Button(action: {
            var settings = profileManager.currentProfile.settings
            settings.theme = theme
            profileManager.updateSettings(settings)
        }) {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [theme.primaryColor, theme.secondaryColor],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 50, height: 50)
                    
                    if profileManager.currentProfile.settings.theme == theme {
                        Image(systemName: "checkmark")
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundStyle(.white)
                    }
                }
                
                Text(theme.displayName)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundStyle(.primary)
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - Sound & Haptic Section
    private var soundHapticSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeader("Ses ve Titreşim", icon: "speaker.wave.2.fill", color: .blue)
            
            VStack(spacing: 12) {
                settingToggle(
                    title: "Ses Efektleri",
                    subtitle: "Doğru/yanlış sesleri",
                    isOn: $profileManager.currentProfile.settings.soundEnabled,
                    icon: "speaker.fill"
                )
                
                settingToggle(
                    title: "Titreşim",
                    subtitle: "Haptic feedback",
                    isOn: $profileManager.currentProfile.settings.hapticEnabled,
                    icon: "iphone.radiowaves.left.and.right"
                )
            }
        }
        .opacity(animateContent ? 1.0 : 0.0)
        .offset(y: animateContent ? 0 : 20)
        .animation(.easeOut(duration: 0.6).delay(0.2), value: animateContent)
    }
    
    // MARK: - Notifications Section
    private var notificationsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeader("Bildirimler", icon: "bell.fill", color: .orange)
            
            VStack(spacing: 12) {
                settingToggle(
                    title: "Günlük Hatırlatma",
                    subtitle: "Quiz oynamanız için bildirim",
                    isOn: $profileManager.currentProfile.settings.notificationsEnabled,
                    icon: "bell.badge.fill"
                )
            }
        }
        .opacity(animateContent ? 1.0 : 0.0)
        .offset(y: animateContent ? 0 : 20)
        .animation(.easeOut(duration: 0.6).delay(0.4), value: animateContent)
    }
    
    // MARK: - Favorite Category Section
    private var favoriteCategorySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeader("Favori Kategori", icon: "heart.fill", color: .red)
            
            Button(action: {
                showFavoriteCategorySelection = true
            }) {
                HStack {
                    // Current favorite category icon
                    if let currentCategory = QuizCategory.categories.first(where: { $0.name == profileManager.currentProfile.favoriteCategory }) {
                        Image(systemName: currentCategory.icon)
                            .font(.title3)
                            .foregroundStyle(currentCategory.color)
                            .frame(width: 24)
                    } else {
                        Image(systemName: "questionmark.circle")
                            .font(.title3)
                            .foregroundStyle(.secondary)
                            .frame(width: 24)
                    }
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Favori Kategori")
                            .font(.body)
                            .fontWeight(.medium)
                            .foregroundStyle(.primary)
                        
                        Text(profileManager.currentProfile.favoriteCategory)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(.ultraThinMaterial)
                )
            }
            .buttonStyle(PlainButtonStyle())
        }
        .opacity(animateContent ? 1.0 : 0.0)
        .offset(y: animateContent ? 0 : 20)
        .animation(.easeOut(duration: 0.6).delay(0.4), value: animateContent)
    }
    
    // MARK: - Difficulty Section
    private var difficultySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeader("Zorluk Seviyesi", icon: "chart.bar.fill", color: .green)
            
            VStack(spacing: 8) {
                ForEach(QuizDifficulty.allCases, id: \.self) { difficulty in
                    difficultyRow(difficulty)
                }
            }
        }
        .opacity(animateContent ? 1.0 : 0.0)
        .offset(y: animateContent ? 0 : 20)
        .animation(.easeOut(duration: 0.6).delay(0.6), value: animateContent)
    }
    
    // MARK: - Difficulty Row
    private func difficultyRow(_ difficulty: QuizDifficulty) -> some View {
        Button(action: {
            var settings = profileManager.currentProfile.settings
            settings.difficulty = difficulty
            profileManager.updateSettings(settings)
        }) {
            HStack {
                Image(systemName: "circle.fill")
                    .font(.caption)
                    .foregroundStyle(
                        profileManager.currentProfile.settings.difficulty == difficulty ? difficulty.color : .gray
                    )
                
                Text(difficulty.displayName)
                    .font(.body)
                    .foregroundStyle(.primary)
                
                Spacer()
                
                if profileManager.currentProfile.settings.difficulty == difficulty {
                    Image(systemName: "checkmark")
                        .font(.caption)
                        .foregroundStyle(difficulty.color)
                }
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(profileManager.currentProfile.settings.difficulty == difficulty ? difficulty.color.opacity(0.1) : .clear)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(
                                profileManager.currentProfile.settings.difficulty == difficulty ? difficulty.color : .clear,
                                lineWidth: 1
                            )
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - Language Section
    private var languageSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeader("Dil", icon: "globe", color: .indigo)
            
            VStack(spacing: 8) {
                ForEach(AppLanguage.allCases, id: \.self) { language in
                    languageRow(language)
                }
            }
        }
        .opacity(animateContent ? 1.0 : 0.0)
        .offset(y: animateContent ? 0 : 20)
        .animation(.easeOut(duration: 0.6).delay(0.8), value: animateContent)
    }
    
    // MARK: - Language Row
    private func languageRow(_ language: AppLanguage) -> some View {
        Button(action: {
            var settings = profileManager.currentProfile.settings
            settings.language = language
            profileManager.updateSettings(settings)
        }) {
            HStack {
                Text(language.flag)
                    .font(.title2)
                
                Text(language.displayName)
                    .font(.body)
                    .foregroundStyle(.primary)
                
                Spacer()
                
                if profileManager.currentProfile.settings.language == language {
                    Image(systemName: "checkmark")
                        .font(.caption)
                        .foregroundStyle(.blue)
                }
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(profileManager.currentProfile.settings.language == language ? .blue.opacity(0.1) : .clear)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(
                                profileManager.currentProfile.settings.language == language ? .blue : .clear,
                                lineWidth: 1
                            )
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - About Section
    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeader("Hakkında", icon: "info.circle.fill", color: .gray)
            
            VStack(spacing: 12) {
                aboutRow("Versiyon", value: "1.0.0", icon: "app.badge")
                aboutRow("Geliştirici", value: "Talha Pakdil", icon: "person.fill")
                aboutRow("Uygulama", value: "Quiz App", icon: "brain.head.profile")
            }
        }
        .opacity(animateContent ? 1.0 : 0.0)
        .offset(y: animateContent ? 0 : 20)
        .animation(.easeOut(duration: 0.6).delay(1.0), value: animateContent)
    }
    
    // MARK: - Helper Views
    private func sectionHeader(_ title: String, icon: String, color: Color) -> some View {
        HStack {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
            
            Text(title)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(.primary)
        }
    }
    
    private func settingToggle(title: String, subtitle: String, isOn: Binding<Bool>, icon: String) -> some View {
        HStack {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(profileManager.currentProfile.settings.theme.primaryColor)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.body)
                    .fontWeight(.medium)
                    .foregroundStyle(.primary)
                
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            Toggle("", isOn: isOn)
                .tint(profileManager.currentProfile.settings.theme.primaryColor)
                .onChange(of: isOn.wrappedValue) { _ in
                    var settings = profileManager.currentProfile.settings
                    if title == "Ses Efektleri" {
                        settings.soundEnabled = isOn.wrappedValue
                    } else if title == "Titreşim" {
                        settings.hapticEnabled = isOn.wrappedValue
                    } else if title == "Günlük Hatırlatma" {
                        settings.notificationsEnabled = isOn.wrappedValue
                    }
                    profileManager.updateSettings(settings)
                }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.ultraThinMaterial)
        )
    }
    
    private func aboutRow(_ title: String, value: String, icon: String) -> some View {
        HStack {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.secondary)
                .frame(width: 24)
            
            Text(title)
                .font(.body)
                .foregroundStyle(.primary)
            
            Spacer()
            
            Text(value)
                .font(.body)
                .foregroundStyle(.secondary)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.ultraThinMaterial)
        )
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
}

#Preview {
    SettingsView(profileManager: UserProfileManager())
}
