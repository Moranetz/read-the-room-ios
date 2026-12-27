import SwiftUI

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255.0
        let g = Double((int >> 8) & 0xFF) / 255.0
        let b = Double(int & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}

// MARK: - Design System Colors

enum RTRColors {
    static let blue = Color(hex: "0A84FF")
    static let green = Color(hex: "43e97b")
    static let orange = Color(hex: "FF9F0A")
    static let red = Color(hex: "FF453A")
    static let purple = Color(hex: "BF5AF2")
    /// Purple for words on the blue-green background; the darker one is too faint to read there.
    static let goal = Color(hex: "DDB3FA")
    static let teal = Color(hex: "5ED4C8")
    static let gold = Color(hex: "FFD700")

    static let bgDark = Color(hex: "0d1b2a")
    static let bgMid = Color(hex: "1b2838")
}

// MARK: - Vibe Colors

enum VibeColor {
    static func color(for vibe: String) -> Color {
        switch vibe {
        case "warm": return Color(hex: "FF9F0A")
        case "sharp": return Color(hex: "BF5AF2")
        case "vulnerable": return Color(hex: "43e97b")
        case "bold": return Color(hex: "00b4d8")
        case "calculated": return Color(hex: "FF9F0A")
        case "weak": return Color(hex: "FF453A")
        case "trap": return Color(hex: "FF6B6B")
        case "rapport": return Color(hex: "5ED4C8")
        default: return .white.opacity(0.5)
        }
    }
}
