//
//  QuizModels.swift
//  QuizApp
//
//  Created by Talha Pakdil on 25.09.2025.
//

import Foundation
import SwiftUI

// MARK: - Quiz Category
struct QuizCategory: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let icon: String
    let color: Color
    let description: String
    let questionCount: Int
    
    static let categories = [
        QuizCategory(
            name: "Hayvanlar",
            icon: "pawprint.fill",
            color: .orange,
            description: "Hayvanlar dünyası hakkında sorular",
            questionCount: 10
        ),
        QuizCategory(
            name: "Yazılım",
            icon: "laptopcomputer",
            color: .blue,
            description: "Programlama ve teknoloji soruları",
            questionCount: 15
        ),
        QuizCategory(
            name: "Ekonomi",
            icon: "chart.line.uptrend.xyaxis",
            color: .green,
            description: "Ekonomi ve finans konuları",
            questionCount: 12
        ),
        QuizCategory(
            name: "Tarih",
            icon: "book.closed.fill",
            color: .purple,
            description: "Tarih ve medeniyet soruları",
            questionCount: 8
        ),
        QuizCategory(
            name: "Bilim",
            icon: "atom",
            color: .red,
            description: "Fen bilimleri ve doğa",
            questionCount: 14
        ),
        QuizCategory(
            name: "Spor",
            icon: "sportscourt.fill",
            color: .yellow,
            description: "Spor ve olimpiyatlar",
            questionCount: 9
        )
    ]
}

// MARK: - Quiz Question
struct QuizQuestion: Identifiable {
    let id = UUID()
    let question: String
    let options: [String]
    let correctAnswer: Int
    let explanation: String
    let category: String
    let difficulty: Difficulty
    
    enum Difficulty: String, CaseIterable {
        case easy = "Kolay"
        case medium = "Orta"
        case hard = "Zor"
        
        var color: Color {
            switch self {
            case .easy: return .green
            case .medium: return .orange
            case .hard: return .red
            }
        }
    }
}

// MARK: - Quiz Data
class QuizData {
    static let shared = QuizData()
    
    private init() {}
    
    func getQuestions(for category: String) -> [QuizQuestion] {
        print("🔍 QuizData: Getting questions for category: '\(category)'")
        
        let questions: [QuizQuestion]
        switch category {
        case "Hayvanlar":
            questions = animalQuestions
            print("🐾 Found \(questions.count) animal questions")
        case "Yazılım":
            questions = softwareQuestions
            print("💻 Found \(questions.count) software questions")
        case "Ekonomi":
            questions = economyQuestions
            print("💰 Found \(questions.count) economy questions")
        case "Tarih":
            questions = historyQuestions
            print("📚 Found \(questions.count) history questions")
        case "Bilim":
            questions = scienceQuestions
            print("🔬 Found \(questions.count) science questions")
        case "Spor":
            questions = sportsQuestions
            print("⚽ Found \(questions.count) sports questions")
        default:
            questions = []
            print("❌ Unknown category: '\(category)'")
        }
        
        return questions
    }
    
    // MARK: - Animal Questions
    private let animalQuestions = [
        QuizQuestion(
            question: "Hangi hayvan en hızlı koşabilir?",
            options: ["Aslan", "Çita", "Leopar", "Kaplan"],
            correctAnswer: 1,
            explanation: "Çita saatte 120 km hıza ulaşabilir ve dünyanın en hızlı kara hayvanıdır.",
            category: "Hayvanlar",
            difficulty: .easy
        ),
        QuizQuestion(
            question: "Penguenler hangi kıtada yaşar?",
            options: ["Kuzey Kutbu", "Antarktika", "Afrika", "Avustralya"],
            correctAnswer: 1,
            explanation: "Penguenler sadece Güney Yarımküre'de, özellikle Antarktika'da yaşar.",
            category: "Hayvanlar",
            difficulty: .easy
        ),
        QuizQuestion(
            question: "Hangi hayvanın 3 kalbi vardır?",
            options: ["Ahtapot", "Yunus", "Köpekbalığı", "Balina"],
            correctAnswer: 0,
            explanation: "Ahtapotun 3 kalbi vardır: 2 tanesi kanı solungaçlara pompalar, 1 tanesi vücuda pompalar.",
            category: "Hayvanlar",
            difficulty: .medium
        ),
        QuizQuestion(
            question: "Hangi hayvan uyumaz?",
            options: ["Köpekbalığı", "Yunus", "Fare", "Hiçbiri"],
            correctAnswer: 3,
            explanation: "Tüm hayvanlar uyur, ancak bazıları (yunus gibi) tek gözü açık uyur.",
            category: "Hayvanlar",
            difficulty: .hard
        ),
        QuizQuestion(
            question: "Hangi hayvan en büyük beyne sahiptir?",
            options: ["İnsan", "Fil", "Balina", "Şempanze"],
            correctAnswer: 2,
            explanation: "Mavi balina en büyük beyne sahiptir, yaklaşık 6 kg ağırlığındadır.",
            category: "Hayvanlar",
            difficulty: .medium
        )
    ]
    
    // MARK: - Software Questions
    private let softwareQuestions = [
        QuizQuestion(
            question: "Swift hangi şirket tarafından geliştirilmiştir?",
            options: ["Google", "Apple", "Microsoft", "Facebook"],
            correctAnswer: 1,
            explanation: "Swift, Apple tarafından 2014 yılında iOS ve macOS uygulamaları için geliştirilmiştir.",
            category: "Yazılım",
            difficulty: .easy
        ),
        QuizQuestion(
            question: "Hangi programlama dili web geliştirmede en yaygın kullanılır?",
            options: ["Python", "JavaScript", "Java", "C++"],
            correctAnswer: 1,
            explanation: "JavaScript hem frontend hem backend geliştirmede en yaygın kullanılan dildir.",
            category: "Yazılım",
            difficulty: .easy
        ),
        QuizQuestion(
            question: "Git'te 'commit' ne anlama gelir?",
            options: ["Dosya silmek", "Değişiklikleri kaydetmek", "Dosya kopyalamak", "Dosya taşımak"],
            correctAnswer: 1,
            explanation: "Commit, yapılan değişiklikleri Git repository'sine kalıcı olarak kaydetmek anlamına gelir.",
            category: "Yazılım",
            difficulty: .medium
        ),
        QuizQuestion(
            question: "Hangi veri yapısı LIFO prensibini kullanır?",
            options: ["Queue", "Stack", "Array", "Linked List"],
            correctAnswer: 1,
            explanation: "Stack (yığın) Last In First Out (LIFO) prensibini kullanır.",
            category: "Yazılım",
            difficulty: .medium
        ),
        QuizQuestion(
            question: "API'nin açılımı nedir?",
            options: ["Application Programming Interface", "Advanced Programming Interface", "Automated Programming Interface", "Application Process Interface"],
            correctAnswer: 0,
            explanation: "API, Application Programming Interface'in kısaltmasıdır.",
            category: "Yazılım",
            difficulty: .easy
        )
    ]
    
    // MARK: - Economy Questions
    private let economyQuestions = [
        QuizQuestion(
            question: "Enflasyon nedir?",
            options: ["Para değerinin artması", "Fiyatların genel seviyesinin artması", "İşsizliğin artması", "Üretimin azalması"],
            correctAnswer: 1,
            explanation: "Enflasyon, fiyatların genel seviyesinin sürekli artmasıdır.",
            category: "Ekonomi",
            difficulty: .easy
        ),
        QuizQuestion(
            question: "GSYİH'nin açılımı nedir?",
            options: ["Gayri Safi Yurt İçi Hasıla", "Gayri Safi Yurt İçi Hizmet", "Gayri Safi Yurt İçi Harcama", "Gayri Safi Yurt İçi Hammadde"],
            correctAnswer: 0,
            explanation: "GSYİH, Gayri Safi Yurt İçi Hasıla'nın kısaltmasıdır.",
            category: "Ekonomi",
            difficulty: .easy
        ),
        QuizQuestion(
            question: "Hangi ekonomik sistemde fiyatlar piyasa tarafından belirlenir?",
            options: ["Komünizm", "Sosyalizm", "Kapitalizm", "Feodalizm"],
            correctAnswer: 2,
            explanation: "Kapitalist sistemde fiyatlar arz ve talep dengesi ile piyasa tarafından belirlenir.",
            category: "Ekonomi",
            difficulty: .medium
        ),
        QuizQuestion(
            question: "Merkez Bankası'nın temel görevi nedir?",
            options: ["Para basmak", "Fiyat istikrarını sağlamak", "Kredi vermek", "Döviz alım satımı"],
            correctAnswer: 1,
            explanation: "Merkez Bankası'nın temel görevi fiyat istikrarını sağlamaktır.",
            category: "Ekonomi",
            difficulty: .medium
        )
    ]
    
    // MARK: - History Questions
    private let historyQuestions = [
        QuizQuestion(
            question: "Osmanlı İmparatorluğu hangi yılda kurulmuştur?",
            options: ["1299", "1300", "1298", "1301"],
            correctAnswer: 0,
            explanation: "Osmanlı İmparatorluğu 1299 yılında Osman Gazi tarafından kurulmuştur.",
            category: "Tarih",
            difficulty: .easy
        ),
        QuizQuestion(
            question: "İstanbul hangi yılda fethedilmiştir?",
            options: ["1452", "1453", "1454", "1455"],
            correctAnswer: 1,
            explanation: "İstanbul 29 Mayıs 1453 tarihinde Fatih Sultan Mehmet tarafından fethedilmiştir.",
            category: "Tarih",
            difficulty: .easy
        ),
        QuizQuestion(
            question: "Türkiye Cumhuriyeti hangi yılda kurulmuştur?",
            options: ["1922", "1923", "1924", "1925"],
            correctAnswer: 1,
            explanation: "Türkiye Cumhuriyeti 29 Ekim 1923 tarihinde kurulmuştur.",
            category: "Tarih",
            difficulty: .easy
        )
    ]
    
    // MARK: - Science Questions
    private let scienceQuestions = [
        QuizQuestion(
            question: "Hangi element periyodik tabloda 'O' ile gösterilir?",
            options: ["Altın", "Oksijen", "Gümüş", "Bakır"],
            correctAnswer: 1,
            explanation: "Oksijen periyodik tabloda 'O' sembolü ile gösterilir.",
            category: "Bilim",
            difficulty: .easy
        ),
        QuizQuestion(
            question: "Hangi gezegen güneşe en yakındır?",
            options: ["Venüs", "Merkür", "Mars", "Dünya"],
            correctAnswer: 1,
            explanation: "Merkür güneşe en yakın gezegendir.",
            category: "Bilim",
            difficulty: .easy
        ),
        QuizQuestion(
            question: "DNA'nın açılımı nedir?",
            options: ["Deoksiribonükleik Asit", "Deoksiribonükleik Atom", "Deoksiribonükleik Amino", "Deoksiribonükleik Asit"],
            correctAnswer: 0,
            explanation: "DNA, Deoksiribonükleik Asit'in kısaltmasıdır.",
            category: "Bilim",
            difficulty: .medium
        )
    ]
    
    // MARK: - Sports Questions
    private let sportsQuestions = [
        QuizQuestion(
            question: "FIFA Dünya Kupası kaç yılda bir düzenlenir?",
            options: ["2 yıl", "3 yıl", "4 yıl", "5 yıl"],
            correctAnswer: 2,
            explanation: "FIFA Dünya Kupası 4 yılda bir düzenlenir.",
            category: "Spor",
            difficulty: .easy
        ),
        QuizQuestion(
            question: "Olimpiyat oyunları kaç yılda bir düzenlenir?",
            options: ["2 yıl", "3 yıl", "4 yıl", "5 yıl"],
            correctAnswer: 2,
            explanation: "Olimpiyat oyunları 4 yılda bir düzenlenir.",
            category: "Spor",
            difficulty: .easy
        ),
        QuizQuestion(
            question: "Hangi spor dalında 'ace' terimi kullanılır?",
            options: ["Futbol", "Tenis", "Basketbol", "Voleybol"],
            correctAnswer: 1,
            explanation: "Ace terimi tenis sporunda kullanılır ve servis atışının karşılanamaması anlamına gelir.",
            category: "Spor",
            difficulty: .medium
        )
    ]
}
