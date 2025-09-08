import SwiftUI

struct PlayerPiece: View {
    let color: Color
    let size: CGFloat
    var position: CGPoint

    var body: some View {
        Circle()
            .fill(color)
            .frame(width: size, height: size)
            .position(position)
            .animation(.easeInOut(duration: 0.5), value: position)
    }
}

