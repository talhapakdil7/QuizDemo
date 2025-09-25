//
//  QuizView.swift
//  QuizApp
//
//  Created by Talha Pakdil on 25.09.2025.
//

import SwiftUI

struct QuizView: View {
    let category: QuizCategory
    @State private var questions: [QuizQuestion] = []
    @State private var currentQuestionIndex = 0
    @State private var selectedAnswer: Int? = nil
    @State private var score = 0
    @State private var showResult = false
    @State private var showExplanation = false
    @State private var isAnswered = false
    @State private var timeRemaining = 30
    @State private var timer: Timer?
    @State private var animateQuestion = false
    @State private var animateOptions = false
    @State private var showScore = false
    @State private var isLoading = true
    
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var profileManager: UserProfileManager
    
    var currentQuestion: QuizQuestion? {
        guard currentQuestionIndex < questions.count else { return nil }
        return questions[currentQuestionIndex]
    }
    
    var progress: Double {
        Double(currentQuestionIndex) / Double(questions.count)
    }
    
    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                // Header
                headerSection
                    .padding(.top, geometry.safeAreaInsets.top + 10)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                
                if isLoading {
                    loadingView
                        .padding(.horizontal, 20)
                } else if showScore {
                    scoreView
                        .padding(.horizontal, 20)
                } else if let question = currentQuestion {
                    // Question Content
                    questionContent(question)
                        .padding(.horizontal, 20)
                } else {
                    errorView
                        .padding(.horizontal, 20)
                }
                
                Spacer()
            }
        }
        .background(backgroundGradient)
        .ignoresSafeArea()
        .onAppear {
            print("🚀 QuizView appeared for category: \(category.name)")
            print("🚀 Questions array count: \(questions.count)")
            print("🚀 isLoading: \(isLoading)")
            print("🚀 showScore: \(showScore)")
            loadQuestions()
            startTimer()
        }
        .onDisappear {
            stopTimer()
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(spacing: 16) {
            // Progress Bar
            VStack(spacing: 8) {
                HStack {
                    Text("Soru \(currentQuestionIndex + 1) / \(questions.count)")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.primary)
                    
                    Spacer()
                    
                    Text("\(timeRemaining)s")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundStyle(timeRemaining <= 10 ? .red : .blue)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(
                            Capsule()
                                .fill(timeRemaining <= 10 ? .red.opacity(0.1) : .blue.opacity(0.1))
                        )
                }
                
                ProgressView(value: progress)
                    .progressViewStyle(LinearProgressViewStyle(tint: category.color))
                    .scaleEffect(x: 1, y: 2, anchor: .center)
            }
            
            // Category Info
            HStack {
                Image(systemName: category.icon)
                    .foregroundStyle(category.color)
                Text(category.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundStyle(.secondary)
                Spacer()
            }
        }
    }
    
    // MARK: - Question Content
    private func questionContent(_ question: QuizQuestion) -> some View {
        VStack(spacing: 24) {
            // Question
            VStack(spacing: 16) {
                Text(question.question)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.center)
                    .lineLimit(nil)
                    .scaleEffect(animateQuestion ? 1.0 : 0.95)
                    .opacity(animateQuestion ? 1.0 : 0.0)
                    .animation(.easeOut(duration: 0.5), value: animateQuestion)
                
                // Difficulty Badge
                HStack {
                    Image(systemName: "star.fill")
                        .font(.caption)
                    Text(question.difficulty.rawValue)
                        .font(.caption)
                        .fontWeight(.medium)
                }
                .foregroundStyle(question.difficulty.color)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    Capsule()
                        .fill(question.difficulty.color.opacity(0.1))
                )
            }
            
            // Options
            VStack(spacing: 12) {
                ForEach(Array(question.options.enumerated()), id: \.offset) { index, option in
                    optionButton(option, index: index, question: question)
                }
            }
            .opacity(animateOptions ? 1.0 : 0.0)
            .offset(y: animateOptions ? 0 : 20)
            .animation(.easeOut(duration: 0.6).delay(0.2), value: animateOptions)
            
            // Explanation (if answered)
            if showExplanation, let question = currentQuestion {
                explanationView(question)
                    .transition(.asymmetric(
                        insertion: .move(edge: .bottom).combined(with: .opacity),
                        removal: .move(edge: .bottom).combined(with: .opacity)
                    ))
            }
            
            // Next Button
            if isAnswered {
                nextButton
                    .transition(.asymmetric(
                        insertion: .move(edge: .bottom).combined(with: .opacity),
                        removal: .move(edge: .bottom).combined(with: .opacity)
                    ))
            }
        }
    }
    
    // MARK: - Option Button
    private func optionButton(_ option: String, index: Int, question: QuizQuestion) -> some View {
        Button(action: {
            selectAnswer(index, question: question)
        }) {
            HStack {
                Text(option)
                    .font(.body)
                    .fontWeight(.medium)
                    .foregroundStyle(optionColor(for: index, question: question))
                    .multilineTextAlignment(.leading)
                
                Spacer()
                
                if isAnswered {
                    Image(systemName: iconForOption(index, question: question))
                        .font(.title3)
                        .foregroundStyle(optionColor(for: index, question: question))
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(backgroundColorForOption(index, question: question))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(
                                strokeColorForOption(index, question: question),
                                lineWidth: 2
                            )
                    )
            )
        }
        .disabled(isAnswered)
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - Explanation View
    private func explanationView(_ question: QuizQuestion) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "lightbulb.fill")
                    .foregroundStyle(.yellow)
                Text("Açıklama")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundStyle(.primary)
            }
            
            Text(question.explanation)
                .font(.body)
                .foregroundStyle(.secondary)
                .lineLimit(nil)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(.yellow.opacity(0.3), lineWidth: 1)
                )
        )
    }
    
    // MARK: - Next Button
    private var nextButton: some View {
        Button(action: nextQuestion) {
            HStack {
                Text(currentQuestionIndex < questions.count - 1 ? "Sonraki Soru" : "Sonuçları Gör")
                    .font(.headline)
                    .fontWeight(.bold)
                Image(systemName: "arrow.right.circle.fill")
                    .font(.title3)
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(category.color.gradient)
            )
            .shadow(
                color: category.color.opacity(0.3),
                radius: 8,
                x: 0,
                y: 4
            )
        }
    }
    
    // MARK: - Score View
    private var scoreView: some View {
        VStack(spacing: 24) {
            // Score Circle
            ZStack {
                Circle()
                    .stroke(category.color.opacity(0.2), lineWidth: 8)
                    .frame(width: 120, height: 120)
                
                Circle()
                    .trim(from: 0, to: CGFloat(score) / CGFloat(questions.count))
                    .stroke(category.color, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .frame(width: 120, height: 120)
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 1.0), value: score)
                
                VStack {
                    Text("\(score)")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundStyle(category.color)
                    Text("/ \(questions.count)")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }
            }
            
            // Score Message
            VStack(spacing: 8) {
                Text(scoreMessage)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.center)
                
                Text("\(Int((Double(score) / Double(questions.count)) * 100))% doğru cevap")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            
            // Action Buttons
            VStack(spacing: 12) {
                Button(action: restartQuiz) {
                    HStack {
                        Image(systemName: "arrow.clockwise")
                        Text("Tekrar Oyna")
                    }
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(category.color.gradient)
                    )
                }
                
                Button(action: { dismiss() }) {
                    HStack {
                        Image(systemName: "house.fill")
                        Text("Ana Menü")
                    }
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundStyle(category.color)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(category.color, lineWidth: 2)
                    )
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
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
    
    // MARK: - Loading View
    private var loadingView: some View {
        VStack(spacing: 24) {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: category.color))
                .scaleEffect(1.5)
            
            Text("Sorular yükleniyor...")
                .font(.headline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Error View
    private var errorView: some View {
        VStack(spacing: 24) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 60))
                .foregroundStyle(.red)
            
            Text("Sorular yüklenemedi")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(.primary)
            
            Text("Lütfen tekrar deneyin")
                .font(.body)
                .foregroundStyle(.secondary)
            
            Button(action: loadQuestions) {
                HStack {
                    Image(systemName: "arrow.clockwise")
                    Text("Tekrar Dene")
                }
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundStyle(.white)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(category.color.gradient)
                )
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Helper Methods
    private func loadQuestions() {
        isLoading = true
        print("🔍 Loading questions for category: \(category.name)")
        
        questions = QuizData.shared.getQuestions(for: category.name)
        print("📚 Loaded \(questions.count) questions")
        
        // Fallback: Eğer sorular yüklenmezse test sorusu ekle
        if questions.isEmpty {
            print("⚠️ No questions found, adding test question")
            questions = [
                QuizQuestion(
                    question: "Test sorusu: \(category.name) kategorisinde hangi renk daha güzel?",
                    options: ["Mavi", "Kırmızı", "Yeşil", "Sarı"],
                    correctAnswer: 0,
                    explanation: "Bu bir test sorusudur.",
                    category: category.name,
                    difficulty: .easy
                )
            ]
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            isLoading = false
            print("✅ Loading completed. Questions count: \(questions.count)")
            
            if !questions.isEmpty {
                startAnimations()
            } else {
                print("❌ Still no questions found for category: \(category.name)")
            }
        }
    }
    
    private func startAnimations() {
        withAnimation {
            animateQuestion = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation {
                animateOptions = true
            }
        }
    }
    
    private func selectAnswer(_ index: Int, question: QuizQuestion) {
        guard !isAnswered else { return }
        
        selectedAnswer = index
        isAnswered = true
        stopTimer()
        
        if index == question.correctAnswer {
            score += 1
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            withAnimation {
                showExplanation = true
            }
        }
    }
    
    private func nextQuestion() {
        if currentQuestionIndex < questions.count - 1 {
            currentQuestionIndex += 1
            resetQuestionState()
        } else {
            // Quiz completed, save score
            let finalScore = Int((Double(score) / Double(questions.count)) * 100)
            profileManager.addScore(finalScore)
            profileManager.updateFavoriteCategory(category.name)
            showScore = true
        }
    }
    
    private func resetQuestionState() {
        selectedAnswer = nil
        isAnswered = false
        showExplanation = false
        timeRemaining = 30
        animateQuestion = false
        animateOptions = false
        
        startTimer()
        startAnimations()
    }
    
    private func restartQuiz() {
        currentQuestionIndex = 0
        score = 0
        showScore = false
        resetQuestionState()
    }
    
    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if timeRemaining > 0 {
                timeRemaining -= 1
            } else {
                // Time's up
                if !isAnswered {
                    isAnswered = true
                    stopTimer()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        withAnimation {
                            showExplanation = true
                        }
                    }
                }
            }
        }
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    // MARK: - Option Styling
    private func optionColor(for index: Int, question: QuizQuestion) -> Color {
        guard isAnswered else { return .primary }
        
        if index == question.correctAnswer {
            return .green
        } else if index == selectedAnswer && index != question.correctAnswer {
            return .red
        } else {
            return .secondary
        }
    }
    
    private func backgroundColorForOption(_ index: Int, question: QuizQuestion) -> Color {
        guard isAnswered else { return Color(.systemBackground) }
        
        if index == question.correctAnswer {
            return .green.opacity(0.1)
        } else if index == selectedAnswer && index != question.correctAnswer {
            return .red.opacity(0.1)
        } else {
            return Color(.systemBackground)
        }
    }
    
    private func strokeColorForOption(_ index: Int, question: QuizQuestion) -> Color {
        guard isAnswered else { return .clear }
        
        if index == question.correctAnswer {
            return .green
        } else if index == selectedAnswer && index != question.correctAnswer {
            return .red
        } else {
            return .clear
        }
    }
    
    private func iconForOption(_ index: Int, question: QuizQuestion) -> String {
        if index == question.correctAnswer {
            return "checkmark.circle.fill"
        } else if index == selectedAnswer && index != question.correctAnswer {
            return "xmark.circle.fill"
        } else {
            return ""
        }
    }
    
    private var scoreMessage: String {
        let percentage = Double(score) / Double(questions.count)
        
        switch percentage {
        case 0.9...1.0:
            return "Mükemmel! 🎉"
        case 0.7..<0.9:
            return "Çok İyi! 👏"
        case 0.5..<0.7:
            return "İyi! 👍"
        case 0.3..<0.5:
            return "Orta 📚"
        default:
            return "Daha çok çalış! 💪"
        }
    }
}

#Preview {
    QuizView(category: QuizCategory.categories[0])
}
