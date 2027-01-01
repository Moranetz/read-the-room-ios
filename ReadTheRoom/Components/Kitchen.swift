import SwiftUI

// MARK: - Colours and small pieces

enum Kitchen {
    static let table = Color(hex: "00A845")
    static let tableDeep = Color(hex: "008A3A")
    static let rim = Color(hex: "E4161B")
    static let tomato = Color(hex: "EC3A14")
    static let paper = Color(hex: "FFF8E7")
    static let ink = Color(hex: "2B1208")
    static let soft = Color(hex: "62463A")
    static let red = Color(hex: "B82408")
    static let soups = [tomato, Color(hex: "E8890C"), Color(hex: "6E9F1E"), Color(hex: "B3184E")]

    /// Everyone keeps the same soup. Mom's is always tomato.
    static func soup(for id: String) -> Color {
        id == "memory_mom" ? tomato : soups[(CharacterData.all.firstIndex { $0.id == id } ?? 0) % soups.count]
    }
}

struct TableTop: View {
    var body: some View {
        RadialGradient(colors: [Color(hex: "14C25A"), Kitchen.table, Kitchen.tableDeep], center: .top, startRadius: 20, endRadius: 760)
            .ignoresSafeArea()
            .accessibilityHidden(true)
    }
}

/// The big buttons at the end of a conversation.
struct KitchenButton: ButtonStyle {
    var filled = true
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.body, design: .rounded, weight: .bold))
            .foregroundStyle(filled ? .white : Kitchen.red)
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(Capsule().fill(filled ? Kitchen.red : .white))
            .overlay(Capsule().strokeBorder(Kitchen.red, lineWidth: 2))
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(duration: 0.25, bounce: 0.5), value: configuration.isPressed)
    }
}
