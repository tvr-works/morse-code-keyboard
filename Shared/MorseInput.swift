enum MorseSymbol: Character {
    case dash = "-"
    case dot = "."

    var name: String {
        switch self {
        case .dash: "Dash"
        case .dot: "Dot"
        }
    }
}

struct MorseLetter: Identifiable {
    let text: String
    let code: String
    let column: Int
    let row: Int

    var id: String { code }
    var parentCode: String { String(code.dropLast()) }
    var lastSymbol: MorseSymbol? { code.last.flatMap(MorseSymbol.init(rawValue:)) }
    var spokenCode: String {
        code.compactMap { MorseSymbol(rawValue: $0)?.name.lowercased() }
            .joined(separator: ", ")
    }

    init(_ text: String, _ code: String, _ column: Int, _ row: Int) {
        self.text = text
        self.code = code
        self.column = column
        self.row = row
    }

    // On the T side, dashes go left and dots go down. On the E side, dots go right and dashes go down.
    static let tree: [Self] = [
        .init("O", "---", 0, 0), .init("M", "--", 1, 0), .init("T", "-", 2, 0),
        .init("E", ".", 3, 0), .init("I", "..", 4, 0), .init("S", "...", 5, 0), .init("H", "....", 6, 0),
        .init("Q", "--.-", 0, 1), .init("G", "--.", 1, 1), .init("V", "...-", 5, 1),
        .init("Z", "--..", 1, 2), .init("U", "..-", 4, 2), .init("F", "..-.", 5, 2),
        .init("Y", "-.--", 0, 3), .init("K", "-.-", 1, 3), .init("N", "-.", 2, 3),
        .init("A", ".-", 3, 3), .init("R", ".-.", 4, 3), .init("L", ".-..", 5, 3),
        .init("C", "-.-.", 1, 4),
        .init("X", "-..-", 1, 5), .init("D", "-..", 2, 5),
        .init("W", ".--", 3, 5), .init("P", ".--.", 4, 5),
        .init("B", "-...", 2, 6), .init("J", ".---", 3, 6)
    ]

    static let byCode = Dictionary(uniqueKeysWithValues: tree.map { ($0.code, $0) })
}

struct MorseInput {
    enum Action {
        case symbol(MorseSymbol)
        case letter(MorseLetter)
        case commit
        case shift
        case delete
        case space
        case newLine
    }

    enum Edit {
        case insert(String)
        case deleteBackward
        case moveCursor(Int)
    }

    private(set) var code = ""
    private(set) var isShifted = false

    var pendingLetter: MorseLetter? { MorseLetter.byCode[code] }

    func text(for letter: MorseLetter) -> String {
        isShifted ? letter.text : letter.text.lowercased()
    }

    func canAppend(_ symbol: MorseSymbol) -> Bool {
        MorseLetter.byCode[code + String(symbol.rawValue)] != nil
    }

    func isOnPath(_ letter: MorseLetter) -> Bool {
        code.hasPrefix(letter.code)
    }

    mutating func apply(_ action: Action) -> Edit? {
        switch action {
        case .symbol(let symbol):
            if canAppend(symbol) { code.append(symbol.rawValue) }
            return nil
        case .letter(let letter):
            return .insert(finish(letter))
        case .commit:
            guard let pendingLetter else { return nil }
            return .insert(finish(pendingLetter))
        case .shift:
            isShifted.toggle()
            return nil
        case .delete:
            guard !code.isEmpty else { return .deleteBackward }
            code.removeLast()
            return nil
        case .space:
            return .insert(finish(pendingLetter) + " ")
        case .newLine:
            return .insert(finish(pendingLetter) + "\n")
        }
    }

    mutating func reset() {
        self = Self()
    }

    private mutating func finish(_ letter: MorseLetter?) -> String {
        code = ""
        guard let letter else { return "" }
        let text = text(for: letter)
        isShifted = false
        return text
    }
}
