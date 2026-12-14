import SwiftUI

struct MorseTreeBoard: View {
    let input: MorseInput
    let onLetter: (MorseLetter) -> Void
    private let nextBranchColor = KeyboardPalette.accent.opacity(0.72)

    var body: some View {
        GeometryReader { proxy in
            let gridTop = min(18, proxy.size.height / 8)
            let cell = CGSize(width: proxy.size.width / 7, height: (proxy.size.height - gridTop) / 7)
            let start = CGPoint(x: cell.width * 3, y: gridTop - 3)

            ZStack(alignment: .topLeading) {
                Canvas { context, _ in
                    for letter in MorseLetter.tree {
                        let parent = MorseLetter.byCode[letter.parentCode]
                        var connector = Path()
                        connector.move(to: parent.map { center($0, in: cell, top: gridTop) } ?? start)
                        connector.addLine(to: center(letter, in: cell, top: gridTop))
                        let active = input.isOnPath(letter)
                        let next = isNext(letter)
                        let color = active ? KeyboardPalette.accent : next ? nextBranchColor : KeyboardPalette.line
                        let style = StrokeStyle(lineWidth: active ? 2.5 : 1.25, lineCap: .round, dash: next ? [3, 3] : [])
                        context.stroke(connector, with: .color(color), style: style)
                    }
                }
                .allowsHitTesting(false)
                .accessibilityHidden(true)

                ForEach(MorseLetter.tree) { letter in
                    node(letter, cell: cell)
                        .position(center(letter, in: cell, top: gridTop))
                }

                if gridTop >= 16 {
                    Text("Start")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(KeyboardPalette.muted)
                        .position(x: start.x, y: gridTop - 14)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }

                RoundedRectangle(cornerRadius: 2)
                    .fill(KeyboardPalette.accent)
                    .frame(width: 6, height: 6)
                    .rotationEffect(.degrees(45))
                    .position(start)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
        }
    }

    private func node(_ letter: MorseLetter, cell: CGSize) -> some View {
        let selected = input.code == letter.code
        let highlighted = input.isOnPath(letter)
        let next = isNext(letter)
        let text = input.text(for: letter)

        return Button {
            onLetter(letter)
        } label: {
            HStack(spacing: 3) {
                if let symbol = letter.lastSymbol {
                    SignalMark(symbol: symbol, size: 4)
                        .foregroundStyle(selected ? KeyboardPalette.selectionText : next ? nextBranchColor : KeyboardPalette.muted)
                }
                Text(text)
                    .font(.system(size: 15, weight: .semibold))
            }
            .foregroundStyle(selected ? KeyboardPalette.selectionText : KeyboardPalette.text)
            .frame(width: min(46, max(0, cell.width - 8)), height: min(31, max(0, cell.height - 4)))
            .background {
                let shape = RoundedRectangle(cornerRadius: 8)
                shape.fill(selected ? KeyboardPalette.selection : KeyboardPalette.key)
                if highlighted && !selected {
                    shape.fill(KeyboardPalette.accent.opacity(0.13))
                }
            }
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .strokeBorder(
                        highlighted ? KeyboardPalette.accent : next ? nextBranchColor : KeyboardPalette.line,
                        style: StrokeStyle(lineWidth: selected ? 0 : 1, dash: next ? [3, 3] : [])
                    )
            }
            .frame(width: cell.width, height: cell.height)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(text)
        .accessibilityHint("\(letter.spokenCode). Inserts the letter.")
        .accessibilityAddTraits(selected ? [.isSelected] : [])
        .accessibilityIdentifier("morse.letter.\(letter.text)")
    }

    private func isNext(_ letter: MorseLetter) -> Bool {
        letter.parentCode == input.code
    }

    private func center(_ letter: MorseLetter, in cell: CGSize, top: CGFloat) -> CGPoint {
        CGPoint(x: (CGFloat(letter.column) + 0.5) * cell.width,
                y: top + (CGFloat(letter.row) + 0.5) * cell.height)
    }
}
