import SwiftUI

struct HomePage: View {
    var body: some View {
        NavigationStack {
            ZStack {
                EditorPalette.background.ignoresSafeArea()
                VStack(alignment: .leading, spacing: 22) {
                    Text("Projects").font(.system(size: 30, weight: .bold)).foregroundStyle(.white)
                    NavigationLink { EditorWorkspaceView() } label: {
                        HStack(spacing: 14) {
                            Image(systemName: "plus").font(.system(size: 24)).frame(width: 54, height: 54).background(EditorPalette.accent, in: RoundedRectangle(cornerRadius: 12)).foregroundStyle(.black)
                            VStack(alignment: .leading, spacing: 4) {
                                Text("New Project").font(.system(size: 17, weight: .semibold))
                                Text("Open the editor workspace").font(.system(size: 12)).foregroundStyle(EditorPalette.muted)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").foregroundStyle(EditorPalette.muted)
                        }.foregroundStyle(.white).padding(14).background(EditorPalette.surface, in: RoundedRectangle(cornerRadius: 16))
                    }.buttonStyle(.plain)
                    Spacer()
                }.padding(20)
            }.toolbar(.hidden, for: .navigationBar)
        }
    }
}
