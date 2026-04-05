import Foundation
import SwiftUI
import AVFoundation

// MARK: - Color Helpers

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: Double(a) / 255)
    }

    static let appBg      = Color(hex: "1a1a1c")
    static let appCard    = Color(hex: "252528")
    static let appText    = Color(hex: "f0ede8")
    static let appGold    = Color(hex: "c9a84c")
    static let appGreen   = Color(hex: "3aaa7a")
    static let appRed     = Color(hex: "e8543a")
}

// MARK: - Data Model

struct KanaCard: Identifiable, Equatable {
    let id: UUID
    let kata: String
    let hira: String
    let roma: String
    var errorCount: Int = 0

    init(kata: String, hira: String, roma: String) {
        self.id = UUID()
        self.kata = kata
        self.hira = hira
        self.roma = roma
    }
}

enum StudyMode: String, CaseIterable, Identifiable {
    case kataToHira = "片假名 → 平假名"
    case hiraToKata = "平假名 → 片假名"
    case kanaToRoma = "假名 → 罗马音"

    var id: String { rawValue }

    var description: String {
        switch self {
        case .kataToHira: return "看片假名，写出平假名"
        case .hiraToKata: return "看平假名，写出片假名"
        case .kanaToRoma: return "看假名，写出罗马音"
        }
    }

    var isRecommended: Bool { self == .kataToHira }
}

let gojuuonData: [KanaCard] = [
    KanaCard(kata: "ア", hira: "あ", roma: "a"),
    KanaCard(kata: "イ", hira: "い", roma: "i"),
    KanaCard(kata: "ウ", hira: "う", roma: "u"),
    KanaCard(kata: "エ", hira: "え", roma: "e"),
    KanaCard(kata: "オ", hira: "お", roma: "o"),
    KanaCard(kata: "カ", hira: "か", roma: "ka"),
    KanaCard(kata: "キ", hira: "き", roma: "ki"),
    KanaCard(kata: "ク", hira: "く", roma: "ku"),
    KanaCard(kata: "ケ", hira: "け", roma: "ke"),
    KanaCard(kata: "コ", hira: "こ", roma: "ko"),
    KanaCard(kata: "サ", hira: "さ", roma: "sa"),
    KanaCard(kata: "シ", hira: "し", roma: "shi"),
    KanaCard(kata: "ス", hira: "す", roma: "su"),
    KanaCard(kata: "セ", hira: "せ", roma: "se"),
    KanaCard(kata: "ソ", hira: "そ", roma: "so"),
    KanaCard(kata: "タ", hira: "た", roma: "ta"),
    KanaCard(kata: "チ", hira: "ち", roma: "chi"),
    KanaCard(kata: "ツ", hira: "つ", roma: "tsu"),
    KanaCard(kata: "テ", hira: "て", roma: "te"),
    KanaCard(kata: "ト", hira: "と", roma: "to"),
    KanaCard(kata: "ナ", hira: "な", roma: "na"),
    KanaCard(kata: "ニ", hira: "に", roma: "ni"),
    KanaCard(kata: "ヌ", hira: "ぬ", roma: "nu"),
    KanaCard(kata: "ネ", hira: "ね", roma: "ne"),
    KanaCard(kata: "ノ", hira: "の", roma: "no"),
    KanaCard(kata: "ハ", hira: "は", roma: "ha"),
    KanaCard(kata: "ヒ", hira: "ひ", roma: "hi"),
    KanaCard(kata: "フ", hira: "ふ", roma: "fu"),
    KanaCard(kata: "ヘ", hira: "へ", roma: "he"),
    KanaCard(kata: "ホ", hira: "ほ", roma: "ho"),
    KanaCard(kata: "マ", hira: "ま", roma: "ma"),
    KanaCard(kata: "ミ", hira: "み", roma: "mi"),
    KanaCard(kata: "ム", hira: "む", roma: "mu"),
    KanaCard(kata: "メ", hira: "め", roma: "me"),
    KanaCard(kata: "モ", hira: "も", roma: "mo"),
    KanaCard(kata: "ヤ", hira: "や", roma: "ya"),
    KanaCard(kata: "ユ", hira: "ゆ", roma: "yu"),
    KanaCard(kata: "ヨ", hira: "よ", roma: "yo"),
    KanaCard(kata: "ラ", hira: "ら", roma: "ra"),
    KanaCard(kata: "リ", hira: "り", roma: "ri"),
    KanaCard(kata: "ル", hira: "る", roma: "ru"),
    KanaCard(kata: "レ", hira: "れ", roma: "re"),
    KanaCard(kata: "ロ", hira: "ろ", roma: "ro"),
    KanaCard(kata: "ワ", hira: "わ", roma: "wa"),
    KanaCard(kata: "ヲ", hira: "を", roma: "wo"),
    KanaCard(kata: "ン", hira: "ん", roma: "n"),
]

// MARK: - Game Model

class GameModel: ObservableObject {
    @Published var deck: [KanaCard] = []
    @Published var knownCount: Int = 0
    @Published var isComplete: Bool = false
    @Published var selectedMode: StudyMode = .kataToHira

    private(set) var originalCards: [KanaCard] = []
    private var firstTryKnownCount: Int = 0
    private var firstAttemptIDs: Set<UUID> = []

    var totalCards: Int { originalCards.count }

    var firstTryRate: Double {
        guard totalCards > 0 else { return 0 }
        return Double(firstTryKnownCount) / Double(totalCards)
    }

    var progressFraction: Double {
        guard totalCards > 0 else { return 0 }
        return Double(knownCount) / Double(totalCards)
    }

    var topErrors: [(KanaCard, Int)] {
        originalCards
            .filter { $0.errorCount > 0 }
            .sorted { $0.errorCount > $1.errorCount }
            .prefix(8)
            .map { ($0, $0.errorCount) }
    }

    func startGame(mode: StudyMode) {
        selectedMode = mode
        let shuffled = gojuuonData.shuffled()
        originalCards = shuffled
        deck = shuffled
        knownCount = 0
        firstTryKnownCount = 0
        firstAttemptIDs = Set(shuffled.map { $0.id })
        isComplete = false
    }

    func markKnown(_ card: KanaCard) {
        guard let idx = deck.firstIndex(where: { $0.id == card.id }) else { return }
        if firstAttemptIDs.contains(card.id) {
            firstTryKnownCount += 1
        }
        deck.remove(at: idx)
        syncOriginal(card)
        knownCount += 1
        if deck.isEmpty { isComplete = true }
    }

    func markForgot(_ card: KanaCard) {
        guard let idx = deck.firstIndex(where: { $0.id == card.id }) else { return }
        firstAttemptIDs.remove(card.id)
        deck[idx].errorCount += 1
        let updated = deck[idx]
        deck.remove(at: idx)
        deck.append(updated)
        syncOriginal(updated)
    }

    private func syncOriginal(_ card: KanaCard) {
        if let idx = originalCards.firstIndex(where: { $0.id == card.id }) {
            originalCards[idx].errorCount = card.errorCount
        }
    }

    func frontChar(for card: KanaCard) -> String {
        switch selectedMode {
        case .kataToHira: return card.kata
        case .hiraToKata: return card.hira
        case .kanaToRoma: return card.kata
        }
    }

    func backChar(for card: KanaCard) -> String {
        switch selectedMode {
        case .kataToHira: return card.hira
        case .hiraToKata: return card.kata
        case .kanaToRoma: return card.roma
        }
    }

    func restart() {
        startGame(mode: selectedMode)
    }
}

// MARK: - Pronunciation

class PronunciationManager: ObservableObject {
    private let synthesizer = AVSpeechSynthesizer()

    func speak(_ text: String) {
        synthesizer.stopSpeaking(at: .immediate)
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "ja-JP")
        utterance.rate = 0.38
        utterance.pitchMultiplier = 1.0
        synthesizer.speak(utterance)
    }
}
