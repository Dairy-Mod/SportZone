
import SwiftUI

struct StarRating: View {
    let rating: Double
    var maxStars: Int = 5
    var size: CGFloat = 14

    var body: some View {
        HStack(spacing: 2) {
            ForEach(1...maxStars, id: \.self) { i in
                Image(systemName: starImageName(for: i))
                    .resizable()
                    .scaledToFit()
                    .frame(width: size, height: size)
                    .foregroundColor(.orange)
            }
        }
    }

    private func starImageName(for index: Int) -> String {
        let d = rating - Double(index - 1)
        if d >= 1 { return "star.fill" }
        if d >= 0.5 { return "star.leadinghalf.filled" }
        return "star"
    }
}

#Preview {
    VStack {
        StarRating(rating: 4.3)
        StarRating(rating: 3.5, size: 20)
    }
}
