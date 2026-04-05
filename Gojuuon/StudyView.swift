import SwiftUI

struct StudyView: View {
    @EnvironmentObject var gameModel: GameModel
    @StateObject private var tts = PronunciationManager()
    @Environment(\.dismiss) var dismiss

    @State private var isFlipped = false
    @State private var flipDegrees = 0.0
    @State private var isAnimating = false
    @State private var cardOffset: CGFloat = 0
    @State private var cardOpacity: Double = 1
    @State private var isComplete = false

    var currentCard: KanaCard? { gameModel.deck.first }

    var body: some View {
        ZStack {
            Color.appBg.ignoresSafeArea()

            if isComplete {
                CompleteView()
                    .environmentObject(gameModel)
                    .transition(.opacity)
            } else {
                VStack(spacing: 0) {
                    topBar
                    statsRow
                    Spacer()
                    cardArea
                    Spacer()
                    actionButtons
                    progressBar
                }
            }
        }
        .navigationBarHidden(true)
        .onChange(of: gameModel.isComplete) { newVal in
            if newVal {
                withAnimation(.easeInOut(duration: 0.4)) {
                    isComplete = true
                }
            }
        }
    }

    // MARK: - Top bar

    private var topBar: some View {
        HStack {
            Button { dismiss() } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundColor(.appText.opacity(0.6))
                    .frame(width: 44, height: 44)
            }
            Spacer()
            Text("五十音図")
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(.appText)
            Spacer()
            // balance
            Color.clear.frame(width: 44, height: 44)
        }
        .padding(.horizontal, 8)
        .padding(.top, 4)
    }

    // MARK: - Stats row

    private var statsRow: some View {
        HStack(spacing: 16) {
            statChip(
                label: "已记住",
                value: "\(gameModel.knownCount)",
                color: .appGreen
            )
            statChip(
                label: "剩余",
                value: "\(gameModel.deck.count)",
                color: .appText.opacity(0.5)
            )
            statChip(
                label: "总数",
                value: "\(gameModel.totalCards)",
                color: .appGold
            )
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 4)
    }

    private func statChip(label: String, value: String, color: Color) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(color)
            Text(label)
                .font(.system(size: 11))
                .foregroundColor(.appText.opacity(0.35))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Color.appCard)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    // MARK: - Card area

    private var cardArea: some View {
        ZStack {
            // Stack shadow layers
            if gameModel.deck.count > 2 {
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.appCard.opacity(0.4))
                    .frame(width: 300, height: 340)
                    .offset(y: -12)
                    .scaleEffect(0.9)
            }
            if gameModel.deck.count > 1 {
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.appCard.opacity(0.65))
                    .frame(width: 300, height: 340)
                    .offset(y: -6)
                    .scaleEffect(0.95)
            }

            // Main card
            if let card = currentCard {
                ZStack {
                    // Front
                    CardFace(content: {
                        VStack(spacing: 16) {
                            if card.errorCount > 0 {
                                HStack {
                                    Spacer()
                                    Text("\(card.errorCount)✗")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(Color.appRed)
                                        .clipShape(Capsule())
                                }
                                .padding(.horizontal, 20)
                                .padding(.top, 16)
                            } else {
                                Spacer().frame(height: 36)
                            }
                            Spacer()
                            Text(gameModel.frontChar(for: card))
                                .font(.system(size: 96, weight: .light))
                                .foregroundColor(.appText)
                            Spacer()
                            Text("认识 → 直接移除  ·  忘了 → 翻牌查看")
                                .font(.system(size: 12))
                                .foregroundColor(.appText.opacity(0.2))
                                .padding(.bottom, 20)
                        }
                    })
                    .opacity(isFlipped ? 0 : 1)
                    .rotation3DEffect(.degrees(flipDegrees), axis: (x: 0, y: 1, z: 0))

                    // Back
                    CardFace(content: {
                        VStack(spacing: 12) {
                            Spacer()
                            Text(gameModel.backChar(for: card))
                                .font(.system(size: 72, weight: .medium))
                                .foregroundColor(.appGold)
                            Text(card.roma)
                                .font(.system(size: 22, weight: .light))
                                .foregroundColor(.appText.opacity(0.5))
                                .opacity(gameModel.selectedMode != .kanaToRoma ? 1 : 0)
                            Spacer()
                            // Pronunciation button
                            Button {
                                tts.speak(card.hira)
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: "speaker.wave.2.fill")
                                        .font(.system(size: 14))
                                    Text("发音")
                                        .font(.system(size: 14, weight: .medium))
                                }
                                .foregroundColor(.appGold)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 10)
                                .background(Color.appGold.opacity(0.12))
                                .clipShape(Capsule())
                                .overlay(Capsule().strokeBorder(Color.appGold.opacity(0.3), lineWidth: 1))
                            }
                            .padding(.bottom, 24)
                        }
                    })
                    .opacity(isFlipped ? 1 : 0)
                    .rotation3DEffect(.degrees(flipDegrees - 180), axis: (x: 0, y: 1, z: 0))
                }
                .frame(width: 300, height: 340)
                .offset(x: cardOffset)
                .opacity(cardOpacity)
            }
        }
        .frame(height: 360)
    }

    // MARK: - Action buttons

    private var actionButtons: some View {
        Group {
            if !isFlipped {
                // Before flip: two choices
                HStack(spacing: 16) {
                    ActionButton(title: "我忘了", icon: "xmark", color: .appRed) {
                        if !isAnimating {
                            // Flip to show answer
                            flipCard()
                        }
                    }
                    ActionButton(title: "我认识", icon: "checkmark", color: .appGreen) {
                        if !isAnimating, let card = currentCard {
                            // Directly remove — no flip needed
                            advanceCard(card: card, known: true)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 12)
                .transition(.opacity)
            } else {
                // After flip (forgotten): show "放到底部"
                if let card = currentCard {
                    ActionButton(title: "放到底部", icon: "arrow.down.to.line", color: .appRed) {
                        if !isAnimating {
                            advanceCard(card: card, known: false)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 12)
                    .transition(.opacity)
                }
            }
        }
        .animation(.easeInOut(duration: 0.2), value: isFlipped)
    }

    // MARK: - Progress bar

    private var progressBar: some View {
        VStack(spacing: 6) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.appText.opacity(0.08))
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.appGreen)
                        .frame(width: geo.size.width * gameModel.progressFraction)
                        .animation(.easeInOut(duration: 0.4), value: gameModel.progressFraction)
                }
            }
            .frame(height: 4)
            .padding(.horizontal, 20)

            Text("\(Int(gameModel.progressFraction * 100))%")
                .font(.system(size: 12))
                .foregroundColor(.appText.opacity(0.3))
        }
        .padding(.bottom, 40)
    }

    // MARK: - Helpers

    private func flipCard() {
        guard !isAnimating else { return }
        isAnimating = true
        withAnimation(.easeInOut(duration: 0.4)) {
            flipDegrees += 180
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            isFlipped = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            isAnimating = false
        }
    }

    private func advanceCard(card: KanaCard, known: Bool) {
        guard !isAnimating else { return }
        isAnimating = true

        let direction: CGFloat = known ? 80 : -80
        withAnimation(.easeIn(duration: 0.25)) {
            cardOffset = direction
            cardOpacity = 0
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) {
            if known {
                gameModel.markKnown(card)
            } else {
                gameModel.markForgot(card)
            }
            cardOffset = 0
            cardOpacity = 0
            isFlipped = false
            flipDegrees = 0

            withAnimation(.easeOut(duration: 0.2)) {
                cardOpacity = 1
            }
            isAnimating = false
        }
    }
}

// MARK: - Card Face

struct CardFace<Content: View>: View {
    let content: () -> Content

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.appCard)
                .shadow(color: .black.opacity(0.3), radius: 16, x: 0, y: 8)
            content()
        }
    }
}

// MARK: - Action Button

struct ActionButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void

    @State private var isPressed = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
            }
            .foregroundColor(color)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(color.opacity(0.12))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(color.opacity(0.3), lineWidth: 1)
            )
            .scaleEffect(isPressed ? 0.97 : 1.0)
        }
        .buttonStyle(.plain)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
    }
}
