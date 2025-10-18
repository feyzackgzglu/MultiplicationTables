//
//  ContentView.swift
//  MultiplicationTables
//
//  Created by Feyza on 17.10.2025.
//

import SwiftUI
import CoreData

struct Question {
    let text: String
    let answer: Int
    let multiplicand: Int
    let multiplier: Int
    
    init(multiplicand: Int, multiplier: Int) {
        self.multiplicand = multiplicand
        self.multiplier = multiplier
        self.text = "\(multiplicand) × \(multiplier) = ?"
        self.answer = multiplicand * multiplier
    }
}

struct ContentView: View {
    
    enum GameState {
        case settings
        case playing
        case finished
    }
    
    @State private var gameState: GameState = .settings
    @State private var questions: [Question] = []
    @State private var currentQuestionIndex = 0
    @State private var userAnswer = ""
    @State private var score = 0
    @State private var selectedTables: Set<Int> = [2,3,4,5]
    @State private var questionCount = 10
    @State private var showingResult = false
    @State private var isCorrect = false
    
    var currentQuestion: Question? {
        guard currentQuestionIndex < questions.count else { return nil }
        return questions[currentQuestionIndex]
    }
    
    var progress: Double {
        guard !questions.isEmpty else { return 0 }
        return Double(currentQuestionIndex) / Double(questions.count)
    }
    
    var percentage: Double {
        guard !questions.isEmpty else { return 0 }
        return Double(score) / Double(questions.count) * 100
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient (
                    gradient: Gradient(colors: [Color.blue.opacity(0.3), Color.purple.opacity(0.3)]), startPoint: .topLeading, endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 30) {
                    switch gameState {
                    case .settings:
                        settingsView
                    case .playing:
                        gameView
                    case .finished:
                        resultsView
                    }
                }
                .padding()
            }
        }
    }
    
    private var settingsView: some View {
        VStack(spacing: 30) {
            Text("Çarpım Tablosu Pratiği")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            VStack(alignment: .leading) {
                Text("Hangi tabloları pratik etmek istiyorsun?")
                    .font(.headline)
                
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 20) {
                    ForEach(2...12, id: \.self) { table in
                        Button(action: {
                            if selectedTables.contains(table) {
                                selectedTables.remove(table)
                            } else {
                                selectedTables.insert(table)
                            }
                            
                        }) {
                            Text("\(table)")
                                .font(.title2)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .frame(width: 50, height: 50)
                                .background(
                                    selectedTables.contains(table) ?
                                    Color.green : Color.gray.opacity(0.6)
                                )
                                .clipShape(Circle())
                        }
                    }
                }
            }
            
            VStack(alignment: .leading, spacing: 15){
                Text("Kaç soru çözmek istiyorsun?")
                    .font(.headline)
                
                HStack(spacing: 20) {
                    ForEach([5, 10, 20], id: \.self) { count in
                        Button(action: {
                            questionCount = count
                        }) {
                            Text("\(count)")
                                .font(.title2)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .frame(width: 60, height: 50)
                                .background(
                                    questionCount == count ?
                                    Color.green : Color.gray.opacity(0.6)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                            
                        }
                        
                    }
                }
                
            }
            Spacer()
            
            Button(action: startGame) {
                Text("Oyunu Başlat!")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 60)
                    .background(
                        selectedTables.isEmpty ?
                        Color.gray : Color.green
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 15))
                    
            }
            .disabled(selectedTables.isEmpty)
            
        }
    }
    
    private var gameView: some View {
        VStack(spacing: 30){
            VStack() {
                HStack {
                    Text("Soru \(currentQuestionIndex + 1)/\(questionCount)")
                        .font(.headline)
                    Spacer()
                    Text("Skor: \(score)")
                        .font(.headline)
                        .foregroundColor(.green)
                }
                
                ProgressView(value: progress)
                    .progressViewStyle(LinearProgressViewStyle(tint: .blue))
                    .scaleEffect(x: 1, y: 2, anchor: .center)
            }
            .padding(.horizontal)
            Spacer()
            
            if let question = currentQuestion {
                VStack(spacing: 20){
                    Text(question.text)
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.center)
                    
                    HStack{
                        TextField("Cevabını yaz", text: $userAnswer)
                            .font(.title)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.center)
                            .frame(width: 120)
                        
                        Button("Gönder") {
                            submitAnswer()
                        }
                        .font(.title2)
                        .fontWeight(.semibold)
                        .frame(width: 100, height: 50)
                        .background(Color.blue)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .disabled(userAnswer.isEmpty)
                    }
                    
                }
                .padding()
                .background(Color.white.opacity(0.9))
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .shadow(radius: 10)
                .scaleEffect(showingResult ? 1.05 : 1.0)
                .animation(.easeOut(duration: 0.3), value: showingResult)
            }
            Spacer()
            
            if showingResult {
                VStack {
                    Image(systemName: isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .font(.system(size: 60))
                        .foregroundColor(isCorrect ? .green : .red)
                    
                    Text(isCorrect ? "Doğru! 🎉" : "Yanlış 😔")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(isCorrect ? .green: .red)
                }
                .transition(.scale.combined(with: .opacity))
            }
            
        }
        
    }
    
    private var resultsView: some View {
        VStack(spacing: 30) {
            Text("Oyun Bitti!")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            VStack(spacing: 20) {
                Text("Skorun:")
                    .font(.title2)
                
                Text("\(score) / \(questions.count)")
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundColor(.blue)
                
                Text("%\(Int(percentage)) Doğru")
                    .font(.title)
                    .foregroundColor(percentage >= 80 ? .green : percentage >= 60 ? .orange: .red)
            }
            
            .padding()
            .background(Color.white.opacity(0.9))
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .shadow(radius: 10)
            
            Button(action: resetGame) {
                            Text("Tekrar Oyna 🔄")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 60)
                                .background(Color.blue)
                                .clipShape(RoundedRectangle(cornerRadius: 15))
                        }
        }
    }
    
    private func generateQuestions() {
            questions.removeAll()
            
            for _ in 0..<questionCount {
                let multiplicand = selectedTables.randomElement() ?? 2
                let multiplier = Int.random(in: 1...12)
                let question = Question(multiplicand: multiplicand, multiplier: multiplier)
                questions.append(question)
            }
        }
    
    private func startGame() {
            generateQuestions()
            currentQuestionIndex = 0
            score = 0
            userAnswer = ""
            gameState = .playing
            showingResult = false
        }
    
    private func submitAnswer() {
            guard let question = currentQuestion,
                  let answer = Int(userAnswer) else { return }
            
            isCorrect = answer == question.answer
            
            if isCorrect {
                score += 1
            }
            
            showingResult = true
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                nextQuestion()
            }
        }
        
        private func nextQuestion() {
            showingResult = false
            userAnswer = ""
            
            if currentQuestionIndex < questions.count - 1 {
                currentQuestionIndex += 1
            } else {
                gameState = .finished
            }
        }
    
        private func resetGame() {
                gameState = .settings
                questions.removeAll()
                currentQuestionIndex = 0
                score = 0
                userAnswer = ""
                showingResult = false
            }
    
        private var motivationalMessage: String {
                switch percentage {
                case 90...100:
                    return "Harika! Sen bir çarpım tablosu şampiyonusun! 🌟"
                case 80..<90:
                    return "Çok iyi! Neredeyse mükemmel! 👏"
                case 60..<80:
                    return "İyi iş! Biraz daha pratik yaparsan daha da iyi olacaksın! 💪"
                default:
                    return "Hiç sorun değil! Pratik yapmaya devam et! 🚀"
                }
            }
    
}

#Preview {
    ContentView()
}
