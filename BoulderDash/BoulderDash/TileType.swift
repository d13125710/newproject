import Foundation

enum TileType: Equatable {
    case empty
    case dirt
    case wall
    case boulder
    case diamond
    case exit
    case firefly
}

struct Point: Hashable {
    var x: Int
    var y: Int

    func offset(_ dx: Int, _ dy: Int) -> Point {
        Point(x: x + dx, y: y + dy)
    }
}

enum Direction: CaseIterable {
    case up, right, down, left

    var delta: (dx: Int, dy: Int) {
        switch self {
        case .up: return (0, -1)
        case .right: return (1, 0)
        case .down: return (0, 1)
        case .left: return (-1, 0)
        }
    }

    func turnedLeft() -> Direction {
        switch self {
        case .up: return .left
        case .left: return .down
        case .down: return .right
        case .right: return .up
        }
    }

    func turnedRight() -> Direction {
        switch self {
        case .up: return .right
        case .right: return .down
        case .down: return .left
        case .left: return .up
        }
    }

    func opposite() -> Direction {
        turnedRight().turnedRight()
    }
}
