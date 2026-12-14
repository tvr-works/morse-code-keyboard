import Foundation
import Observation

@MainActor
@Observable
final class KeyboardSession {
    static let dashThreshold: TimeInterval = 0.2
    static let letterPause: TimeInterval = 0.6

    private(set) var input = MorseInput()
    private(set) var isMovingCursor = false
    var showsGlobe = false
    var hapticsEnabled = false

    @ObservationIgnored var onEdit: ((MorseInput.Edit) -> Void)?
    @ObservationIgnored private var pressStartedAt: TimeInterval? {
        didSet {
            dashTask?.cancel()
            dashTask = nil
        }
    }
    @ObservationIgnored private var dashTask: Task<Void, Never>?
    @ObservationIgnored private var isDeletePressed = false
    @ObservationIgnored private var commitDeadline: TimeInterval?
    @ObservationIgnored private var commitTask: Task<Void, Never>?

    func beginPress(at timestamp: TimeInterval, onDash: @escaping () -> Void) {
        guard pressStartedAt == nil, !isMovingCursor else { return }
        if !isDeletePressed, let commitDeadline, timestamp >= commitDeadline {
            perform(.commit)
        } else {
            cancelCommit()
        }

        pressStartedAt = timestamp
        guard input.canAppend(.dash) else { return }
        let remaining = max(0, timestamp + Self.dashThreshold - Self.uptime)
        dashTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(remaining))
            guard !Task.isCancelled, let self else { return }
            self.dashTask = nil
            onDash()
        }
    }

    func endPress(at timestamp: TimeInterval) -> MorseSymbol? {
        guard let pressStartedAt else { return nil }
        let cutoff = pressStartedAt + Self.dashThreshold
        let symbol: MorseSymbol = timestamp < cutoff ? .dot : .dash
        // A release can arrive before the scheduled dash tick runs.
        let needsFeedback = input.canAppend(symbol) && (symbol == .dot || dashTask != nil)
        self.pressStartedAt = nil
        perform(.symbol(symbol), releaseTime: timestamp)
        return needsFeedback ? symbol : nil
    }

    func cancelPress() {
        guard pressStartedAt != nil else { return }
        pressStartedAt = nil
        scheduleCommit(from: Self.uptime)
    }

    func send(_ action: MorseInput.Action) {
        guard !isMovingCursor else { return }
        let wasTiming = commitDeadline != nil || pressStartedAt != nil
        pressStartedAt = nil
        perform(action, releaseTime: wasTiming ? Self.uptime : nil)
    }

    func beginCursorMovement() {
        pressStartedAt = nil
        isDeletePressed = false
        isMovingCursor = true
        perform(.commit)
    }

    func moveCursor(by offset: Int) {
        guard isMovingCursor, offset != 0 else { return }
        onEdit?(.moveCursor(offset))
    }

    func endCursorMovement() {
        isMovingCursor = false
    }

    func beginDeletePress() -> Bool {
        guard !isDeletePressed, !isMovingCursor else { return false }
        isDeletePressed = true
        return repeatDeletePress()
    }

    func repeatDeletePress() -> Bool {
        guard isDeletePressed, !isMovingCursor else { return false }
        send(.delete)
        return true
    }

    func endDeletePress() {
        guard isDeletePressed else { return }
        isDeletePressed = false
        if commitDeadline != nil {
            scheduleCommit(from: Self.uptime)
        }
    }

    func enterAccessibleSymbol(_ symbol: MorseSymbol) {
        guard !isMovingCursor else { return }
        pressStartedAt = nil
        perform(.symbol(symbol))
    }

    func reset() {
        pressStartedAt = nil
        cancelCommit()
        isDeletePressed = false
        endCursorMovement()
        input.reset()
    }

    private static var uptime: TimeInterval { ProcessInfo.processInfo.systemUptime }

    private func perform(_ action: MorseInput.Action, releaseTime: TimeInterval? = nil) {
        cancelCommit()
        let edit = input.apply(action)
        if let releaseTime {
            scheduleCommit(from: releaseTime)
        }
        if let edit {
            onEdit?(edit)
        }
    }

    private func scheduleCommit(from timestamp: TimeInterval) {
        guard input.pendingLetter != nil else { return }
        let deadline = timestamp + Self.letterPause
        commitDeadline = deadline
        guard !isDeletePressed else { return }
        let remaining = max(0, deadline - Self.uptime)
        commitTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(remaining))
            guard !Task.isCancelled else { return }
            self?.perform(.commit)
        }
    }

    private func cancelCommit() {
        commitTask?.cancel()
        commitTask = nil
        commitDeadline = nil
    }
}
