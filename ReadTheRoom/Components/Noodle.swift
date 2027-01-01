import SwiftUI

// MARK: - A letter made of pasta

/// Each letter is a few strokes in a box one unit tall, so a noodle can be drawn at any size.
struct NoodleLetter: Shape {
    let letter: Swift.Character
    var thickness: CGFloat

    static func width(_ c: Swift.Character) -> CGFloat {
        switch c {
        case "I": return 0.05
        case "M", "W": return 0.95
        case "E", "F", "L", "J": return 0.62
        default: return 0.76
        }
    }

    func path(in rect: CGRect) -> Path {
        let w = Self.width(letter), box = rect.insetBy(dx: thickness / 2, dy: thickness / 2)
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: box.minX + x * box.width, y: box.minY + y * box.height)
        }
        var path = Path()
        func line(_ points: (CGFloat, CGFloat)...) { path.addLines(points.map { p($0.0, $0.1) }) }
        func bend(to e: (CGFloat, CGFloat), _ a: (CGFloat, CGFloat), _ b: (CGFloat, CGFloat)) {
            path.addCurve(to: p(e.0, e.1), control1: p(a.0, a.1), control2: p(b.0, b.1))
        }
        func round() { path.addEllipse(in: box) }
        switch letter {
        case "A": line((0, 1), (0.5, 0), (1, 1)); line((0.2, 0.64), (0.8, 0.64))
        case "B": line((0, 0), (0, 1)); line((0, 0), (0.45, 0)); bend(to: (0.45, 0.47), (1, 0), (1, 0.47)); path.addLine(to: p(0, 0.47))
            line((0.45, 0.47), (0.5, 0.47)); bend(to: (0.5, 1), (1.15, 0.47), (1.15, 1)); path.addLine(to: p(0, 1))
        case "C", "G": path.move(to: p(0.97, 0.2)); bend(to: (0, 0.5), (0.7, -0.13), (0, -0.08)); bend(to: (0.97, 0.8), (0, 1.08), (0.7, 1.13))
            if letter == "G" { path.addLine(to: p(0.97, 0.54)); path.addLine(to: p(0.6, 0.54)) }
        case "D": line((0, 0), (0.3, 0)); bend(to: (0.3, 1), (1.23, 0), (1.23, 1)); path.addLine(to: p(0, 1)); path.closeSubpath()
        case "E": line((1, 0), (0, 0), (0, 1), (1, 1)); line((0, 0.5), (0.85, 0.5))
        case "F": line((1, 0), (0, 0), (0, 1)); line((0, 0.5), (0.85, 0.5))
        case "H": line((0, 0), (0, 1)); line((1, 0), (1, 1)); line((0, 0.5), (1, 0.5))
        case "I": line((0.5, 0), (0.5, 1))
        case "J": line((1, 0), (1, 0.68)); bend(to: (0, 0.7), (1, 1.1), (0.05, 1.1))
        case "K": line((0, 0), (0, 1)); line((0.95, 0), (0, 0.58)); line((0.3, 0.4), (1, 1))
        case "L": line((0, 0), (0, 1), (1, 1))
        case "M": line((0, 1), (0.05, 0), (0.5, 0.68), (0.95, 0), (1, 1))
        case "N": line((0, 1), (0, 0), (1, 1), (1, 0))
        case "O": round()
        case "P", "R": line((0, 1), (0, 0), (0.45, 0)); bend(to: (0.45, 0.54), (1.18, 0), (1.18, 0.54)); path.addLine(to: p(0, 0.54))
            if letter == "R" { line((0.5, 0.54), (1, 1)) }
        case "Q": round(); line((0.62, 0.7), (1, 1))
        case "S": path.move(to: p(0.95, 0.17)); bend(to: (0.05, 0.27), (0.7, -0.09), (0.05, -0.06)); bend(to: (0.95, 0.73), (0.05, 0.6), (0.95, 0.4)); bend(to: (0.02, 0.83), (0.95, 1.06), (0.3, 1.09))
        case "T": line((0, 0), (1, 0)); line((0.5, 0), (0.5, 1))
        case "U": line((0, 0), (0, 0.6)); bend(to: (1, 0.6), (0, 1.13), (1, 1.13)); path.addLine(to: p(1, 0))
        case "V": line((0, 0), (0.5, 1), (1, 0))
        case "W": line((0, 0), (0.25, 1), (0.5, 0.35), (0.75, 1), (1, 0))
        case "X": line((0, 0), (1, 1)); line((1, 0), (0, 1))
        case "Y": line((0, 0), (0.5, 0.5), (1, 0)); line((0.5, 0.5), (0.5, 1))
        case "Z": line((0, 0), (1, 0), (0, 1), (1, 1))
        default: break
        }
        _ = w
        return path
    }
}

struct Noodle: View {
    let letter: Swift.Character
    let height: CGFloat

    var body: some View {
        let t = height * 0.24
        let shape = NoodleLetter(letter: letter, thickness: t)
        let round = { (w: CGFloat) in StrokeStyle(lineWidth: w, lineCap: .round, lineJoin: .round) }
        ZStack {
            shape.stroke(Color(hex: "7A1400").opacity(0.45), style: round(t)).offset(x: t * 0.14, y: t * 0.3)
            shape.stroke(Color(hex: "D9B45C"), style: round(t))
            shape.stroke(Color(hex: "FBEDB8"), style: round(t * 0.78)).offset(x: -t * 0.05, y: -t * 0.08)
            shape.stroke(.white.opacity(0.75), style: round(t * 0.2)).offset(x: -t * 0.15, y: -t * 0.2)
        }
        .frame(width: Self.width(letter, height: height), height: height)
    }

    static func width(_ c: Swift.Character, height: CGFloat) -> CGFloat {
        let t = height * 0.24
        return NoodleLetter.width(c) * (height - t) + t
    }
}
