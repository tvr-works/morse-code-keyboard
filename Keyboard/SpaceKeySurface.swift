import SwiftUI
import UIKit

struct SpaceKeySurface: UIViewRepresentable {
    let session: KeyboardSession

    func makeUIView(context: Context) -> SpaceKeyControl {
        SpaceKeyControl(session: session)
    }

    func updateUIView(_ control: SpaceKeyControl, context: Context) {
        control.showCursorMode(session.isMovingCursor)
    }
}

final class SpaceKeyControl: UIButton {
    private let session: KeyboardSession
    private var cursorAnchor: CGFloat?
    private let pointsPerCharacter: CGFloat = 9

    init(session: KeyboardSession) {
        self.session = session
        super.init(frame: .zero)

        var style = UIButton.Configuration.morseKey
        style.title = "Space"
        configuration = style

        isAccessibilityElement = true
        accessibilityTraits = .keyboardKey
        accessibilityIdentifier = "morse.space"
        accessibilityLabel = "Space"
        accessibilityHint = "Use Actions to move the cursor left or right."
        accessibilityCustomActions = [-1, 1].map { offset in
            UIAccessibilityCustomAction(name: offset < 0 ? "Move cursor left" : "Move cursor right") { [weak session] _ in
                guard let session else { return false }
                session.beginCursorMovement()
                session.moveCursor(by: offset)
                session.endCursorMovement()
                return true
            }
        }

        addTarget(self, action: #selector(insertSpace), for: .primaryActionTriggered)
        let hold = UILongPressGestureRecognizer(target: self, action: #selector(trackCursor(_:)))
        hold.minimumPressDuration = 0.4
        hold.allowableMovement = 14
        hold.cancelsTouchesInView = true
        addGestureRecognizer(hold)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("Use init(session:)") }

    func showCursorMode(_ active: Bool) {
        guard var style = configuration, (style.image != nil) != active else { return }
        style.title = active ? nil : "Space"
        style.image = active ? UIImage(systemName: "arrow.left.and.right") : nil
        configuration = style
    }

    override func accessibilityActivate() -> Bool {
        insertSpace()
        return true
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window == nil {
            finishCursorDrag()
        }
    }

    @objc private func insertSpace() {
        session.send(.space)
    }

    @objc private func trackCursor(_ gesture: UILongPressGestureRecognizer) {
        let x = gesture.location(in: nil).x
        switch gesture.state {
        case .began:
            cursorAnchor = x
            session.beginCursorMovement()
        case .changed:
            updateCursor(at: x)
        case .ended:
            updateCursor(at: x)
            finishCursorDrag()
        case .cancelled, .failed:
            finishCursorDrag()
        default:
            break
        }
    }

    private func updateCursor(at x: CGFloat) {
        guard let cursorAnchor else { return }
        let offset = Int((x - cursorAnchor) / pointsPerCharacter)
        guard offset != 0 else { return }
        self.cursorAnchor = cursorAnchor + CGFloat(offset) * pointsPerCharacter
        session.moveCursor(by: offset)
    }

    private func finishCursorDrag() {
        guard cursorAnchor != nil else { return }
        cursorAnchor = nil
        session.endCursorMovement()
    }
}
