//
//  CategorySelectionView.swift
//  QuizApp
//
//  Created by Talha Pakdil on 25.09.2025.
//

import SwiftUI

struct CategorySelectionView: View {
    @State private var animateCards = false
    @State private var selectedCategory: QuizCategory?
    @State private var showQuiz = false
    @State private var showTips = false
    @State private var selectedTipCategory: QuizCategory?
    
    let categories = QuizCategory.categories
    
    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(spacing: 0) {
                    // Header Section
                    headerSection
                        .padding(.top, geometry.safeAreaInsets.top + 20)
                        .padding(.bottom, 40)
                    
                    // Tips Section
                    tipsSection
                        .padding(.horizontal, 20)
                        .padding(.bottom, 20)
                    
                    // Categories Grid
                    categoriesGrid
                        .padding(.horizontal, 20)
                    
                    Spacer(minLength: 40)
                }
                .frame(minHeight: geometry.size.height)
            }
        }
        .background(backgroundGradient)
        .ignoresSafeArea()
        .sheet(isPresented: $showQuiz) {
            if let category = selectedCategory {
                QuizView(category: category)
            } else {
                VStack(spacing: 20) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 60))
                        .foregroundStyle(.red)
                    
                    Text("Kategori seçilmedi")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(.primary)
                    
                    Text("Lütfen bir kategori seçin")
                        .font(.body)
                        .foregroundStyle(.secondary)
                    
                    Button("Geri Dön") {
                        showQuiz = false
                    }
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(.blue.gradient)
                    )
                }
                .padding()
            }
        }
        .sheet(isPresented: $showTips) {
            if let category = selectedTipCategory {
                TipsView(category: category)
            }
        }
        .onAppear {
            startAnimations()
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(spacing: 24) {
            // Welcome Text
            VStack(spacing: 12) {
                Text("Quiz Kategorileri")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.blue, .purple, .pink],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .scaleEffect(animateCards ? 1.02 : 1.0)
                    .animation(
                        .easeInOut(duration: 2.0)
                        .repeatForever(autoreverses: true),
                        value: animateCards
                    )
                
                Text("Bilginizi test etmek için bir kategori seçin")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .opacity(animateCards ? 0.8 : 1.0)
                    .animation(
                        .easeInOut(duration: 1.5)
                        .repeatForever(autoreverses: true),
                        value: animateCards
                    )
            }
        }
    }
    
    // MARK: - Tips Section
    private var tipsSection: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: "lightbulb.fill")
                    .font(.title2)
                    .foregroundStyle(.yellow)
                
                Text("Genel Kültür İpuçları")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(.primary)
                
                Spacer()
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(Array(categories.enumerated()), id: \.element.id) { index, category in
                        tipCard(category, index: index)
                    }
                }
                .padding(.horizontal, 4)
            }
        }
    }
    
    // MARK: - Tip Card
    private func tipCard(_ category: QuizCategory, index: Int) -> some View {
        Button(action: {
            selectedTipCategory = category
            showTips = true
        }) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: category.icon)
                        .font(.title3)
                        .foregroundStyle(category.color)
                    
                    Text(category.name)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.primary)
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                Text(getTipForCategory(category))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(3)
                    .multilineTextAlignment(.leading)
            }
            .padding(16)
            .frame(width: 200, height: 120)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(category.color.opacity(0.3), lineWidth: 1)
                    )
            )
            .shadow(
                color: category.color.opacity(0.1),
                radius: 8,
                x: 0,
                y: 4
            )
            .scaleEffect(animateCards ? 1.02 : 1.0)
            .animation(
                .easeInOut(duration: 2.0)
                .repeatForever(autoreverses: true)
                .delay(Double(index) * 0.1),
                value: animateCards
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - Categories Grid
    private var categoriesGrid: some View {
        LazyVStack(spacing: 20) {
            ForEach(Array(categories.enumerated()), id: \.element.id) { index, category in
                categoryCard(category, index: index)
            }
        }
    }
    
    // MARK: - Category Card
    private func categoryCard(_ category: QuizCategory, index: Int) -> some View {
        Button(action: {
            print("🎯 Category selected: \(category.name)")
            print("🎯 selectedCategory before: \(selectedCategory?.name ?? "nil")")
            print("🎯 showQuiz before: \(showQuiz)")
            
            // Kategoriyi seç ve quiz'i aç
            withAnimation {
                selectedCategory = category
                showQuiz = true
            }
            
            print("🎯 selectedCategory after: \(selectedCategory?.name ?? "nil")")
            print("🎯 showQuiz after: \(showQuiz)")
        }) {
            HStack(spacing: 20) {
                // Icon
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [category.color, category.color.opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 80, height: 80)
                        .overlay(
                            Circle()
                                .stroke(.white.opacity(0.3), lineWidth: 3)
                        )
                        .shadow(
                            color: category.color.opacity(0.3),
                            radius: 12,
                            x: 0,
                            y: 6
                        )
                    
                    Image(systemName: category.icon)
                        .font(.title)
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)
                        .scaleEffect(animateCards ? 1.1 : 1.0)
                        .animation(
                            .easeInOut(duration: 1.5)
                            .repeatForever(autoreverses: true)
                            .delay(Double(index) * 0.2),
                            value: animateCards
                        )
                }
                
                // Content
                VStack(alignment: .leading, spacing: 12) {
                    Text(category.name)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.leading)
                    
                    Text(category.description)
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading)
                        .lineLimit(2)
                    
                    // Question Count Badge
                    HStack(spacing: 6) {
                        Image(systemName: "questionmark.circle.fill")
                            .font(.caption)
                        Text("\(category.questionCount) soru")
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }
                    .foregroundStyle(category.color)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(category.color.opacity(0.1))
                    )
                }
                
                Spacer()
                
                // Arrow Icon
                Image(systemName: "chevron.right")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundStyle(category.color)
                    .scaleEffect(animateCards ? 1.1 : 1.0)
                    .animation(
                        .easeInOut(duration: 1.0)
                        .repeatForever(autoreverses: true)
                        .delay(Double(index) * 0.1),
                        value: animateCards
                    )
            }
            .padding(24)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(
                                LinearGradient(
                                    colors: [category.color.opacity(0.3), .clear],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 2
                            )
                    )
            )
            .shadow(
                color: category.color.opacity(0.2),
                radius: 15,
                x: 0,
                y: 8
            )
            .scaleEffect(animateCards ? 1.02 : 1.0)
            .animation(
                .easeInOut(duration: 2.0)
                .repeatForever(autoreverses: true)
                .delay(Double(index) * 0.1),
                value: animateCards
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - Background
    private var backgroundGradient: some View {
        ZStack {
            animatedBackgroundGradient
            floatingParticles
        }
    }
    
    private var animatedBackgroundGradient: some View {
        LinearGradient(
            gradient: Gradient(colors: [
                Color(.systemBackground),
                Color.blue.opacity(0.05),
                Color.purple.opacity(0.05),
                Color.pink.opacity(0.05),
                Color(.systemBackground)
            ]),
            startPoint: animateCards ? .topLeading : .bottomTrailing,
            endPoint: animateCards ? .bottomTrailing : .topLeading
        )
        .animation(
            .easeInOut(duration: 8.0)
            .repeatForever(autoreverses: true),
            value: animateCards
        )
    }
    
    private var floatingParticles: some View {
        ForEach(0..<6, id: \.self) { index in
            floatingParticle(at: index)
        }
    }
    
    private func floatingParticle(at index: Int) -> some View {
        let colors: [Color] = [.blue, .purple, .pink, .orange, .green, .red]
        let baseColor = colors[index]
        
        return Circle()
            .fill(
                RadialGradient(
                    colors: [
                        baseColor.opacity(0.1),
                        .clear
                    ],
                    center: .center,
                    startRadius: 0,
                    endRadius: 50
                )
            )
            .frame(width: 100, height: 100)
            .offset(particleOffset(for: index))
            .opacity(animateCards ? 0.6 : 0.3)
            .scaleEffect(animateCards ? 1.2 : 0.8)
            .animation(
                .easeInOut(duration: 6.0)
                .repeatForever(autoreverses: true)
                .delay(Double(index) * 1.0),
                value: animateCards
            )
    }
    
    private func particleOffset(for index: Int) -> CGSize {
        let angle = Double(index) * .pi / 3 + Double(animateCards ? 1 : 0)
        return CGSize(
            width: cos(angle) * 200,
            height: sin(angle) * 150
        )
    }
    
    // MARK: - Helper Methods
    private func getTipForCategory(_ category: QuizCategory) -> String {
        switch category.name {
        case "Hayvanlar":
            return "Çita dünyanın en hızlı kara hayvanıdır. Saatte 120 km hıza ulaşabilir ve 3 saniyede 0'dan 100 km/h'ye çıkabilir."
        case "Yazılım":
            return "JavaScript, web geliştirmede en yaygın kullanılan programlama dilidir. Hem frontend hem backend geliştirmede kullanılır."
        case "Ekonomi":
            return "Enflasyon, fiyatların genel seviyesinin sürekli artmasıdır. Merkez bankaları fiyat istikrarını sağlamak için çalışır."
        case "Tarih":
            return "Osmanlı İmparatorluğu 1299'da kuruldu ve 1922'ye kadar 623 yıl hüküm sürdü. İstanbul 1453'te fethedildi."
        case "Bilim":
            return "DNA, Deoksiribonükleik Asit'in kısaltmasıdır. Tüm canlıların genetik bilgisini taşır ve hücre çekirdeğinde bulunur."
        case "Spor":
            return "FIFA Dünya Kupası 4 yılda bir düzenlenir. İlk kez 1930'da Uruguay'da yapıldı ve 13 takım katıldı."
        default:
            return "Bu kategori hakkında bilgi bulunmuyor."
        }
    }
    
    // MARK: - Animation Methods
    private func startAnimations() {
        withAnimation {
            animateCards = true
        }
    }
}

#Preview {
    CategorySelectionView()
}
