import SwiftUI

struct HomePage: View {
    let projects: [LumaProject]
    let onOpenProject: (LumaProject) -> Void
    let onViewAll: () -> Void
    let onCreateProject: () -> Void

    @State private var bannerIsAnimating = false
    @AppStorage("luma.reduceMotion") private var reduceMotion = false
    @Environment(\.accessibilityReduceMotion) private var systemReduceMotion

    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(alignment: .leading, spacing: geometry.size.height < 450 ? 14 : 25) {
                    welcomeBanner(compact: geometry.size.height < 450)
                    HStack(alignment: .firstTextBaseline) {
                        Text("Projects")
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                            .foregroundStyle(EditorPalette.foreground)
                        Spacer()
                        Button(action: onViewAll) {
                            HStack(spacing: 5) {
                                Text("View Other Projects")
                                Image(systemName: "arrow.up.right")
                            }
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(EditorPalette.accent)
                        }
                        .buttonStyle(.plain)
                    }
                    if projects.isEmpty {
                        EmptyHomeProjects(onCreateProject: onCreateProject)
                    } else {
                        LazyVGrid(columns: geometry.size.width > geometry.size.height ? [GridItem(.flexible()), GridItem(.flexible())] : [GridItem(.flexible())], spacing: 9) {
                            ForEach(projects.prefix(3)) { project in
                                Button { onOpenProject(project) } label: {
                                    HStack(spacing: 12) {
                                        ProjectThumbnail(project: project, compact: true)
                                            .frame(width: 76, height: 50)
                                            .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(project.name)
                                                .font(.system(size: 14, weight: .semibold))
                                                .foregroundStyle(EditorPalette.foreground)
                                                .lineLimit(1)
                                            Text(project.resolution)
                                                .font(.system(size: 11, weight: .medium))
                                                .foregroundStyle(EditorPalette.muted)
                                        }
                                        Spacer()
                                        Image(systemName: "chevron.right")
                                            .font(.system(size: 11, weight: .semibold))
                                            .foregroundStyle(EditorPalette.muted)
                                    }
                                    .padding(.horizontal, 13)
                                    .padding(.vertical, 10)
                                    .modifier(LumaGlassSurface(radius: 13))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    Spacer(minLength: 10)
                }
                .padding(.horizontal, horizontalPadding(for: geometry.size.width))
                .padding(.top, 20)
                .padding(.bottom, 26)
                .frame(maxWidth: 900)
                .frame(maxWidth: .infinity)
            }
        }
    }

    private func welcomeBanner(compact: Bool) -> some View {
        ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.055, green: 0.16, blue: 0.31),
                            Color(red: 0.045, green: 0.10, blue: 0.19),
                            EditorPalette.surface
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            Circle()
                .stroke(EditorPalette.accent.opacity(0.17), lineWidth: 1)
                .frame(width: compact ? 150 : 190, height: compact ? 150 : 190)
                .offset(x: compact ? 165 : 210, y: 15)
            Circle()
                .stroke(EditorPalette.accent.opacity(0.12), lineWidth: 1)
                .frame(width: compact ? 105 : 135, height: compact ? 105 : 135)
                .offset(x: compact ? 185 : 235, y: 15)
            Image(systemName: "sparkles")
                .font(.system(size: compact ? 54 : 72, weight: .ultraLight))
                .foregroundStyle(EditorPalette.accent.opacity(0.9))
                .rotationEffect(.degrees(bannerIsAnimating ? 9 : -9))
                .scaleEffect(bannerIsAnimating ? 1.06 : 0.94)
                .offset(x: compact ? 175 : 225, y: -1)
                .shadow(color: EditorPalette.accent.opacity(0.32), radius: 24)
            VStack(alignment: .leading, spacing: 10) {
                Text("WELCOME TO LUMA")
                    .font(.system(size: 10, weight: .heavy))
                    .tracking(2.2)
                    .foregroundStyle(EditorPalette.accent)
                Text("Make every frame\ncount.")
                    .font(.system(size: compact ? 22 : 27, weight: .bold, design: .rounded))
                    .foregroundStyle(EditorPalette.foreground)
                    .fixedSize(horizontal: false, vertical: true)
                Text("Your next great edit starts here.")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white.opacity(0.66))
            }
            .padding(.vertical, compact ? 16 : 25)
            .padding(.leading, 21)
            .padding(.trailing, compact ? 75 : 90)
        }
        .frame(height: compact ? 132 : 174)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(.white.opacity(0.07), lineWidth: 1)
        }
        .shadow(color: EditorPalette.accent.opacity(0.07), radius: 22, y: 9)
        .onAppear {
            guard !reduceMotion && !systemReduceMotion else { return }
            withAnimation(.easeInOut(duration: 3.2).repeatForever(autoreverses: true)) {
                bannerIsAnimating = true
            }
        }
        .onChange(of: reduceMotion) { _ in updateBannerMotion() }
        .onChange(of: systemReduceMotion) { _ in updateBannerMotion() }
    }

    private func updateBannerMotion() {
        guard !reduceMotion && !systemReduceMotion else {
            bannerIsAnimating = false
            return
        }
        withAnimation(.easeInOut(duration: 3.2).repeatForever(autoreverses: true)) {
            bannerIsAnimating = true
        }
    }

    private func horizontalPadding(for width: CGFloat) -> CGFloat {
        width > 700 ? 34 : 20
    }
}

private struct EmptyHomeProjects: View {
    let onCreateProject: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                Image(systemName: "square.stack.3d.up")
                    .font(.system(size: 22, weight: .light))
                    .foregroundStyle(EditorPalette.accent)
                    .frame(width: 46, height: 46)
                    .background(EditorPalette.accent.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
                VStack(alignment: .leading, spacing: 4) {
                    Text("No projects yet")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(EditorPalette.foreground)
                    Text("Create a composition and it will appear here.")
                        .font(.system(size: 11))
                        .foregroundStyle(EditorPalette.muted)
                }
            }
            Button(action: onCreateProject) {
                Label("Create your first project", systemImage: "plus")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(EditorPalette.accent)
            }
            .buttonStyle(.plain)
        }
        .padding(15)
        .frame(maxWidth: .infinity, alignment: .leading)
        .modifier(LumaGlassSurface(radius: 15))
    }
}
