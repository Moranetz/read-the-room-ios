import SwiftUI

// MARK: - Aurora + Bokeh Background (from RTR)

struct AuroraBackground: View {
    @State private var animate = false

    var body: some View {
        // The blobs are wider than a phone. In an overlay they can't stretch the screens in front of them.
        Color.clear
            .overlay {
            ZStack {
                // Base gradient
                LinearGradient(
                    colors: [
                        Color(hex: "0d1b2a"),
                        Color(hex: "1b2838"),
                        Color(hex: "1a3a5c"),
                        Color(hex: "1a4a5e"),
                        Color(hex: "1e5a4a"),
                        Color(hex: "1a3a2e"),
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                // Aurora blobs
                ForEach(0..<4, id: \.self) { i in
                    Circle()
                        .fill(auroraColor(i).opacity(0.3))
                        .blur(radius: 80)
                        .frame(width: auroraSize(i), height: auroraSize(i))
                        .offset(auroraOffset(i))
                        .animation(
                            .easeInOut(duration: Double(12 + i * 3))
                            .repeatForever(autoreverses: true),
                            value: animate
                        )
                }

                // Bokeh particles
                BokehField()
            }
            }
            .clipped()
            .ignoresSafeArea()
            .accessibilityHidden(true)
            .onAppear { animate = true }
    }

    private func auroraColor(_ i: Int) -> Color {
        [Color(hex: "667eea"), Color(hex: "764ba2"), Color(hex: "0a2e4d"), Color(hex: "43e97b")][i]
    }

    private func auroraSize(_ i: Int) -> CGFloat {
        [500, 600, 450, 300][i]
    }

    private func auroraOffset(_ i: Int) -> CGSize {
        let offsets: [CGSize] = [
            CGSize(width: -50, height: -200),
            CGSize(width: 100, height: 50),
            CGSize(width: -30, height: 200),
            CGSize(width: 60, height: 0),
        ]
        return animate
            ? CGSize(width: offsets[i].width + 30, height: offsets[i].height - 20)
            : offsets[i]
    }
}

struct BokehField: View {
    let particles: [(size: CGFloat, x: CGFloat, duration: Double)] = (0..<12).map { _ in
        (
            size: CGFloat.random(in: 6...28),
            x: CGFloat.random(in: 0...1),
            duration: Double.random(in: 10...24)
        )
    }

    var body: some View {
        GeometryReader { geo in
            ForEach(0..<particles.count, id: \.self) { i in
                let p = particles[i]
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [.white.opacity(0.2), .white.opacity(0.02)],
                            center: UnitPoint(x: 0.3, y: 0.3),
                            startRadius: 0,
                            endRadius: p.size / 2
                        )
                    )
                    .overlay(Circle().stroke(.white.opacity(0.08), lineWidth: 0.5))
                    .frame(width: p.size, height: p.size)
                    .offset(x: p.x * geo.size.width)
                    .modifier(BokehDrift(duration: p.duration, height: geo.size.height))
            }
        }
        .allowsHitTesting(false)
    }
}

struct BokehDrift: ViewModifier {
    let duration: Double
    let height: CGFloat
    @State private var offset: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .offset(y: offset)
            .opacity(offset < 0 ? 1 : 0)
            .onAppear {
                offset = height + 20
                withAnimation(.linear(duration: duration).repeatForever(autoreverses: false)) {
                    offset = -40
                }
            }
    }
}
