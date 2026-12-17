import SwiftUI
import UIKit

struct AboutPage: View {
    @Environment(\.dismiss) private var dismiss

    private var version: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }

    private var build: String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 22) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .fill(LinearGradient(colors: [EditorPalette.accent.opacity(0.28), EditorPalette.surface], startPoint: .topLeading, endPoint: .bottomTrailing))
                            .frame(height: 190)
                        VStack(spacing: 12) {
                            Image(systemName: "circle.hexagongrid.fill")
                                .font(.system(size: 48, weight: .light))
                                .foregroundStyle(EditorPalette.accent)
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
                .padding(20)
            }
            .background(EditorPalette.background.ignoresSafeArea())
            .navigationTitle("About Luma")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func aboutValue(_ title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title.uppercased())
                .font(.system(size: 9, weight: .bold))
                .tracking(1.1)
                .foregroundStyle(EditorPalette.muted)
            Text(value)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(EditorPalette.foreground)
        }
    }
}
