import Foundation

struct Level {
    static let columns = 20
    static let rows = 24
    static let requiredDiamonds = 12
    static let initialTime = 150

    static let playerStart = Point(x: 1, y: 1)
    static let exitPoint = Point(x: 18, y: 21)

    private static let boulders: [Point] = [
        Point(x: 3, y: 2), Point(x: 7, y: 2), Point(x: 11, y: 3), Point(x: 15, y: 2),
        Point(x: 4, y: 5), Point(x: 9, y: 6), Point(x: 13, y: 5), Point(x: 6, y: 8),
        Point(x: 2, y: 9), Point(x: 16, y: 8), Point(x: 10, y: 10), Point(x: 14, y: 12),
        Point(x: 5, y: 13), Point(x: 8, y: 15), Point(x: 12, y: 16), Point(x: 17, y: 14),
        Point(x: 3, y: 17), Point(x: 7, y: 18), Point(x: 11, y: 19), Point(x: 15, y: 20)
    ]

    private static let diamonds: [Point] = [
        Point(x: 5, y: 2), Point(x: 9, y: 2), Point(x: 13, y: 2), Point(x: 2, y: 4),
        Point(x: 6, y: 4), Point(x: 10, y: 4), Point(x: 14, y: 4), Point(x: 17, y: 5),
        Point(x: 4, y: 7), Point(x: 8, y: 7), Point(x: 12, y: 7), Point(x: 16, y: 7),
        Point(x: 3, y: 11), Point(x: 7, y: 11), Point(x: 11, y: 13), Point(x: 15, y: 17),
        Point(x: 2, y: 20), Point(x: 6, y: 20), Point(x: 10, y: 21), Point(x: 14, y: 21)
    ]

    private static let fireflies: [Point] = [
        Point(x: 17, y: 2), Point(x: 2, y: 12), Point(x: 16, y: 18)
    ]

    private static let emptyCells: [Point] = [
        Point(x: 16, y: 3), Point(x: 17, y: 3), Point(x: 16, y: 4),
        Point(x: 2, y: 11), Point(x: 2, y: 13), Point(x: 3, y: 12),
        Point(x: 16, y: 17), Point(x: 16, y: 19), Point(x: 17, y: 18), Point(x: 17, y: 19)
    ]

    private static let innerWalls: [Point] = [
        Point(x: 9, y: 8), Point(x: 9, y: 9),
        Point(x: 4, y: 14), Point(x: 5, y: 14), Point(x: 6, y: 14)
    ]

    static func buildGrid() -> [[TileType]] {
        var grid = Array(
            repeating: Array(repeating: TileType.dirt, count: columns),
            count: rows
        )

        for x in 0..<columns {
            grid[0][x] = .wall
            grid[rows - 1][x] = .wall
        }
        for y in 0..<rows {
            grid[y][0] = .wall
            grid[y][columns - 1] = .wall
        }

        for p in emptyCells { grid[p.y][p.x] = .empty }
        for p in innerWalls { grid[p.y][p.x] = .wall }
        for p in boulders { grid[p.y][p.x] = .boulder }
        for p in diamonds { grid[p.y][p.x] = .diamond }
        for p in fireflies { grid[p.y][p.x] = .firefly }

        grid[exitPoint.y][exitPoint.x] = .exit
        grid[playerStart.y][playerStart.x] = .empty

        return grid
    }

    static func fireflyStartStates() -> [(Point, Direction)] {
        fireflies.map { ($0, .up) }
    }
}
