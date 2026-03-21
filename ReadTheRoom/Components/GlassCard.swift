import SwiftUI

// MARK: - Glassmorphism (from RTR's glass() utility)

struct GlassCard: ViewModifier {
    var strength: Double = 0.15

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(.black.opacity(0.25))
                    .background(
                        RoundedRectangle(cornerRadius: 20).fill(.ultraThinMaterial)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(.white.opacity(strength + 0.05), lineWidth: 0.5)
                    )
                    .shadow(color: .black.opacity(0.15), radius: 16, y: 8)
            )
    }
}

extension View {
    func glassCard(strength: Double = 0.15) -> some View {
        modifier(GlassCard(strength: strength))
    }
}
