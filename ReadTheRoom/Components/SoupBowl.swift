import SwiftUI

// MARK: - A bowl of alphabet soup

/// The letters of `words` start scattered round the bowl. `settled` of them have drifted into place.
struct SoupBowl: View {
    let words: String
    var settled: Int
    var soup: Color = Kitchen.tomato
    var plate = false

    private struct Slot { let letter: Swift.Character; let index: Int; let x: CGFloat; let y: CGFloat }

    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            ZStack {
                crockery(size)
                letters(size)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Self.spoken(words, settled: settled))
    }

    // MARK: Words

    static func letterCount(_ words: String) -> Int { words.filter { $0 != " " }.count }

    /// Which letters land first: the same shuffled order every time for the same words.
    static func landingOrder(_ words: String) -> [Int] {
        let n = letterCount(words)
        var seed = UInt64(words.unicodeScalars.reduce(7) { ($0 &* 31 &+ Int($1.value)) & 0xFFFFFF })
        var order = Array(0..<n)
        for i in stride(from: n - 1, to: 0, by: -1) {
            seed = seed &* 6364136223846793005 &+ 1442695040888963407
            order.swapAt(i, Int((seed >> 33) % UInt64(i + 1)))
        }
        return order
    }

    /// The words with a gap for each letter that hasn't landed, like "ST_Y".
    static func spelled(_ words: String, settled: Int) -> String {
        let landed = Set(landingOrder(words).prefix(settled))
        var i = -1
        return String(words.map { c in
            if c == " " { return " " }
            i += 1
            return landed.contains(i) ? c : "_"
        })
    }

    static func spoken(_ words: String, settled: Int) -> String {
        let n = letterCount(words)
        if settled >= n { return "The noodles spell: \(words.lowercased())" }
        return "Alphabet soup. \(settled) of \(n) letters in place"
    }

    private func lines(_ size: CGSize) -> [String] {
        let most = size.width > size.height * 1.9 ? 13 : 8
        var out: [String] = []
        for word in words.split(separator: " ").map(String.init) {
            if let last = out.last, (last + " " + word).count <= most { out[out.count - 1] = last + " " + word } else { out.append(word) }
        }
        return out
    }

    private func slots(_ size: CGSize) -> (CGFloat, [Slot]) {
        let lines = lines(size)
        func length(_ s: String, _ h: CGFloat) -> CGFloat {
            s.reduce(0) { $0 + ($1 == " " ? h * 0.5 : Noodle.width($1, height: h)) } + h * 0.14 * CGFloat(s.count - 1)
        }
        // As tall as the surface allows, then narrower if a line is too long for it.
        var h = min(size.height * 0.62 / (CGFloat(lines.count) * 1.16), size.height * 0.36)
        let room = size.width * (lines.count > 1 ? 0.58 : 0.62)
        let longest = lines.map { length($0, h) }.max() ?? 0
        if longest > room { h *= room / longest }
        var out: [Slot] = [], i = 0
        let top = size.height * 0.5 - h * 1.16 * CGFloat(lines.count - 1) / 2
        for (row, line) in lines.enumerated() {
            var x = (size.width - length(line, h)) / 2
            for c in line {
                if c == " " { x += h * 0.64; continue }
                let w = Noodle.width(c, height: h)
                out.append(Slot(letter: c, index: i, x: x + w / 2, y: top + CGFloat(row) * h * 1.16))
                x += w + h * 0.14; i += 1
            }
        }
        return (h, out)
    }

    // MARK: Drawing

    private func letters(_ size: CGSize) -> some View {
        let (h, slots) = slots(size)
        let landed = Set(Self.landingOrder(words).prefix(settled))
        let n = CGFloat(max(slots.count, 1))
        return ForEach(slots, id: \.index) { s in
            let home = landed.contains(s.index)
            // Loose letters float in a ring near the edge, each turned its own way.
            let turn = CGFloat(Self.landingOrder(words)[s.index])
            let a = (turn / n) * 2 * .pi + 0.5, wide = size.width > size.height * 1.9
            ZStack {
                if !home {
                    Capsule().fill(.black.opacity(0.16))
                        .frame(width: Noodle.width(s.letter, height: h) * 0.9, height: max(3, h * 0.1))
                        .position(x: s.x, y: s.y + h * 0.42)
                }
                Noodle(letter: s.letter, height: h)
                    .scaleEffect(home ? 1 : min(0.62, size.height * 0.15 / h))
                    .rotationEffect(.degrees(home ? Double(s.index % 3 - 1) * 4 : Double(turn) * 67 + 25))
                    .position(x: home ? s.x : size.width / 2 + cos(a) * size.width * (wide ? 0.375 : 0.31),
                              y: home ? s.y : size.height / 2 + sin(a) * size.height * (wide ? 0.25 : 0.27))
            }
        }
    }

    private func crockery(_ size: CGSize) -> some View {
        Canvas { c, _ in
            let w = size.width, h = size.height
            func oval(_ k: CGFloat, dy: CGFloat = 0) -> Path {
                let d = (1 - k) * min(w, h * 1.5) / 2
                return Path(ellipseIn: CGRect(x: d, y: d + dy, width: w - 2 * d, height: h - 2 * d))
            }
            if plate {
                c.fill(oval(1, dy: h * 0.02), with: .color(.black.opacity(0.18)))
                c.fill(oval(1), with: .color(Color(hex: "F4EBD6")))
                c.stroke(oval(0.965), with: .color(Kitchen.rim), lineWidth: max(1, h * 0.008))
            }
            let o: CGFloat = plate ? 0.9 : 0.97
            c.fill(oval(o, dy: h * 0.03), with: .color(.black.opacity(0.22)))
            c.fill(oval(o), with: .color(Kitchen.rim))
            c.fill(oval(o - 0.03), with: .linearGradient(Gradient(colors: [Color(hex: "CDBB95"), Color(hex: "FFF9EA")]),
                                                           startPoint: .zero, endPoint: CGPoint(x: w * 0.6, y: h)))
            let top = oval(o - 0.15, dy: h * 0.012)
            c.fill(top, with: .color(soup))
            c.fill(top, with: .radialGradient(Gradient(colors: [.white.opacity(0.22), .clear, .black.opacity(0.12)]),
                                              center: CGPoint(x: w * 0.42, y: h * 0.4), startRadius: 0, endRadius: w * 0.45))
            c.clip(to: top)
            // Carrot, parsley and a little oil, in the same places every time.
            var seed: UInt64 = 11
            func next() -> CGFloat { seed = seed &* 6364136223846793005 &+ 1442695040888963407; return CGFloat(seed >> 40) / CGFloat(1 << 24) }
            for i in 0..<34 {
                let a = next() * 2 * .pi, r = 0.16 + 0.2 * sqrt(next()), s = h * (0.012 + 0.02 * next())
                let at = CGPoint(x: w / 2 + cos(a) * w * r, y: h / 2 + sin(a) * h * r)
                if i % 3 == 0 {
                    var leaf = Path(); leaf.addLines([CGPoint(x: -s * 1.3, y: 0), CGPoint(x: 0, y: -s * 0.8), CGPoint(x: s * 1.3, y: -s * 0.1), CGPoint(x: s * 0.2, y: s * 0.9)]); leaf.closeSubpath()
                    c.fill(leaf.applying(CGAffineTransform(rotationAngle: a)).offsetBy(dx: at.x, dy: at.y), with: .color(Color(hex: "3FA52E")))
                } else {
                    c.fill(Path(ellipseIn: CGRect(x: at.x - s, y: at.y - s * 0.75, width: 2 * s, height: 1.5 * s)), with: .color(Color(hex: "FFB13C").opacity(0.9)))
                }
            }
        }
    }
}
