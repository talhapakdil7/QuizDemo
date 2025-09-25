//
//  LoginView.swift
//  QuizApp
//
//  Created by Talha Pakdil on 25.09.2025.
//

import SwiftUI
import AuthenticationServices
import LocalAuthentication
import Combine

struct LoginView: View {
    @State private var username = ""
    @State private var password = ""
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var isLoading = false
    @State private var showBiometricAlert = false
    @State private var biometricType: LABiometryType = .none
    @State private var animateGradient = false
    @State private var animateIcons = false
    @State private var pulseAnimation = false
    
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var profileManager: UserProfileManager
    
    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(spacing: 0) {
                    // Header Section
                    headerSection
                        .padding(.top, geometry.safeAreaInsets.top + 20)
                        .padding(.bottom, 40)
                    
                    // Form Section
                    formSection
                        .padding(.horizontal, 24)
                    
                    Spacer(minLength: 40)
                    
                    // Footer Section
                    footerSection
                        .padding(.bottom, geometry.safeAreaInsets.bottom + 20)
                }
                .frame(minHeight: geometry.size.height)
            }
        }
        .background(backgroundGradient)
        .ignoresSafeArea()
        .alert("Giriş Hatası", isPresented: $showAlert) {
            Button("Tamam", role: .cancel) { }
        } message: {
            Text(alertMessage)
        }
        .alert("Biometric Giriş", isPresented: $showBiometricAlert) {
            Button("Kullanıcı Adı/Şifre", role: .cancel) { }
            Button("Biometric Giriş") {
                authenticateWithBiometrics()
            }
        } message: {
            Text("Biometric giriş kullanmak ister misiniz?")
        }
        .onChange(of: profileManager.isLoggedIn) { isLoggedIn in
            // Login state changed, no need to handle here as it's managed by the app
        }
        .onAppear {
            checkBiometricAvailability()
            startAnimations()
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(spacing: 32) {
            // Animated App Icon with Particles
            ZStack {
                // Outer glow rings
                ForEach(0..<3, id: \.self) { index in
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [.blue.opacity(0.3), .purple.opacity(0.3), .pink.opacity(0.3)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 2
                        )
                        .frame(width: 140 + CGFloat(index * 20), height: 140 + CGFloat(index * 20))
                        .opacity(animateIcons ? 0.6 : 0.2)
                        .scaleEffect(animateIcons ? 1.1 : 0.9)
                        .animation(
                            .easeInOut(duration: 2.0)
                            .repeatForever(autoreverses: true)
                            .delay(Double(index) * 0.3),
                            value: animateIcons
                        )
                }
                
                // Main icon container
                ZStack {
                    // Glassmorphism background
                    Circle()
                        .fill(.ultraThinMaterial)
                        .overlay(
                            Circle()
                                .stroke(
                                    LinearGradient(
                                        colors: [.blue, .purple, .pink],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 3
                                )
                        )
                        .frame(width: 120, height: 120)
                        .scaleEffect(pulseAnimation ? 1.05 : 1.0)
                        .animation(
                            .easeInOut(duration: 1.5)
                            .repeatForever(autoreverses: true),
                            value: pulseAnimation
                        )
                    
                    // Animated brain icon
                    Image(systemName: "brain.head.profile")
                        .font(.system(size: 50, weight: .medium))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.blue, .purple, .pink, .orange],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .rotationEffect(.degrees(animateIcons ? 360 : 0))
                        .animation(
                            .linear(duration: 8.0)
                            .repeatForever(autoreverses: false),
                            value: animateIcons
                        )
                    
                    // Floating particles
                    ForEach(0..<6, id: \.self) { index in
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [.blue.opacity(0.8), .purple.opacity(0.6)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 4, height: 4)
                            .offset(
                                x: cos(Double(index) * .pi / 3) * 80,
                                y: sin(Double(index) * .pi / 3) * 80
                            )
                            .opacity(animateIcons ? 0.8 : 0.3)
                            .scaleEffect(animateIcons ? 1.2 : 0.8)
                            .animation(
                                .easeInOut(duration: 3.0)
                                .repeatForever(autoreverses: true)
                                .delay(Double(index) * 0.2),
                                value: animateIcons
                            )
                    }
                }
            }
            
            // Title with gradient text
            VStack(spacing: 12) {
                Text("Quiz Uygulaması")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.blue, .purple, .pink],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .scaleEffect(animateIcons ? 1.02 : 1.0)
                    .animation(
                        .easeInOut(duration: 2.0)
                        .repeatForever(autoreverses: true),
                        value: animateIcons
                    )
                
                Text("Hesabınızla giriş yapın")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .opacity(animateIcons ? 0.8 : 1.0)
                    .animation(
                        .easeInOut(duration: 1.5)
                        .repeatForever(autoreverses: true),
                        value: animateIcons
                    )
            }
        }
    }
    
    // MARK: - Form Section
    private var formSection: some View {
        VStack(spacing: 28) {
            // Username Field
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) {
                    Image(systemName: "person.circle.fill")
                        .font(.title2)
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.blue, .purple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .scaleEffect(animateIcons ? 1.1 : 1.0)
                        .animation(
                            .easeInOut(duration: 1.5)
                            .repeatForever(autoreverses: true),
                            value: animateIcons
                        )
                    
                    Text("Kullanıcı Adı")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.primary)
                }
                
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(.ultraThinMaterial)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(
                                    LinearGradient(
                                        colors: username.isEmpty ? [.gray.opacity(0.3)] : [.blue, .purple],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    ),
                                    lineWidth: 2
                                )
                        )
                        .frame(height: 56)
                    
                    TextField("Kullanıcı adınızı girin", text: $username)
                        .textInputAutocapitalization(.never)
                        .disableAutocorrection(true)
                        .padding(.horizontal, 20)
                        .accessibilityLabel("Kullanıcı adı giriş alanı")
                }
            }
            
            // Password Field
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) {
                    Image(systemName: "lock.circle.fill")
                        .font(.title2)
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.purple, .pink],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .scaleEffect(animateIcons ? 1.1 : 1.0)
                        .animation(
                            .easeInOut(duration: 1.5)
                            .repeatForever(autoreverses: true)
                            .delay(0.3),
                            value: animateIcons
                        )
                    
                    Text("Şifre")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.primary)
                }
                
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(.ultraThinMaterial)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(
                                    LinearGradient(
                                        colors: password.isEmpty ? [.gray.opacity(0.3)] : [.purple, .pink],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    ),
                                    lineWidth: 2
                                )
                        )
                        .frame(height: 56)
                    
                    SecureField("Şifrenizi girin", text: $password)
                        .padding(.horizontal, 20)
                        .accessibilityLabel("Şifre giriş alanı")
                }
            }
            
            // Login Button
            Button(action: login) {
                HStack(spacing: 12) {
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.9)
                    } else {
                        Image(systemName: "arrow.right.circle.fill")
                            .font(.title2)
                            .scaleEffect(animateIcons ? 1.1 : 1.0)
                            .animation(
                                .easeInOut(duration: 1.0)
                                .repeatForever(autoreverses: true),
                                value: animateIcons
                            )
                    }
                    Text("Giriş Yap")
                        .font(.headline)
                        .fontWeight(.bold)
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 60)
                .background(
                    ZStack {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(
                                LinearGradient(
                                    colors: [.blue, .purple, .pink, .orange],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        
                        RoundedRectangle(cornerRadius: 20)
                            .fill(.white.opacity(0.2))
                            .blendMode(.overlay)
                    }
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(
                            LinearGradient(
                                colors: [.white.opacity(0.3), .clear],
                                startPoint: .top,
                                endPoint: .bottom
                            ),
                            lineWidth: 1
                        )
                )
                .shadow(
                    color: .blue.opacity(0.3),
                    radius: 10,
                    x: 0,
                    y: 5
                )
            }
            .disabled(username.isEmpty || password.isEmpty || isLoading)
            .opacity(username.isEmpty || password.isEmpty ? 0.6 : 1.0)
            .scaleEffect(username.isEmpty || password.isEmpty ? 0.98 : 1.0)
            .animation(.easeInOut(duration: 0.2), value: username.isEmpty || password.isEmpty)
            .accessibilityLabel("Giriş yap butonu")
            
            // Biometric Login Button
            if biometricType != .none {
                Button(action: { showBiometricAlert = true }) {
                    HStack(spacing: 12) {
                        Image(systemName: biometricIcon)
                            .font(.title2)
                            .scaleEffect(animateIcons ? 1.1 : 1.0)
                            .animation(
                                .easeInOut(duration: 1.2)
                                .repeatForever(autoreverses: true)
                                .delay(0.5),
                                value: animateIcons
                            )
                        Text("Biometric Giriş")
                            .font(.headline)
                            .fontWeight(.semibold)
                    }
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.blue, .purple],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(.ultraThinMaterial)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(
                                        LinearGradient(
                                            colors: [.blue, .purple],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        ),
                                        lineWidth: 2
                                    )
                            )
                    )
                }
                .accessibilityLabel("Biometric giriş butonu")
            }
        }
    }
    
    // MARK: - Footer Section
    private var footerSection: some View {
        VStack(spacing: 16) {
            // Sign in with Apple Button
            SignInWithAppleButton(
                onRequest: { request in
                    request.requestedScopes = [.fullName, .email]
                },
                onCompletion: { result in
                    handleSignInWithApple(result)
                }
            )
            .signInWithAppleButtonStyle(colorScheme == .dark ? .white : .black)
            .frame(height: 50)
            .cornerRadius(12)
            
                // Register Link
                HStack {
                    Text("Hesabınız yok mu?")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    
                    Button("Kayıt Ol") {
                        // Kayıt olma işlevi buraya eklenecek
                    }
                    .font(.subheadline)
                    .foregroundStyle(.blue)
                }
                
                // Debug Reset Buttons
                VStack(spacing: 8) {
                    Button("Reset Profile (Debug)") {
                        profileManager.resetProfile()
                    }
                    .font(.caption)
                    .foregroundStyle(.red)
                    
                    Button("Clear All Data (Debug)") {
                        profileManager.clearAllUserDefaults()
                    }
                    .font(.caption)
                    .foregroundStyle(.orange)
                }
                .padding(.top, 10)
        }
        .padding(.horizontal, 24)
    }
    
    // MARK: - Background
    private var backgroundGradient: some View {
        ZStack {
            animatedBackgroundGradient
            floatingOrbs
        }
    }
    
    private var animatedBackgroundGradient: some View {
        LinearGradient(
            gradient: Gradient(colors: [
                Color(.systemBackground),
                Color.blue.opacity(0.1),
                Color.purple.opacity(0.1),
                Color.pink.opacity(0.1),
                Color(.systemBackground)
            ]),
            startPoint: animateGradient ? .topLeading : .bottomTrailing,
            endPoint: animateGradient ? .bottomTrailing : .topLeading
        )
        .animation(
            .easeInOut(duration: 8.0)
            .repeatForever(autoreverses: true),
            value: animateGradient
        )
    }
    
    private var floatingOrbs: some View {
        ForEach(0..<4, id: \.self) { index in
            floatingOrb(at: index)
        }
    }
    
    private func floatingOrb(at index: Int) -> some View {
        let colors: [Color] = [.blue, .purple, .pink, .orange]
        let baseColor = colors[index]
        
        return Circle()
            .fill(
                RadialGradient(
                    colors: [
                        baseColor.opacity(0.3),
                        baseColor.opacity(0.1),
                        .clear
                    ],
                    center: .center,
                    startRadius: 0,
                    endRadius: 100
                )
            )
            .frame(width: 200, height: 200)
            .offset(orbOffset(for: index))
            .opacity(animateGradient ? 0.6 : 0.3)
            .scaleEffect(animateGradient ? 1.2 : 0.8)
            .animation(
                .easeInOut(duration: 6.0)
                .repeatForever(autoreverses: true)
                .delay(Double(index) * 1.5),
                value: animateGradient
            )
    }
    
    private func orbOffset(for index: Int) -> CGSize {
        let angle = Double(index) * .pi / 2 + Double(animateGradient ? 1 : 0)
        return CGSize(
            width: cos(angle) * 150,
            height: sin(angle) * 100
        )
    }
    
    // MARK: - Biometric Icon
    private var biometricIcon: String {
        switch biometricType {
        case .faceID:
            return "faceid"
        case .touchID:
            return "touchid"
        default:
            return "person.badge.key"
        }
    }
    
    // MARK: - Methods
    private func login() {
        guard !username.isEmpty && !password.isEmpty else {
            alertMessage = "Lütfen tüm alanları doldurun."
            showAlert = true
            return
        }
        
        isLoading = true
        
        // Simulate network delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            if username == "admin" && password == "123456" {
                profileManager.login(username: username, email: "admin@quizapp.com")
            } else {
                alertMessage = "Kullanıcı adı veya şifre hatalı.\n\nTest için:\nKullanıcı adı: admin\nŞifre: 123456"
                showAlert = true
            }
            isLoading = false
        }
    }
    
    private func checkBiometricAvailability() {
        let context = LAContext()
        var error: NSError?
        
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            biometricType = context.biometryType
        }
    }
    
    private func authenticateWithBiometrics() {
        let context = LAContext()
        let reason = "Quiz uygulamasına giriş yapmak için biometric doğrulama gereklidir."
        
        context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) { success, error in
            DispatchQueue.main.async {
                if success {
                    // Biometric authentication successful
                    profileManager.login(username: "admin", email: "admin@quizapp.com")
                } else {
                    alertMessage = "Biometric doğrulama başarısız: \(error?.localizedDescription ?? "Bilinmeyen hata")"
                    showAlert = true
                }
            }
        }
    }
    
    private func handleSignInWithApple(_ result: Result<ASAuthorization, Error>) {
        switch result {
        case .success(let authorization):
            // Handle successful Sign in with Apple
            if let credential = authorization.credential as? ASAuthorizationAppleIDCredential {
                // Process the credential
                let username = credential.fullName?.givenName ?? "Apple User"
                let email = credential.email ?? "apple@icloud.com"
                profileManager.login(username: username, email: email)
            }
        case .failure(let error):
            alertMessage = "Apple ile giriş hatası: \(error.localizedDescription)"
            showAlert = true
        }
    }
    
    // MARK: - Animation Methods
    private func startAnimations() {
        withAnimation {
            animateGradient = true
            animateIcons = true
            pulseAnimation = true
        }
    }
}

#Preview {
    LoginView()
}
