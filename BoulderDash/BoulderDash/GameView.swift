import SwiftUI

struct GameView: View {
    @StateObject private var engine = GameEngine()

    var body: some View {
        VStack(spacing: 12) {
            hud

            GeometryReader { geo in
                let tileSize = min(
                    geo.size.width / CGFloat(GameEngine.columns),
                    geo.size.height / CGFloat(GameEngine.rows)
                )
                Canvas { context, _ in
                    for y in 0..<GameEngine.rows {
                        for x in 0..<GameEngine.columns {
                            let rect = CGRect(
                                x: CGFloat(x) * tileSize,
                                y: CGFloat(y) * tileSize,
                                width: tileSize,
                                height: tileSize
                            )
                            context.fill(Path(rect), with: .color(color(for: engine.grid[y][x])))

                            if engine.playerPos == Point(x: x, y: y) {
                                let inset = rect.insetBy(dx: tileSize * 0.15, dy: tileSize * 0.15)
                                context.fill(Path(ellipseIn: inset), with: .color(.white))
                            }
                        }
                    }
                }
                .frame(
                    width: tileSize * CGFloat(GameEngine.columns),
                    height: tileSize * CGFloat(GameEngine.rows)
                )
                .frame(width: geo.size.width, height: geo.size.height)
                .background(Color.black)
            }
            .aspectRatio(CGFloat(GameEngine.columns) / CGFloat(GameEngine.rows), contentMode: .fit)
            .gesture(swipeGesture)

            controls
        }
        .padding()
        .overlay {
            if engine.state != .playing {
                resultOverlay
            }
        }
    }

    private var hud: some View {
        HStack {
            Label("\(engine.score)", systemImage: "star.fill")
            Spacer()
            Label("\(engine.diamondsCollected)/\(engine.requiredDiamonds)", systemImage: "diamond.fill")
            Spacer()
            Label("\(engine.timeRemaining)", systemImage: "clock.fill")
        }
        .font(.headline)
        .monospacedDigit()
    }

    private var controls: some View {
        VStack(spacing: 8) {
            directionButton(.up, systemImage: "arrow.up")
            HStack(spacing: 8) {
                directionButton(.left, systemImage: "arrow.left")
                directionButton(.down, systemImage: "arrow.down")
                directionButton(.right, systemImage: "arrow.right")
            }
        }
    }

    private func directionButton(_ direction: Direction, systemImage: String) -> some View {
        Button {
            let d = direction.delta
            engine.move(dx: d.dx, dy: d.dy)
        } label: {
            Image(systemName: systemImage)
                .font(.title)
                .frame(width: 56, height: 56)
                .background(Color.gray.opacity(0.25))
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    private var swipeGesture: some Gesture {
        DragGesture(minimumDistance: 20)
            .onEnded { value in
                let dx = value.translation.width
                let dy = value.translation.height
                if abs(dx) > abs(dy) {
                    engine.move(dx: dx > 0 ? 1 : -1, dy: 0)
                } else {
                    engine.move(dx: 0, dy: dy > 0 ? 1 : -1)
                }
            }
    }

    private var resultOverlay: some View {
        VStack(spacing: 16) {
            Text(engine.state == .won ? "Cave Cleared!" : "Game Over")
                .font(.largeTitle.bold())
            Text("Score: \(engine.score)")
                .font(.title2)
            Button("Play Again") {
                engine.restart()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(32)
        .background(.black.opacity(0.8))
        .foregroundStyle(.white)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func color(for tile: TileType) -> Color {
        switch tile {
        case .empty: return .black
        case .dirt: return .brown
        case .wall: return .gray
        case .boulder: return Color(white: 0.6)
        case .diamond: return .cyan
        case .exit: return engine.exitOpen ? .green : Color(red: 0.2, green: 0.4, blue: 0.2)
        case .firefly: return .red
        }
    }
}

#Preview {
    GameView()
}
