import SwiftUI

// MARK: - Influence Techniques (peer-reviewed, from RTR)

struct Technique: Identifiable {
    let id: String              // "LABELING", "PACING", etc.
    let category: TechCategory
    let mechanism: String       // Research citation + explanation
    let evidence: EvidenceLevel
    let relatedMI: String?      // Motivational Interviewing crossref

    var color: Color { category.color }
}

enum TechCategory: String {
    case read, rapport, frame, close, anchor
    case leverage, elicit, status, disarm
    case preEmpt = "pre-empt"
    case commit, negotiate, counter

    var color: Color {
        switch self {
        case .read: return Color(hex: "5ED4C8")
        case .rapport: return Color(hex: "43e97b")
        case .frame: return Color(hex: "BF5AF2")
        case .close: return Color(hex: "FF9F0A")
        case .anchor: return Color(hex: "0A84FF")
        case .leverage: return Color(hex: "FF453A")
        case .elicit: return Color(hex: "BF5AF2")
        case .status: return Color(hex: "FFD700")
        case .disarm: return Color(hex: "43e97b")
        case .preEmpt: return Color(hex: "FF9F0A")
        case .commit: return Color(hex: "0A84FF")
        case .negotiate: return Color(hex: "5ED4C8")
        case .counter: return Color(hex: "FF6B6B")
        }
    }

    var label: String {
        switch self {
        case .read: return "Read"
        case .rapport: return "Rapport"
        case .frame: return "Frame"
        case .close: return "Close"
        case .anchor: return "Anchor"
        case .leverage: return "Leverage"
        case .elicit: return "Elicit"
        case .status: return "Status"
        case .disarm: return "Disarm"
        case .preEmpt: return "Pre-empt"
        case .commit: return "Commit"
        case .negotiate: return "Negotiate"
        case .counter: return "Counter"
        }
    }
}

enum EvidenceLevel: String {
    case S, A, B, C, D

    var color: Color {
        switch self {
        case .S: return Color(hex: "FFD700")
        case .A: return Color(hex: "43e97b")
        case .B: return Color(hex: "0A84FF")
        case .C: return Color(hex: "FF9F0A")
        case .D: return Color(hex: "FF453A")
        }
    }

    var label: String {
        switch self {
        case .S: return "Gold Standard"
        case .A: return "Strong"
        case .B: return "Moderate"
        case .C: return "Limited"
        case .D: return "Emerging"
        }
    }
}
