//
//  TipsView.swift
//  QuizApp
//
//  Created by Talha Pakdil on 25.09.2025.
//

import SwiftUI

struct TipsView: View {
    let category: QuizCategory
    @Environment(\.dismiss) private var dismiss
    @State private var animateContent = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    headerSection
                    
                    // Tips Content
                    tipsContent
                }
                .padding(20)
            }
            .background(backgroundGradient)
            .navigationTitle("İpuçları")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Kapat") {
                        dismiss()
                    }
                    .foregroundStyle(category.color)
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
            // Category Icon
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
            }
            .scaleEffect(animateContent ? 1.0 : 0.8)
            .opacity(animateContent ? 1.0 : 0.0)
            .animation(.easeOut(duration: 0.6), value: animateContent)
            
            VStack(spacing: 8) {
                Text(category.name)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [category.color, category.color.opacity(0.7)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                
                Text("Genel Kültür İpuçları")
                    .font(.headline)
                    .foregroundStyle(.secondary)
            }
            .scaleEffect(animateContent ? 1.0 : 0.9)
            .opacity(animateContent ? 1.0 : 0.0)
            .animation(.easeOut(duration: 0.6).delay(0.2), value: animateContent)
        }
    }
    
    // MARK: - Tips Content
    private var tipsContent: some View {
        VStack(spacing: 20) {
            ForEach(Array(getTipsForCategory(category).enumerated()), id: \.offset) { index, tip in
                tipCard(tip, index: index)
            }
        }
        .opacity(animateContent ? 1.0 : 0.0)
        .offset(y: animateContent ? 0 : 20)
        .animation(.easeOut(duration: 0.6).delay(0.4), value: animateContent)
    }
    
    // MARK: - Tip Card
    private func tipCard(_ tip: String, index: Int) -> some View {
        HStack(alignment: .top, spacing: 16) {
            // Number Badge
            ZStack {
                Circle()
                    .fill(category.color.opacity(0.1))
                    .frame(width: 32, height: 32)
                
                Text("\(index + 1)")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundStyle(category.color)
            }
            
            // Tip Text
            Text(tip)
                .font(.body)
                .foregroundStyle(.primary)
                .multilineTextAlignment(.leading)
                .lineLimit(nil)
            
            Spacer()
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(category.color.opacity(0.2), lineWidth: 1)
                )
        )
        .shadow(
            color: category.color.opacity(0.1),
            radius: 8,
            x: 0,
            y: 4
        )
        .scaleEffect(animateContent ? 1.0 : 0.95)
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
                category.color.opacity(0.05),
                Color(.systemBackground)
            ]),
            startPoint: .top,
            endPoint: .bottom
        )
    }
    
    // MARK: - Helper Methods
    private func getTipsForCategory(_ category: QuizCategory) -> [String] {
        switch category.name {
        case "Hayvanlar":
            return [
                "Çita dünyanın en hızlı kara hayvanıdır. Saatte 120 km hıza ulaşabilir.",
                "Penguenler sadece Güney Yarımküre'de yaşar, özellikle Antarktika'da.",
                "Ahtapotun 3 kalbi vardır: 2 tanesi kanı solungaçlara, 1 tanesi vücuda pompalar.",
                "Mavi balina en büyük beyne sahiptir, yaklaşık 6 kg ağırlığındadır.",
                "Tüm hayvanlar uyur, ancak bazıları (yunus gibi) tek gözü açık uyur."
            ]
        case "Yazılım":
            return [
                "Swift, Apple tarafından 2014'te iOS ve macOS uygulamaları için geliştirilmiştir.",
                "JavaScript hem frontend hem backend geliştirmede en yaygın kullanılan dildir.",
                "Git'te 'commit', yapılan değişiklikleri repository'ye kalıcı olarak kaydetmek anlamına gelir.",
                "Stack (yığın) Last In First Out (LIFO) prensibini kullanır.",
                "API, Application Programming Interface'in kısaltmasıdır."
            ]
        case "Ekonomi":
            return [
                "Enflasyon, fiyatların genel seviyesinin sürekli artmasıdır.",
                "GSYİH, Gayri Safi Yurt İçi Hasıla'nın kısaltmasıdır.",
                "Kapitalist sistemde fiyatlar arz ve talep dengesi ile belirlenir.",
                "Merkez Bankası'nın temel görevi fiyat istikrarını sağlamaktır.",
                "Para politikası, ekonomiyi yönetmek için kullanılan araçlardan biridir."
            ]
        case "Tarih":
            return [
                "Osmanlı İmparatorluğu 1299'da Osman Gazi tarafından kurulmuştur.",
                "İstanbul 29 Mayıs 1453'te Fatih Sultan Mehmet tarafından fethedilmiştir.",
                "Türkiye Cumhuriyeti 29 Ekim 1923'te kurulmuştur.",
                "Anadolu'da ilk uygarlık Hititler tarafından kurulmuştur.",
                "Türklerin Anadolu'ya girişi 1071 Malazgirt Savaşı ile başlamıştır."
            ]
        case "Bilim":
            return [
                "Oksijen periyodik tabloda 'O' sembolü ile gösterilir.",
                "Merkür güneşe en yakın gezegendir.",
                "DNA, Deoksiribonükleik Asit'in kısaltmasıdır.",
                "Fotosentez, bitkilerin güneş ışığını kullanarak besin üretmesidir.",
                "Atom, maddenin en küçük yapı taşıdır ve çekirdek + elektronlardan oluşur."
            ]
        case "Spor":
            return [
                "FIFA Dünya Kupası 4 yılda bir düzenlenir.",
                "Olimpiyat oyunları 4 yılda bir düzenlenir.",
                "Ace terimi tenis sporunda kullanılır ve servis atışının karşılanamaması anlamına gelir.",
                "Basketbolda 3 sayılık atış 1980'de NBA'de tanıtılmıştır.",
                "Futbolda kırmızı kart, oyuncunun oyundan atılması anlamına gelir."
            ]
        default:
            return ["Bu kategori hakkında ipucu bulunmuyor."]
        }
    }
    
    private func startAnimations() {
        withAnimation {
            animateContent = true
        }
    }
}

#Preview {
    TipsView(category: QuizCategory.categories[0])
}
