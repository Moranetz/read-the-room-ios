// Plays every conversation and checks the soup. Run with scripts/test.sh.
import Foundation

var checks = 0, failed = 0
func check(_ ok: Bool, _ what: String) { checks += 1; if !ok { failed += 1; print("FAIL \(what)") } }

/// Plays a conversation to the end, choosing each piece with `choose`.
func play(_ s: Scenario, _ choose: ([ResponseOption]) -> ResponseOption) -> GameEngine {
    let g = GameEngine(character: CharacterData.character(for: s.characterId)!, scenario: s)
    while !g.state.isComplete { g.pick(choose(g.currentOptions)) }
    return g
}

for s in ScenarioData.all {
    let letters = SoupBowl.letterCount(s.unsaid)
    check(Scenario.unsaidWords[s.id] != nil, "\(s.id) has words")
    check(s.unsaid.allSatisfy { $0 == " " || ("A"..."Z").contains($0) }, "\(s.id) uses letters a noodle can make")
    check(Set(SoupBowl.landingOrder(s.unsaid)) == Set(0..<letters), "\(s.id) lands every letter once")
    check(s.lettersLanded(for: 0) == 0 && s.lettersLanded(for: -5) == 0, "\(s.id) starts scattered")

    let best = play(s) { $0.max { $0.scores.total < $1.scores.total }! }
    check(best.pointsSent == s.bestTotal, "\(s.id) best play earns \(s.bestTotal), got \(best.pointsSent)")
    check(best.lettersLanded == letters, "\(s.id) best play spells it all")
    check(SoupBowl.spelled(s.unsaid, settled: best.lettersLanded) == s.unsaid, "\(s.id) spells \(s.unsaid)")

    let worst = play(s) { $0.min { $0.scores.total < $1.scores.total }! }
    if s.hasBestScore { check(worst.lettersLanded < letters, "\(s.id) worst play leaves letters loose") }
    else { check(worst.lettersLanded == letters, "every reply to Mom spells it all") }

    // Picking and undoing a piece must not move the soup, or it would give the best line away.
    let g = GameEngine(character: CharacterData.character(for: s.characterId)!, scenario: s)
    for option in g.currentOptions { g.pick(option); check(g.lettersLanded == 0, "\(s.id) no peeking"); g.takeBack() }
    check(g.state.totalScores.total == 0, "\(s.id) undo gives the points back")
}
check(SoupBowl.spelled("SEE ME", settled: 0) == "___ __", "gaps keep the space between words")
print("\(checks - failed) of \(checks) checks passed")
exit(failed == 0 ? 0 : 1)
