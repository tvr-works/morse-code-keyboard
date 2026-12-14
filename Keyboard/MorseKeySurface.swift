import SwiftUI
import UIKit

struct MorseKeySurface: UIViewRepresentable {
    let session: KeyboardSession

    func makeUIView(context: Context) -> MorseKeyControl {
        MorseKeyControl(session: session)
    }

    func updateUIView(_ control: MorseKeyControl, context: Context) {
        let input = session.input
        control.accessibilityValue = input.pendingLetter.map { "\(input.text(for: $0)), \($0.spokenCode)" }
    }
}

final class MorseKeyControl: UIButton {
    private let session: KeyboardSession
    private let dotFeedback = UIImpactFeedbackGenerator(style: .light)
    private let dashFeedback = UIImpactFeedbackGenerator(style: .medium)

    init(session: KeyboardSession) {
        self.session = session
        super.init(frame: .zero)

        var style = UIButton.Configuration.morseKey
        style.title = "• Tap     — Hold"
        configuration = style

        isAccessibilityElement = true
        accessibilityTraits = .keyboardKey
        accessibilityIdentifier = "morse.key"
        accessibilityLabel = "Morse key"
        accessibilityHint = "Tap for dot. Use Actions to enter a dash or type the current letter."
        accessibilityCustomActions = [
            UIAccessibilityCustomAction(name: "Enter dash") { [weak session] _ in
                guard let session else { return false }
                session.enterAccessibleSymbol(.dash)
                return true
            },
            UIAccessibilityCustomAction(name: "Type current letter") { [weak session] _ in
                guard let session, session.input.pendingLetter != nil else { return false }
                session.send(.commit)
                return true
            }
        ]
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("Use init(session:)") }

    override func beginTracking(_ touch: UITouch, with event: UIEvent?) -> Bool {
        guard super.beginTracking(touch, with: event) else { return false }
        if session.hapticsEnabled {
            dotFeedback.prepare()
            dashFeedback.prepare()
        }
        session.beginPress(at: touch.timestamp) { [weak self] in
            guard let self, self.session.hapticsEnabled, self.isTouchInside else { return }
            self.dashFeedback.impactOccurred()
        }
        return true
    }

    override func endTracking(_ touch: UITouch?, with event: UIEvent?) {
        if let touch, bounds.contains(touch.location(in: self)) {
            let feedback = session.endPress(at: touch.timestamp)
            switch session.hapticsEnabled ? feedback : nil {
            case .dot: dotFeedback.impactOccurred()
            case .dash: dashFeedback.impactOccurred()
            case nil: break
            }
        } else {
            session.cancelPress()
        }
        super.endTracking(touch, with: event)
    }

    override func cancelTracking(with event: UIEvent?) {
        session.cancelPress()
        super.cancelTracking(with: event)
    }

    override func accessibilityActivate() -> Bool {
        session.enterAccessibleSymbol(.dot)
        return true
    }
}
