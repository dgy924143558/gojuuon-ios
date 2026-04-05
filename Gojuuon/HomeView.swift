import SwiftUI

struct HomeView: View {
    @EnvironmentObject var gameModel: GameModel
    @State private var selectedMode: StudyMode = .kataToHira
    @State private var isStudying = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBg.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Hero header
                    VStack(spacing: 10) {
                        Text("五十音図")
                            .font(.system(size: 44, weight: .bold))
                            .foregroundColor(.appText)
                        Text("2小时记住全部假名")
                            .font(.system(size: 15, weight: .light))
                            .foregroundColor(.appText.opacity(0.45))
                            .tracking(1)

                        HStack(spacing: 8) {
                            Image(systemName: "rectangle.stack.fill")
                                .font(.system(size: 12))
                            Text("46张卡片  ·  间隔重复")
                                .font(.system(size: 13, weight: .medium))
                        }
                        .foregroundColor(.appGold)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.appGold.opacity(0.1))
                        .clipShape(Capsule())
                    }
                    .padding(.top, 52)
                    .padding(.bottom, 36)

                    // Mode selection
                    VStack(alignment: .leading, spacing: 10) {
                        Text("选择学习模式")
                            .font(.system(size: 13))
                            .foregroundColor(.appText.opacity(0.35))
                            .padding(.horizontal, 20)

                        ForEach(StudyMode.allCases) { mode in
                            ModeCardView(mode: mode, isSelected: selectedMode == mode) {
                                withAnimation(.easeInOut(duration: 0.15)) {
                                    selectedMode = mode
                                }
                            }
                        }
                    }

                    Spacer()

                    // Instructions
                    VStack(spacing: 6) {
                        HStack(spacing: 6) {
                            Image(systemName: "info.circle")
                                .font(.system(size: 12))
                            Text("认识 → 移除卡片  ·  忘了 → 放到底部重复")
                                .font(.system(size: 12))
                        }
                        .foregroundColor(.appText.opacity(0.25))
                    }
                    .padding(.bottom, 16)

                    // Start button
                    Button {
                        gameModel.startGame(mode: selectedMode)
                        isStudying = true
                    } label: {
                        Text("开始学习")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(Color(hex: "1a1a1c"))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .background(Color.appGold)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 44)
                }
            }
            .navigationBarHidden(true)
            .navigationDestination(isPresented: $isStudying) {
                StudyView()
                    .environmentObject(gameModel)
            }
        }
    }
}

struct ModeCardView: View {
    let mode: StudyMode
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                // Radio button
                ZStack {
                    Circle()
                        .strokeBorder(
                            isSelected ? Color.appGold : Color.appText.opacity(0.2),
                            lineWidth: 2
                        )
                        .frame(width: 22, height: 22)
                    if isSelected {
                        Circle()
                            .fill(Color.appGold)
                            .frame(width: 11, height: 11)
                    }
                }

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 8) {
                        Text(mode.rawValue)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(isSelected ? .appGold : .appText)
                        if mode.isRecommended {
                            Text("推荐")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(Color(hex: "1a1a1c"))
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.appGold)
                                .clipShape(RoundedRectangle(cornerRadius: 4))
                        }
                    }
                    Text(mode.description)
                        .font(.system(size: 12))
                        .foregroundColor(.appText.opacity(0.35))
                }

                Spacer()
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color.appGold.opacity(0.06) : Color.appCard)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .strokeBorder(
                                isSelected ? Color.appGold : Color.appText.opacity(0.08),
                                lineWidth: isSelected ? 1.5 : 1
                            )
                    )
            )
            .padding(.horizontal, 20)
        }
        .buttonStyle(.plain)
    }
}
