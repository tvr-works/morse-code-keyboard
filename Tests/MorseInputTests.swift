import Foundation
import Testing

@Suite struct MorseInputTests {
    @Test func alphabet() throws {
        let codes = [
            ".-", "-...", "-.-.", "-..", ".", "..-.", "--.", "....", "..", ".---",
            "-.-", ".-..", "--", "-.", "---", ".--.", "--.-", ".-.", "...", "-",
            "..-", "...-", ".--", "-..-", "-.--", "--.."
        ]
        var input = MorseInput()
        for (letter, code) in zip("abcdefghijklmnopqrstuvwxyz", codes) {
            for mark in code {
                _ = input.apply(.symbol(try #require(MorseSymbol(rawValue: mark))))
            }
            #expect(input.pendingLetter?.text.lowercased() == String(letter))
            _ = input.apply(.commit)
            #expect(input.code.isEmpty)
        }
    }

    @Test func deleteEditsPendingSymbolsBeforeDocument() {
        var input = MorseInput()
        _ = input.apply(.symbol(.dot))
        #expect(input.apply(.delete) == nil)
        #expect(input.code.isEmpty)
        guard case .deleteBackward = input.apply(.delete) else {
            Issue.record("Expected backspace to reach the document")
            return
        }
    }

    @Test func spaceCommitsShiftedLetterAndClearsShift() {
        var input = MorseInput()
        _ = input.apply(.shift)
        _ = input.apply(.symbol(.dash))
        guard case .insert(let text) = input.apply(.space) else {
            Issue.record("Expected a letter followed by a space")
            return
        }
        #expect(text == "T ")
        #expect(!input.isShifted)
        #expect(input.code.isEmpty)
    }

    @MainActor @Test func pressAndPauseBoundaries() {
        let session = KeyboardSession()
        defer { session.reset() }
        var inserted = ""
        session.onEdit = { if case .insert(let text) = $0 { inserted += text } }
        let start = ProcessInfo.processInfo.systemUptime
        session.beginPress(at: start) {}
        let release = start + 0.199
        #expect(session.endPress(at: release) == .dot)
        let second = release + 0.599
        session.beginPress(at: second) {}
        #expect(session.endPress(at: second + 0.2) == .dash)
        #expect(session.input.code == ".-")
        #expect(inserted.isEmpty)
        session.beginPress(at: second + 0.2 + 0.6) {}
        #expect(inserted == "a")
        session.cancelPress()
        #expect(session.input.code.isEmpty)
    }

    @MainActor @Test func heldDashTicksOnceAndAutoCommits() async throws {
        let session = KeyboardSession()
        defer { session.reset() }
        var ticks = 0
        var inserted = ""
        session.onEdit = { if case .insert(let text) = $0 { inserted += text } }
        session.beginPress(at: ProcessInfo.processInfo.systemUptime) { ticks += 1 }
        try await Task.sleep(for: .milliseconds(350))
        #expect(ticks == 1)
        #expect(session.endPress(at: ProcessInfo.processInfo.systemUptime) == nil)
        try await Task.sleep(for: .milliseconds(850))
        #expect(inserted == "t")
        #expect(ticks == 1)
    }
}
