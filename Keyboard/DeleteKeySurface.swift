import SwiftUI
import UIKit

struct DeleteKeySurface: UIViewRepresentable {
    let session: KeyboardSession

    func makeUIView(context: Context) -> DeleteKeyControl {
        DeleteKeyControl(session: session)
    }

    func updateUIView(_ control: DeleteKeyControl, context: Context) {
        control.accessibilityLabel = session.input.code.isEmpty ? "Delete" : "Delete Morse symbol"
    }
}

final class DeleteKeyControl: UIButton {
    private let session: KeyboardSession
    private var repeatTask: Task<Void, Never>?

    init(session: KeyboardSession) {
        self.session = session
        super.init(frame: .zero)

        var style = UIButton.Configuration.morseKey
        style.image = UIImage(systemName: "delete.left")
        configuration = style

        isAccessibilityElement = true
        accessibilityTraits = .keyboardKey
        accessibilityIdentifier = "morse.delete"
        addTarget(self, action: #selector(startDeleting), for: .touchDown)
        addTarget(self, action: #selector(stopDeleting),
                  for: [.touchDragExit, .touchUpInside, .touchUpOutside, .touchCancel])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("Use init(session:)") }

    override func accessibilityActivate() -> Bool {
        session.send(.delete)
        return true
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window == nil {
            stopDeleting()
        }
    }

    @objc private func startDeleting() {
        guard session.beginDeletePress() else { return }
        let clock = ContinuousClock()
        let start = clock.now
        repeatTask = Task { [weak session] in
            try? await clock.sleep(until: start + .milliseconds(420))
            while !Task.isCancelled, session?.repeatDeletePress() == true {
                let interval = Self.repeatInterval(after: clock.now - start)
                try? await Task.sleep(for: interval)
            }
        }
    }

    @objc private func stopDeleting() {
        guard let repeatTask else { return }
        repeatTask.cancel()
        self.repeatTask = nil
        session.endDeletePress()
    }

    private static func repeatInterval(after elapsed: Duration) -> Duration {
        switch elapsed {
        case ..<Duration.milliseconds(900): .milliseconds(95)
        case ..<Duration.milliseconds(1600): .milliseconds(65)
        default: .milliseconds(45)
        }
    }
}
