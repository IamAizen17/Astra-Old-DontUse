import SwiftUI

struct ProjectThumbnail: View {
    let project: LumaProject
    var compact: Bool = false

    private var ratio: CGFloat {
        let pieces = project.aspectRatio.split(whereSeparator: { $0 == ":" || $0 == "×" || $0 == "x" })
        guard pieces.count == 2,
              let width = Double(pieces[0].trimmingCharacters(in: .whitespaces)),
              let height = Double(pieces[1].trimmingCharacters(in: .whitespaces)),
              width > 0, height > 0 else { return 16.0 / 9.0 }
        return min(max(width / height, 0.45), 2.4)
    }

    var body: some View {
        ZStack {
            LinearGradient(colors: [EditorPalette.accent.opacity(0.42), Color(red: 0.10, green: 0.16, blue: 0.27), EditorPalette.surface], startPoint: .topLeading, endPoint: .bottomTrailing)
            Circle().stroke(.white.opacity(0.14), lineWidth: 1).frame(width: 90, height: 90).offset(x: 30, y: -20)
            RoundedRectangle(cornerRadius: 5).fill(.white.opacity(0.13)).frame(width: 54, height: 31).overlay {
                Image(systemName: "play.fill").font(.system(size: 10, weight: .bold)).foregroundStyle(.white.opacity(0.9))
            }
            VStack {
                Spacer()
                HStack {
                    Text(project.resolution).font(.system(size: compact ? 6 : 8, weight: .bold, design: .rounded)).foregroundStyle(.white.opacity(0.85))
                    Spacer()
                    Text("\(project.frameRate) FPS").font(.system(size: compact ? 6 : 8, weight: .bold, design: .rounded)).foregroundStyle(.white.opacity(0.85))
                }.padding(compact ? 4 : 7)
            }
        }
        .aspectRatio(ratio, contentMode: .fit)
        .accessibilityLabel("\(project.name) thumbnail")
    }
}
