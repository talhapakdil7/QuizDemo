//
//  FavoriteCategorySelectionView.swift
//  QuizApp
//
//  Created by Talha Pakdil on 25.09.2025.
//

import SwiftUI

struct FavoriteCategorySelectionView: View {
    @ObservedObject var profileManager: UserProfileManager
    @Environment(\.dismiss) private var dismiss
    @State private var animateContent = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    headerSection
                    
                    // Categories Grid
                    categoriesGrid
                }
                .padding(20)
            }
            .background(backgroundGradient)
            .navigationTitle("Favori Kategori")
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
            // Current Favorite
            HStack {
                Image(systemName: "heart.fill")
                    .font(.title2)
                    .foregroundStyle(.red)
                
                Text("Mevcut Favori Kategori")
                    .font(.headline)
                    .foregroundStyle(.primary)
                
                Spacer()
            }
            
            // Current Category Card
            if let currentCategory = QuizCategory.categories.first(where: { $0.name == profileManager.currentProfile.favoriteCategory }) {
                currentCategoryCard(currentCategory)
            }
            
            Divider()
            
            HStack {
                Image(systemName: "list.bullet")
                    .font(.title2)
                    .foregroundStyle(profileManager.currentProfile.settings.theme.primaryColor)
                
                Text("Kategorilerden Seçin")
                    .font(.headline)
                    .foregroundStyle(.primary)
                
                Spacer()
            }
        }
        .opacity(animateContent ? 1.0 : 0.0)
        .offset(y: animateContent ? 0 : 20)
        .animation(.easeOut(duration: 0.6), value: animateContent)
    }
    
    // MARK: - Current Category Card
    private func currentCategoryCard(_ category: QuizCategory) -> some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [category.color, category.color.opacity(0.7)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 50, height: 50)
                
                Image(systemName: category.icon)
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(category.name)
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundStyle(.primary)
                
                Text(category.description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
            
            Spacer()
            
            Image(systemName: "checkmark.circle.fill")
                .font(.title2)
                .foregroundStyle(.green)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(category.color.opacity(0.3), lineWidth: 2)
                )
        )
        .shadow(
            color: category.color.opacity(0.2),
            radius: 8,
            x: 0,
            y: 4
        )
    }
    
    // MARK: - Categories Grid
    private var categoriesGrid: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 16) {
            ForEach(Array(QuizCategory.categories.enumerated()), id: \.element.id) { index, category in
                categoryCard(category, index: index)
            }
        }
        .opacity(animateContent ? 1.0 : 0.0)
        .offset(y: animateContent ? 0 : 20)
        .animation(.easeOut(duration: 0.6).delay(0.2), value: animateContent)
    }
    
    // MARK: - Category Card
    private func categoryCard(_ category: QuizCategory, index: Int) -> some View {
        Button(action: {
            selectCategory(category)
        }) {
            VStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [category.color, category.color.opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 60, height: 60)
                        .overlay(
                            Circle()
                                .stroke(
                                    profileManager.currentProfile.favoriteCategory == category.name ? .white : .clear,
                                    lineWidth: 3
                                )
                        )
                        .shadow(
                            color: category.color.opacity(0.3),
                            radius: 8,
                            x: 0,
                            y: 4
                        )
                    
                    Image(systemName: category.icon)
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)
                    
                    if profileManager.currentProfile.favoriteCategory == category.name {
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
                
                VStack(spacing: 4) {
                    Text(category.name)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.center)
                    
                    Text("\(category.questionCount) soru")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(
                                profileManager.currentProfile.favoriteCategory == category.name ? category.color : .clear,
                                lineWidth: 2
                            )
                    )
            )
            .shadow(
                color: category.color.opacity(0.1),
                radius: 8,
                x: 0,
                y: 4
            )
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(animateContent ? 1.0 : 0.8)
        .opacity(animateContent ? 1.0 : 0.0)
        .animation(
            .easeOut(duration: 0.5)
            .delay(0.4 + Double(index) * 0.1),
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
    private func selectCategory(_ category: QuizCategory) {
        profileManager.updateFavoriteCategory(category.name)
        
        // Haptic feedback
        if profileManager.currentProfile.settings.hapticEnabled {
            let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
            impactFeedback.impactOccurred()
        }
        
        // Success animation
        withAnimation(.easeInOut(duration: 0.3)) {
            // Visual feedback
        }
    }
    
    private func startAnimations() {
        withAnimation {
            animateContent = true
        }
    }
}

#Preview {
    FavoriteCategorySelectionView(profileManager: UserProfileManager())
}
