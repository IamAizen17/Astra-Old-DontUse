import SwiftUI

struct OpenSourceLicensesPage: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 7) {
                    Text("Third-party dependencies")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundStyle(EditorPalette.foreground)
                    Text("No third-party Swift Package Manager dependencies are declared in this project at this time.")
                        .font(.system(size: 12))
                        .foregroundStyle(EditorPalette.muted)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .modifier(LumaGlassSurface(radius: 15))

                VStack(alignment: .leading, spacing: 10) {
                    Text("OPEN-SOURCE COMPONENTS")
                        .font(.system(size: 10, weight: .bold))
                        .tracking(1.5)
                        .foregroundStyle(EditorPalette.accent)
                    licenseEntry(
                        name: "LLVM libc++",
                        purpose: "C++ standard library used by the native C++20 engine toolchain.",
                        license: "Apache License 2.0 with LLVM Exceptions",
                        url: "https://llvm.org/LICENSE.txt"
                    )
                }
                .padding(16)
                .modifier(LumaGlassSurface(radius: 15))

                VStack(alignment: .leading, spacing: 8) {
                    Text("Apple SDK frameworks")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(EditorPalette.foreground)
                    Text("SwiftUI, UIKit, AVFoundation, CoreGraphics, Metal, VideoToolbox, and other Apple SDK frameworks are platform-provided technologies. They are not third-party open-source packages and are not listed as open-source dependencies here.")
                        .font(.system(size: 12))
                        .foregroundStyle(EditorPalette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(16)
                .modifier(LumaGlassSurface(radius: 15))
            }
            .padding(18)
            .frame(maxWidth: 760)
            .frame(maxWidth: .infinity)
        }
        .background(EditorPalette.background.ignoresSafeArea())
        .navigationTitle("Open Source Licenses")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func licenseEntry(name: String, purpose: String, license: String, url: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(name)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(EditorPalette.foreground)
            Text(purpose)
                .font(.system(size: 12))
                .foregroundStyle(EditorPalette.muted)
            Text(license)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(EditorPalette.foreground)
            if let destination = URL(string: url) {
                Link("View full license", destination: destination)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(EditorPalette.accent)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(13)
        .background(EditorPalette.surface, in: RoundedRectangle(cornerRadius: 12))
    }
}
