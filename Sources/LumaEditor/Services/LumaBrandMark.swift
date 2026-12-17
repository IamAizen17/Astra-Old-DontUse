import SwiftUI

struct LumaBrandMark: View {
    let size: CGFloat

    var body: some View {
        ZStack {
            Circle()
                .fill(Color(red: 0.018, green: 0.035, blue: 0.09))
            Image(systemName: "camera.aperture")
                .font(.system(size: size * 0.78, weight: .light))
                .foregroundStyle(
                    LinearGradient(
                        colors: [
                            Color(red: 0.20, green: 0.95, blue: 1.0),
                            Color(red: 0.08, green: 0.42, blue: 1.0)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            Image(systemName: "play.fill")
                .font(.system(size: size * 0.24, weight: .bold))
                .foregroundStyle(.white)
                .offset(x: size * 0.025)
            Ellipse()
                .stroke(
                    LinearGradient(
                        colors: [Color.cyan.opacity(0.95), Color.blue.opacity(0.85)],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    lineWidth: max(1.5, size * 0.045)
                )
                .frame(width: size * 1.08, height: size * 0.34)
                .rotationEffect(.degrees(-24))
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .accessibilityHidden(true)
    }
}
