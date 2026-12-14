import SwiftUI
import UIKit

final class KeyboardViewController: UIInputViewController {
    private let session = KeyboardSession()
    private var keyboardHeight: NSLayoutConstraint?
    private var activeDocument: UUID?

    override func viewDidLoad() {
        super.viewDidLoad()

        session.onEdit = { [weak self] edit in
            self?.editDocument(edit)
        }
        let keyboard = MorseKeyboard(session: session) { [weak self] in
            GlobeKey(controller: self)
        }
        let host = UIHostingController(rootView: keyboard)
        host.view.backgroundColor = .clear
        host.safeAreaRegions = []
        addChild(host)
        view.addSubview(host.view)
        host.view.translatesAutoresizingMaskIntoConstraints = false

        let height = view.heightAnchor.constraint(equalToConstant: 392)
        height.priority = .defaultHigh
        keyboardHeight = height
        NSLayoutConstraint.activate([
            host.view.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            host.view.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            host.view.topAnchor.constraint(equalTo: view.topAnchor),
            host.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            height
        ])
        host.didMove(toParent: self)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        activeDocument = textDocumentProxy.documentIdentifier
        session.hapticsEnabled = hasFullAccess && KeyboardPreferences.hapticsEnabled
        session.reset()
        updateKeyboardSize()
    }

    override func viewWillDisappear(_ animated: Bool) {
        session.reset()
        activeDocument = nil
        super.viewWillDisappear(animated)
    }

    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        updateKeyboardSize()
    }

    override func textDidChange(_ textInput: (any UITextInput)?) {
        super.textDidChange(textInput)
        let document = textDocumentProxy.documentIdentifier
        if activeDocument != document {
            activeDocument = document
            session.reset()
        }
    }

    private func updateKeyboardSize() {
        let width = view.safeAreaLayoutGuide.layoutFrame.width
        let preferredHeight: CGFloat = width >= 578 ? 280 : 392
        if keyboardHeight?.constant != preferredHeight {
            keyboardHeight?.constant = preferredHeight
        }
        if session.showsGlobe != needsInputModeSwitchKey {
            session.showsGlobe = needsInputModeSwitchKey
        }
    }

    private func editDocument(_ edit: MorseInput.Edit) {
        let document = textDocumentProxy
        guard viewIfLoaded?.window != nil, activeDocument == document.documentIdentifier else { return }

        switch edit {
        case .insert(let text):
            document.insertText(text)
        case .deleteBackward:
            document.deleteBackward()
        case .moveCursor(let offset):
            document.adjustTextPosition(byCharacterOffset: offset)
        }
    }
}

private struct GlobeKey: UIViewRepresentable {
    weak var controller: KeyboardViewController?

    func makeUIView(context: Context) -> UIButton {
        var configuration = UIButton.Configuration.morseKey
        configuration.image = UIImage(systemName: "globe")
        let button = UIButton(configuration: configuration)
        button.accessibilityLabel = "Next Keyboard"
        if let controller {
            button.addTarget(controller, action: #selector(UIInputViewController.handleInputModeList(from:with:)),
                             for: .allTouchEvents)
        }
        return button
    }

    func updateUIView(_ button: UIButton, context: Context) {}
}
