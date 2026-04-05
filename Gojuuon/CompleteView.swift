import SwiftUI

struct CompleteView: View {
    @EnvironmentObject var gameModel: GameModel
    @Environment(\.dismiss) var dismiss

    var body: some View {
        ZStack {
            Color.appBg.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 28) {
                    // Success icon
                    ZStack {
                        Circle()
                            .fill(Color.appGreen.opacity(0.12))
                            .frame(width: 100, height: 100)
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 56))
                            .foregroundColor(.appGreen)
                    }
                    .padding(.top, 48)

                    // Title
                    VStack(spacing: 6) {
                        Text("全部完成！")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.appText)
                        Text("一次认识率")
                            .font(.system(size: 14))
                            .foregroundColor(.appText.opacity(0.35))
                    }

                    // Big rate
                    Text(String(format: "%.0f%%", gameModel.firstTryRate * 100))
                        .font(.system(size: 80, weight: .bold))
                        .foregroundColor(.appGold)

                    // Stats grid
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        StatBox(label: "总卡片数", value: "\(gameModel.totalCards)", color: .appText)
                        StatBox(
                            label: "一次记住",
                            value: "\(Int(Double(gameModel.totalCards) * gameModel.firstTryRate))",
                            color: .appGreen
                        )
                        StatBox(
                            label: "重复次数",
                            value: "\(gameModel.originalCards.reduce(0) { $0 + $1.errorCount })",
                            color: .appRed
                        )
                        StatBox(
                            label: "出错字符",
                            value: "\(gameModel.originalCards.filter { $0.errorCount > 0 }.count)",
                            color: .appRed.opacity(0.8)
                        )
                    }
                    .padding(.horizontal, 20)

                    // Error distribution
                    if !gameModel.topErrors.isEmpty {
                        VStack(alignment: .leading, spacing: 14) {
                            Text("重点复习")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(.appText)
                                .padding(.horizontal, 20)

                            let maxErr = gameModel.topErrors.first?.1 ?? 1
                            VStack(spacing: 8) {
                                ForEach(gameModel.topErrors, id: \.0.id) { card, count in
                                    HStack(spacing: 12) {
                                        Text(card.kata)
                                            .font(.system(size: 20, weight: .medium))
                                            .foregroundColor(.appText)
                                            .frame(width: 32)
                                        Text(card.hira)
                                            .font(.system(size: 16))
                                            .foregroundColor(.appText.opacity(0.5))
                                            .frame(width: 28)
                                        Text(card.roma)
                                            .font(.system(size: 13))
                                            .foregroundColor(.appGold.opacity(0.7))
                                            .frame(width: 36, alignment: .leading)

                                        GeometryReader { geo in
                                            ZStack(alignment: .leading) {
                                                RoundedRectangle(cornerRadius: 3)
                                                    .fill(Color.appRed.opacity(0.15))
                                                RoundedRectangle(cornerRadius: 3)
                                                    .fill(Color.appRed.opacity(0.7))
                                                    .frame(width: geo.size.width * CGFloat(count) / CGFloat(maxErr))
                                            }
                                        }
                                        .frame(height: 8)

                                        Text("\(count)✗")
                                            .font(.system(size: 12, weight: .medium))
                                            .foregroundColor(.appRed)
                                            .frame(width: 36, alignment: .trailing)
                                    }
                                    .padding(.horizontal, 20)
                                }
                            }
                        }
                        .padding(.vertical, 16)
                        .background(Color.appCard)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .padding(.horizontal, 20)
                    }

                    // Buttons
                    VStack(spacing: 12) {
                        Button {
                            gameModel.restart()
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "arrow.clockwise")
                                Text("再来一次")
                                    .font(.system(size: 17, weight: .semibold))
                            }
                            .foregroundColor(Color(hex: "1a1a1c"))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 17)
                            .background(Color.appGold)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }

                        Button {
                            dismiss()
                            dismiss()
                        } label: {
                            Text("返回首页")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.appText.opacity(0.5))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 17)
                                .background(Color.appCard)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 44)
                }
            }
        }
        .navigationBarHidden(true)
    }
}

struct StatBox: View {
    let label: String
    let value: String
    let color: Color

    var body: some View {
        VStack(spacing: 6) {
            Text(value)
                .font(.system(size: 36, weight: .bold))
                .foregroundColor(color)
            Text(label)
                .font(.system(size: 12))
                .foregroundColor(.appText.opacity(0.35))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color.appCard)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
