import SwiftUI
import UIKit

struct AboutPage: View {
    @EnvironmentObject private var toastCenter: LumaToastCenter
    @State private var selectedTab = AboutTab.about
    @State private var patchNotes = LumaPatchNote.load()

    private var version: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0.1.0"
    }

    private var build: String {
        let rawValue = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "7"
        return String(format: "%04d", Int(rawValue) ?? 0)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                Picker("About Luma Sections", selection: $selectedTab) {
                    Text("About").tag(AboutTab.about)
                    Text("Patch Notes").tag(AboutTab.patchNotes)
                }
                .pickerStyle(.segmented)

                if selectedTab == .about {
                    aboutContent
                } else {
                    patchNotesContent
                }
            }
            .padding(18)
            .frame(maxWidth: 760)
            .frame(maxWidth: .infinity)
        }
        .background(EditorPalette.background.ignoresSafeArea())
        .navigationTitle("About Luma")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { toastCenter.dismiss() }
    }

    private var aboutContent: some View {
        VStack(spacing: 22) {
            ZStack {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(LinearGradient(colors: [EditorPalette.accent.opacity(0.28), EditorPalette.surface], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(height: 190)
                VStack(spacing: 12) {
                    LumaBrandMark(size: 58)
                    Text("LUMA")
                        .font(.system(size: 25, weight: .black, design: .rounded))
                        .tracking(4)
                        .foregroundStyle(EditorPalette.foreground)
                    Text("VIDEO EDITOR")
                        .font(.system(size: 10, weight: .bold))
                        .tracking(2.4)
                        .foregroundStyle(EditorPalette.muted)
                }
            }
            VStack(spacing: 8) {
                Text("Create with intention.")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundStyle(EditorPalette.foreground)
                Text("A mobile-first workspace for compositions, motion, and video editing.")
                    .font(.system(size: 13))
                    .foregroundStyle(EditorPalette.muted)
                    .multilineTextAlignment(.center)
            }
            HStack {
                aboutValue("Version", value: version)
                Spacer()
                aboutValue("Build", value: build)
                Spacer()
                aboutValue("iOS", value: UIDevice.current.systemVersion)
            }
            .padding(16)
            .background(EditorPalette.surface, in: RoundedRectangle(cornerRadius: 16))
            Text("Made by Toxxic Tech")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(EditorPalette.muted)
        }
    }

    private var patchNotesContent: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 5) {
                Text("LATEST CHANGES")
                    .font(.system(size: 10, weight: .bold))
                    .tracking(1.5)
                    .foregroundStyle(EditorPalette.accent)
                Text("Version \(version) · Build \(build)")
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundStyle(EditorPalette.foreground)
            }
            if patchNotes.isEmpty {
                Text("No release notes are available.")
                    .font(.system(size: 12))
                    .foregroundStyle(EditorPalette.muted)
            } else {
                ForEach(patchNotes) { note in
                    patchNote(note.title, detail: note.detail)
                }
            }
        }
    }

    private func patchNote(_ title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 11) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(EditorPalette.accent)
                .padding(.top, 2)
            VStack(alignment: .leading, spacing: 4) {
                Text(LocalizedStringKey(title))
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(EditorPalette.foreground)
                Text(LocalizedStringKey(detail))
                    .font(.system(size: 12))
                    .foregroundStyle(EditorPalette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(13)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(EditorPalette.surface, in: RoundedRectangle(cornerRadius: 13))
    }

    private func aboutValue(_ title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(LocalizedStringKey(title)).textCase(.uppercase)
                .font(.system(size: 9, weight: .bold))
                .tracking(1.1)
                .foregroundStyle(EditorPalette.muted)
            Text(value)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(EditorPalette.foreground)
        }
    }
}

private enum AboutTab {
    case about
    case patchNotes
}


private struct LumaPatchNote: Decodable, Identifiable {
    let id: String
    let title: String
    let detail: String

    static func load() -> [LumaPatchNote] {
        guard let url = Bundle.main.url(forResource: "patches", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let document = try? JSONDecoder().decode(LumaPatchNotesDocument.self, from: data) else {
            return []
        }
        return document.patches
    }
}

private struct LumaPatchNotesDocument: Decodable {
    let schemaVersion: Int
    let patches: [LumaPatchNote]
}
