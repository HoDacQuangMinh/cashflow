/*
  RMIT University Vietnam
  Course: COSC3062|COSC3063 iPhone Software Engineering
  Semester: 2025B
  Assessment: Assignment 2
  Author: Ho Dac Quang Minh
  ID: s3893444
  Created  date: 20/08/2025
  Last modified: 09/09/2025
  Acknowledgement: Based on Cashflow game rules
*/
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

