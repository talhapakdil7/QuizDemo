//
//  ContentView.swift
//  QuizApp
//
//  Created by Talha Pakdil on 25.09.2025.
//

import SwiftUI

struct ContentView: View {
    @State private var showTestQuiz = false
    
    var body: some View {
        VStack {
            CategorySelectionView()
            
            // Test Button
            Button(action: {
                print("🧪 Test Quiz button pressed")
                showTestQuiz = true
            }) {
                HStack {
                    Image(systemName: "play.fill")
                    Text("Test Quiz")
                }
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundStyle(.white)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(.red.gradient)
                )
            }
            .padding()
        }
        .fullScreenCover(isPresented: $showTestQuiz) {
            QuizView(category: QuizCategory.categories[0])
        }
    }
}

#Preview {
    ContentView()
}