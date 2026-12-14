import SwiftUI

enum KeyboardPalette {
    static let key = Color(uiColor: .secondarySystemGroupedBackground)
    static let line = Color(uiColor: .secondaryLabel).opacity(0.55)
    static let text = Color(uiColor: .label)
    static let muted = Color(uiColor: .secondaryLabel)
    static let accent = Color(uiColor: UIColor { traits in
        if traits.userInterfaceStyle == .dark {
            UIColor(red: 1, green: 0.73, blue: 0.43, alpha: 1)
        } else {
            UIColor(red: 0.54, green: 0.32, blue: 0.10, alpha: 1)
        }
    })
    static let selection = Color(red: 1, green: 0.73, blue: 0.43)
    static let selectionText = Color(red: 0.10, green: 0.12, blue: 0.12)
}

struct MorseKeyboard<Globe: View>: View {
    let session: KeyboardSession
    @ViewBuilder let globe: () -> Globe
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var input: MorseInput { session.input }

    var body: some View {
        if #available(iOS 26, *) {
            GlassEffectContainer(spacing: 4) {
                layout
            }
        } else {
            layout
        }
    }

    private var layout: some View {
        GeometryReader { proxy in
            if proxy.size.width >= 560 {
                HStack(spacing: 18) {
                    tree
                    VStack(spacing: 8) {
                        signalKey
                        editingKeys
                    }
                    .frame(width: 254)
                }
            } else {
                VStack(spacing: 7) {
                    tree
                    signalKey
                    editingKeys
                }
            }
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 9)
        .foregroundStyle(KeyboardPalette.text)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.16), value: session.isMovingCursor)
    }

    private var tree: some View {
        MorseTreeBoard(input: input) { letter in
            session.send(.letter(letter))
        }
        .hiddenDuringCursorMovement(session.isMovingCursor)
    }

    private var signalKey: some View {
        MorseKeySurface(session: session)
            .frame(maxWidth: .infinity)
            .frame(height: 72)
            .hiddenDuringCursorMovement(session.isMovingCursor)
    }

    private var editingKeys: some View {
        HStack(spacing: 6) {
            if session.showsGlobe {
                globe()
                    .frame(width: 44, height: 44)
                    .hiddenDuringCursorMovement(session.isMovingCursor)
            }
            Button {
                session.send(.shift)
            } label: {
                Image(systemName: input.isShifted ? "shift.fill" : "shift")
            }
            .buttonStyle(InstrumentKeyStyle(height: 44, emphasized: input.isShifted))
            .frame(width: 44)
            .accessibilityLabel("Shift")
            .accessibilityValue(input.isShifted ? "On" : "Off")
            .hiddenDuringCursorMovement(session.isMovingCursor)

            spaceKey

            DeleteKeySurface(session: session)
                .frame(width: 44, height: 44)
                .hiddenDuringCursorMovement(session.isMovingCursor)

            Button {
                session.send(.newLine)
            } label: {
                Image(systemName: "return")
            }
            .buttonStyle(InstrumentKeyStyle(height: 44))
            .frame(width: 44)
            .accessibilityLabel("Return")
            .hiddenDuringCursorMovement(session.isMovingCursor)
        }
    }

    private var spaceKey: some View {
        SpaceKeySurface(session: session)
            .frame(maxWidth: .infinity)
            .frame(height: 44)
    }
}

struct InstrumentKeyStyle: ButtonStyle {
    static let cornerRadius: CGFloat = 12

    let height: CGFloat
    var emphasized = false
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .medium))
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .foregroundStyle(KeyboardPalette.text)
            .opacity(configuration.isPressed ? 0.7 : isEnabled ? 1 : 0.48)
            .keyboardControlSurface(tint: emphasized ? KeyboardPalette.accent.opacity(0.25) : nil)
            .contentShape(.rect(cornerRadius: Self.cornerRadius))
    }
}

extension UIButton.Configuration {
    @MainActor
    static var morseKey: Self {
        var style: Self
        if #available(iOS 26, *) {
            style = .glass()
        } else {
            style = .filled()
            style.baseBackgroundColor = .secondarySystemGroupedBackground
        }
        style.baseForegroundColor = .label
        style.background.cornerRadius = InstrumentKeyStyle.cornerRadius
        style.cornerStyle = .fixed
        return style
    }
}

private extension View {
    func hiddenDuringCursorMovement(_ isMovingCursor: Bool) -> some View {
        opacity(isMovingCursor ? 0 : 1)
            .allowsHitTesting(!isMovingCursor)
            .accessibilityHidden(isMovingCursor)
    }

    @ViewBuilder
    func keyboardControlSurface(tint: Color?) -> some View {
        let shape = RoundedRectangle(cornerRadius: InstrumentKeyStyle.cornerRadius)
        if #available(iOS 26, *) {
            glassEffect(.regular.tint(tint).interactive(), in: shape)
        } else {
            background {
                shape.fill(KeyboardPalette.key)
                if let tint {
                    shape.fill(tint)
                }
            }
        }
    }
}

struct SignalMark: View {
    let symbol: MorseSymbol
    var size: CGFloat = 6

    var body: some View {
        Capsule()
            .frame(width: symbol == .dash ? size * 2.4 : size, height: size)
            .accessibilityHidden(true)
    }
}
