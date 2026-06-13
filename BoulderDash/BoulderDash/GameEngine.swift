import Foundation
import Combine

final class GameEngine: ObservableObject {
    enum GameState: Equatable {
        case playing
        case won
        case lost
    }

    static let columns = Level.columns
    static let rows = Level.rows

    @Published private(set) var grid: [[TileType]]
    @Published private(set) var playerPos: Point
    @Published private(set) var score = 0
    @Published private(set) var diamondsCollected = 0
    @Published private(set) var timeRemaining = Level.initialTime
    @Published private(set) var state: GameState = .playing
    @Published private(set) var exitOpen = false

    let requiredDiamonds = Level.requiredDiamonds

    private var fireflyStates: [(pos: Point, dir: Direction)]
    private var gravityTimer: Timer?
    private var countdownTimer: Timer?

    init() {
        grid = Level.buildGrid()
        playerPos = Level.playerStart
        fireflyStates = Level.fireflyStartStates()
        startTimers()
    }

    deinit {
        stopTimers()
    }

    // MARK: - Timers

    private func startTimers() {
        gravityTimer = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { [weak self] _ in
            self?.tick()
        }
        countdownTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.tickClock()
        }
    }

    private func stopTimers() {
        gravityTimer?.invalidate()
        countdownTimer?.invalidate()
        gravityTimer = nil
        countdownTimer = nil
    }

    // MARK: - Public actions

    func restart() {
        stopTimers()
        grid = Level.buildGrid()
        playerPos = Level.playerStart
        fireflyStates = Level.fireflyStartStates()
        score = 0
        diamondsCollected = 0
        timeRemaining = Level.initialTime
        exitOpen = false
        state = .playing
        startTimers()
    }

    func move(dx: Int, dy: Int) {
        guard state == .playing else { return }

        let target = playerPos.offset(dx, dy)
        guard isInBounds(target) else { return }

        switch grid[target.y][target.x] {
        case .wall:
            break

        case .firefly:
            die()

        case .empty, .dirt:
            performMove(to: target)

        case .diamond:
            diamondsCollected += 1
            score += 10
            if diamondsCollected >= requiredDiamonds {
                exitOpen = true
            }
            performMove(to: target)

        case .boulder:
            guard dy == 0, dx != 0 else { return }
            let beyond = target.offset(dx, dy)
            guard isInBounds(beyond), grid[beyond.y][beyond.x] == .empty else { return }
            grid[beyond.y][beyond.x] = .boulder
            performMove(to: target)

        case .exit:
            if exitOpen {
                win()
            }
        }
    }

    // MARK: - Movement helper

    private func performMove(to target: Point) {
        grid[playerPos.y][playerPos.x] = .empty
        grid[target.y][target.x] = .empty
        playerPos = target
    }

    // MARK: - Game loop

    private func tick() {
        guard state == .playing else { return }
        applyGravity()
        guard state == .playing else { return }
        moveFireflies()
    }

    private func tickClock() {
        guard state == .playing else { return }
        timeRemaining -= 1
        if timeRemaining <= 0 {
            timeRemaining = 0
            die()
        }
    }

    private func applyGravity() {
        for y in stride(from: GameEngine.rows - 2, through: 1, by: -1) {
            for x in 1..<(GameEngine.columns - 1) {
                let cell = grid[y][x]
                guard cell == .boulder || cell == .diamond else { continue }

                let below = Point(x: x, y: y + 1)
                if grid[below.y][below.x] == .empty {
                    if below == playerPos {
                        grid[y][x] = .empty
                        die()
                        return
                    }
                    grid[below.y][below.x] = cell
                    grid[y][x] = .empty
                    continue
                }

                if grid[below.y][below.x] == .firefly {
                    grid[below.y][below.x] = .diamond
                    grid[y][x] = .empty
                    fireflyStates.removeAll { $0.pos == below }
                    continue
                }

                if canRoll(toX: x - 1, y: y, belowY: y + 1) {
                    grid[y][x - 1] = cell
                    grid[y][x] = .empty
                } else if canRoll(toX: x + 1, y: y, belowY: y + 1) {
                    grid[y][x + 1] = cell
                    grid[y][x] = .empty
                }
            }
        }
    }

    private func canRoll(toX x: Int, y: Int, belowY: Int) -> Bool {
        guard x > 0, x < GameEngine.columns - 1 else { return false }
        return grid[y][x] == .empty && grid[belowY][x] == .empty
    }

    private func moveFireflies() {
        for i in fireflyStates.indices {
            let (pos, dir) = fireflyStates[i]
            guard grid[pos.y][pos.x] == .firefly else { continue }

            let candidates = [dir.turnedLeft(), dir, dir.turnedRight(), dir.opposite()]
            for candidate in candidates {
                let delta = candidate.delta
                let next = pos.offset(delta.dx, delta.dy)
                guard isInBounds(next) else { continue }

                if next == playerPos {
                    die()
                    return
                }

                if grid[next.y][next.x] == .empty {
                    grid[pos.y][pos.x] = .empty
                    grid[next.y][next.x] = .firefly
                    fireflyStates[i] = (next, candidate)
                    break
                }
            }
        }
    }

    private func die() {
        guard state == .playing else { return }
        state = .lost
        stopTimers()
    }

    private func win() {
        guard state == .playing else { return }
        score += timeRemaining
        state = .won
        stopTimers()
    }

    private func isInBounds(_ p: Point) -> Bool {
        p.x >= 0 && p.x < GameEngine.columns && p.y >= 0 && p.y < GameEngine.rows
    }
}
