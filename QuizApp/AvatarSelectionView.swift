//
//  AvatarSelectionView.swift
//  QuizApp
//
//  Created by Talha Pakdil on 25.09.2025.
//

import SwiftUI

struct AvatarSelectionView: View {
    @ObservedObject var profileManager: UserProfileManager
    @Environment(\.dismiss) private var dismiss
    @State private var animateContent = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    headerSection
                    
                    // Avatar Grid
                    avatarGrid
                }
                .padding(20)
            }
            .background(backgroundGradient)
            .navigationTitle("Avatar Seç")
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
        .onAppear {
            startAnimations()
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(spacing: 16) {
            // Current Avatar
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
                    .frame(width: 100, height: 100)
                    .overlay(
                        Circle()
                            .stroke(.white.opacity(0.3), lineWidth: 3)
                    )
                    .shadow(
                        color: profileManager.currentProfile.settings.theme.primaryColor.opacity(0.3),
                        radius: 12,
                        x: 0,
                        y: 6
                    )
                
                Image(systemName: profileManager.currentProfile.avatar)
                    .font(.system(size: 40, weight: .medium))
                    .foregroundStyle(.white)
            }
            .scaleEffect(animateContent ? 1.0 : 0.8)
            .opacity(animateContent ? 1.0 : 0.0)
            .animation(.easeOut(duration: 0.6), value: animateContent)
            
            VStack(spacing: 8) {
                Text("Mevcut Avatar")
                    .font(.headline)
                    .foregroundStyle(.primary)
                
                Text("Yeni bir avatar seçin")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .scaleEffect(animateContent ? 1.0 : 0.9)
            .opacity(animateContent ? 1.0 : 0.0)
            .animation(.easeOut(duration: 0.6).delay(0.2), value: animateContent)
        }
    }
    
    // MARK: - Avatar Grid
    private var avatarGrid: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible()),
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 16) {
            ForEach(Array(AvatarOption.options.enumerated()), id: \.element.id) { index, avatar in
                avatarCard(avatar, index: index)
            }
        }
        .opacity(animateContent ? 1.0 : 0.0)
        .offset(y: animateContent ? 0 : 20)
        .animation(.easeOut(duration: 0.6).delay(0.4), value: animateContent)
    }
    
    // MARK: - Avatar Card
    private func avatarCard(_ avatar: AvatarOption, index: Int) -> some View {
        Button(action: {
            selectAvatar(avatar)
        }) {
            VStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [avatar.color, avatar.color.opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 60, height: 60)
                        .overlay(
                            Circle()
                                .stroke(
                                    profileManager.currentProfile.avatar == avatar.systemImage ? .white : .clear,
                                    lineWidth: 3
                                )
                        )
                        .shadow(
                            color: avatar.color.opacity(0.3),
                            radius: 8,
                            x: 0,
                            y: 4
                        )
                    
                    Image(systemName: avatar.systemImage)
                        .font(.title2)
                        .fontWeight(.medium)
                        .foregroundStyle(.white)
                    
                    if profileManager.currentProfile.avatar == avatar.systemImage {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.title3)
                            .foregroundStyle(.white)
                            .background(
                                Circle()
                                    .fill(.green)
                                    .frame(width: 20, height: 20)
                            )
                            .offset(x: 20, y: -20)
                    }
                }
                
                Text(avatar.name)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.center)
            }
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(animateContent ? 1.0 : 0.8)
        .opacity(animateContent ? 1.0 : 0.0)
        .animation(
            .easeOut(duration: 0.5)
            .delay(0.6 + Double(index) * 0.1),
            value: animateContent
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
    private func selectAvatar(_ avatar: AvatarOption) {
        var profile = profileManager.currentProfile
        profile.avatar = avatar.systemImage
        profileManager.updateProfile(profile)
        
        // Haptic feedback
        if profileManager.currentProfile.settings.hapticEnabled {
            let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
            impactFeedback.impactOccurred()
        }
    }
    
    private func startAnimations() {
        withAnimation {
            animateContent = true
        }
    }
}

#Preview {
    AvatarSelectionView(profileManager: UserProfileManager())
}
