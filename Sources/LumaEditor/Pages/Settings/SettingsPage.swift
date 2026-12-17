import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct SettingsPage: View {
    @ObservedObject var store: ProjectStore
    @AppStorage("luma.language") private var language = "en"
    @AppStorage("luma.theme") private var theme = "Luma Default"
    @AppStorage("luma.customAccentHex") private var customAccentHex = "#00E09C"
    @AppStorage("luma.showTouches") private var showTouches = false
    @AppStorage("luma.defaultRatio") private var defaultRatio = "16:9"
    @AppStorage("luma.defaultCustomWidth") private var defaultCustomWidth = "1080"
    @AppStorage("luma.defaultCustomHeight") private var defaultCustomHeight = "1080"
    @AppStorage("luma.defaultResolution") private var defaultResolution = "1080p"
    @AppStorage("luma.defaultCustomResolutionWidth") private var defaultCustomResolutionWidth = "1080"
    @AppStorage("luma.defaultCustomResolutionHeight") private var defaultCustomResolutionHeight = "1080"
    @AppStorage("luma.defaultFrameRate") private var defaultFrameRate = 30
    @AppStorage("luma.reduceMotion") private var reduceMotion = false
    @AppStorage("luma.disableLiquidGlass") private var disableLiquidGlass = false
    @AppStorage("luma.uiStyleOverride") private var uiStyleOverride = "System"
    @State private var showAbout = false
    @State private var showClearCache = false
    @State private var showDeviceInfo = false
    @State private var showStressResult = false
    @State private var stressRunning = false
    @State private var stressSummary = "No test has been run."
    @State private var showStorageInfo = false
    @State private var showBackupShareSheet = false
    @State private var showRestoreImporter = false
    @State private var backupFileURL: URL?
    @State private var restoreMessage: String?
    @State private var statusTitle = "Luma"

    private let themes = ["Luma Default", "Light", "Dark", "AMOLED", "Eye Protection", "Custom"]

    private func cleanupBackupFile() {
        guard let backupFileURL else { return }
        try? FileManager.default.removeItem(at: backupFileURL)
        self.backupFileURL = nil
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 19) {
                section("GENERAL") {
                    settingRow("App Language", icon: "globe") {
                        Picker("App Language", selection: $language) {
                            Text("English").tag("en")
                            Text("Español").tag("es")
                            Text("Igbo").tag("ig")
                            Text("Yorùbá").tag("yo")
                            Text("Hausa").tag("ha")
                            Text("हिन्दी").tag("hi")
                            Text("Português").tag("pt")
                            Text("Français").tag("fr")
                            Text("日本語").tag("ja")
                            Text("简体中文").tag("zh-Hans")
                            Text("العربية").tag("ar")
                        }
                        .labelsHidden().tint(EditorPalette.accent)
                    }
                    divider
                    settingRow("Show Touches", icon: "hand.tap") {
                        Toggle("Show Touches", isOn: $showTouches).labelsHidden().tint(EditorPalette.accent)
                    }
                    divider
                    settingRow("Reduce Motion", icon: "figure.walk") {
                        Toggle("Reduce Motion", isOn: $reduceMotion).labelsHidden().tint(EditorPalette.accent)
                    }
                    divider
                    settingRow("App Theme", icon: "circle.lefthalf.filled") {
                        Picker("App Theme", selection: $theme) {
                            ForEach(themes, id: \.self) { Text($0).tag($0) }
                        }
                        .labelsHidden().tint(EditorPalette.accent)
                    }
                    if theme == "Custom" {
                        divider
                        settingRow("Accent Colour", icon: "paintpalette") {
                            ColorPicker("Accent Colour", selection: customAccentBinding, supportsOpacity: false).labelsHidden()
                        }
                        if #available(iOS 26.0, *) {
                            divider
                            settingRow("Disable Liquid Glass", icon: "square.on.square") {
                                Toggle("Disable Liquid Glass", isOn: $disableLiquidGlass).labelsHidden().tint(EditorPalette.accent)
                            }
                            divider
                            settingRow("UI Compatibility", icon: "rectangle.3.group") {
                                Picker("UI Compatibility", selection: $uiStyleOverride) {
                                    Text("System").tag("System")
                                    Text("iOS 16").tag("iOS 16")
                                    Text("iOS 18").tag("iOS 18")
                                }.labelsHidden().tint(EditorPalette.accent)
                            }
                        }
                    }
                }
                section("PROJECT DEFAULTS") {
                    settingRow("Aspect Ratio", icon: "aspectratio") {
                        Picker("Aspect Ratio", selection: $defaultRatio) {
                            ForEach(["16:9", "9:16", "1:1", "4:5", "4:3", "3:2", "Custom"], id: \.self) { Text($0).tag($0) }
                        }.labelsHidden().tint(EditorPalette.accent)
                    }
                    if defaultRatio == "Custom" {
                        divider
                        settingRow("Custom Ratio Width", icon: "arrow.left.and.right") {
                            TextField("Width", text: $defaultCustomWidth).keyboardType(.numberPad).multilineTextAlignment(.trailing).frame(width: 72)
                        }
                        divider
                        settingRow("Custom Ratio Height", icon: "arrow.up.and.down") {
                            TextField("Height", text: $defaultCustomHeight).keyboardType(.numberPad).multilineTextAlignment(.trailing).frame(width: 72)
                        }
                    }
                    divider
                    settingRow("Resolution", icon: "viewfinder") {
                        Picker("Resolution", selection: $defaultResolution) {
                            ForEach(["480p", "720p", "1080p", "2K", "4K", "Custom"], id: \.self) { Text($0).tag($0) }
                        }.labelsHidden().tint(EditorPalette.accent)
                    }
                    if defaultResolution == "Custom" {
                        divider
                        settingRow("Custom Width (px)", icon: "arrow.left.and.right") {
                            TextField("Width", text: $defaultCustomResolutionWidth).keyboardType(.numberPad).multilineTextAlignment(.trailing).frame(width: 72)
                        }
                        divider
                        settingRow("Custom Height (px)", icon: "arrow.up.and.down") {
                            TextField("Height", text: $defaultCustomResolutionHeight).keyboardType(.numberPad).multilineTextAlignment(.trailing).frame(width: 72)
                        }
                    }
                    divider
                    settingRow("Frame Rate", icon: "speedometer") {
                        Picker("Frame Rate", selection: $defaultFrameRate) {
                            ForEach([24, 25, 30, 50, 60, 120], id: \.self) { Text("\($0) FPS").tag($0) }
                        }.labelsHidden().tint(EditorPalette.accent)
                    }
                    divider
                    actionRow("Backup Projects", icon: "icloud.and.arrow.up") {
                        do {
                            let url = FileManager.default.temporaryDirectory
                                .appendingPathComponent("Luma-Projects-Backup-\\(UUID().uuidString)")
                                .appendingPathExtension("json")
                            try store.exportData().write(to: url, options: .atomic)
                            backupFileURL = url
                            showBackupShareSheet = true
                        } catch {
                            statusTitle = "Backup Export"
                            restoreMessage = "Could not export backup: \\(error.localizedDescription)"
                        }
                    }
                    divider
                    actionRow("Restore Projects", icon: "arrow.clockwise.icloud") { showRestoreImporter = true }
                }
                section("PERFORMANCE") {
                    actionRow(stressRunning ? "Running CPU + GPU Test…" : "Stress Test", icon: "waveform.path.ecg") { runStressTest() }
                    divider
                    actionRow("Storage Management", icon: "externaldrive") { showStorageInfo = true }
                    divider
                    actionRow("Clear Cache", icon: "trash") { showClearCache = true }
                    divider
                    actionRow("Device Information", icon: "iphone") { showDeviceInfo = true }
                }
                section("SUPPORT") {
                    actionRow("Open Source Licenses", icon: "doc.text") { open("https://opensource.org/licenses") }
                    divider
                    actionRow("Discord Community", icon: "bubble.left.and.bubble.right") { open("https://discord.com") }
                    divider
                    actionRow("Report a Bug", icon: "ladybug") { open("https://github.com/IamAizen17/Astra-Old-DontUse/issues") }
                    divider
                    actionRow("About Luma", icon: "info.circle") { showAbout = true }
                }
                VStack(spacing: 13) {
                    Text("FOLLOW LUMA").font(.system(size: 10, weight: .bold)).tracking(1.8).foregroundStyle(EditorPalette.muted)
                    HStack(spacing: 24) {
                        linkButton("TikTok", icon: "music.note", url: "https://www.tiktok.com")
                        linkButton("YouTube", icon: "play.rectangle", url: "https://www.youtube.com")
                        linkButton("Privacy Policy", icon: "hand.raised", url: "https://github.com/IamAizen17/Astra-Old-DontUse")
                    }
                    Text("LUMA - VIDEO EDITOR").font(.system(size: 10, weight: .bold)).tracking(1.4).foregroundStyle(EditorPalette.muted)
                    Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "Version 1.0")
                        .font(.system(size: 10)).foregroundStyle(EditorPalette.muted.opacity(0.7))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
            }
            .padding(18)
            .frame(maxWidth: 760)
            .frame(maxWidth: .infinity)
        }
        .confirmationDialog("Clear Luma cache?", isPresented: $showClearCache, titleVisibility: .visible) {
            Button("Clear Cache", role: .destructive) { clearCache() }
            Button("Cancel", role: .cancel) {}
        } message: { Text("Only regenerable preview cache will be removed. Project files are not affected.") }
        .alert("Device Information", isPresented: $showDeviceInfo) {
            Button("Close", role: .cancel) {}
        } message: {
            Text(DeviceDiagnostics.deviceSummary)
        }
        .alert("CPU + GPU Stress Test", isPresented: $showStressResult) {
            Button("Close", role: .cancel) {}
        } message: {
            Text(stressSummary)
        }
        .sheet(isPresented: $showAbout) {
            AboutPage()
                .preferredColorScheme(.dark)
        }
        .alert("Storage Management", isPresented: $showStorageInfo) {
            Button("Close", role: .cancel) {}
        } message: { Text(DeviceDiagnostics.storageSummary) }
        .alert(statusTitle, isPresented: Binding(get: { restoreMessage != nil }, set: { if !$0 { restoreMessage = nil } })) {
            Button("OK", role: .cancel) { restoreMessage = nil }
        } message: { Text(restoreMessage ?? "") }
        .sheet(isPresented: $showBackupShareSheet, onDismiss: cleanupBackupFile) {
            if let backupFileURL {
                LumaShareSheet(items: [backupFileURL])
            }
        }
        .fileImporter(isPresented: $showRestoreImporter, allowedContentTypes: [.json]) { result in
            do {
                let url = try result.get()
                let access = url.startAccessingSecurityScopedResource()
                defer { if access { url.stopAccessingSecurityScopedResource() } }
                let data = try Data(contentsOf: url)
                try store.restore(from: data)
                statusTitle = "Restore Projects"
                restoreMessage = "Project backup restored successfully."
            } catch {
                statusTitle = "Restore Projects"
                restoreMessage = "Could not restore backup: \(error.localizedDescription)"
            }
        }
        .onAppear {
            language = LumaLanguage.normalizedCode(for: language)
        }
    }

    private func runStressTest() {
        guard !stressRunning else { return }
        stressRunning = true
        DispatchQueue.global(qos: .userInitiated).async {
            let result = DeviceDiagnostics.runStressTest()
            DispatchQueue.main.async {
                stressSummary = result
                stressRunning = false
                showStressResult = true
            }
        }
    }

    private func clearCache() {
        guard let cache = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first else { return }
        do {
            let contents = try FileManager.default.contentsOfDirectory(at: cache, includingPropertiesForKeys: nil)
            for url in contents { try FileManager.default.removeItem(at: url) }
            statusTitle = "Clear Cache"
            restoreMessage = "Cache cleared."
        } catch {
            statusTitle = "Clear Cache"
            restoreMessage = "Could not clear cache: \(error.localizedDescription)"
        }
    }

    private var customAccentBinding: Binding<Color> {
        Binding(get: { Color(hex: customAccentHex) }, set: { customAccentHex = $0.toHex() })
    }

    private var divider: some View { EditorPalette.line.frame(height: 1) }

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.system(size: 10, weight: .bold)).tracking(1.7).foregroundStyle(EditorPalette.muted)
            VStack(spacing: 0, content: content)
                .padding(.horizontal, 13)
                .modifier(LumaGlassSurface(radius: 14))
        }
    }

    private func settingRow<Control: View>(_ title: String, icon: String, @ViewBuilder control: () -> Control) -> some View {
        HStack(spacing: 11) {
            Image(systemName: icon).foregroundStyle(EditorPalette.accent).frame(width: 22)
            Text(title).font(.system(size: 13, weight: .medium)).foregroundStyle(EditorPalette.foreground)
            Spacer(minLength: 6)
            control().font(.system(size: 12))
        }
        .frame(minHeight: 49)
    }

    private func actionRow(_ title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 11) {
                Image(systemName: icon).foregroundStyle(EditorPalette.accent).frame(width: 22)
                Text(title).font(.system(size: 13, weight: .medium)).foregroundStyle(EditorPalette.foreground)
                Spacer()
                Image(systemName: "chevron.right").font(.system(size: 10, weight: .semibold)).foregroundStyle(EditorPalette.muted)
            }
            .frame(minHeight: 49)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func linkButton(_ title: String, icon: String, url: String) -> some View {
        Button { open(url) } label: {
            VStack(spacing: 6) {
                Image(systemName: icon).font(.system(size: 17))
                Text(title).font(.system(size: 10, weight: .medium))
            }
            .foregroundStyle(EditorPalette.accent)
        }
        .buttonStyle(.plain)
    }

    private func open(_ value: String) {
        guard let url = URL(string: value) else { return }
        UIApplication.shared.open(url)
    }
}

struct LumaProjectDocument: FileDocument {
    static var readableContentTypes: [UTType] { [UTType(filenameExtension: "lumapjf") ?? .json, .json] }
    var data: Data

    init(data: Data) { self.data = data }
    init(configuration: ReadConfiguration) throws {
        data = configuration.file.regularFileContents ?? Data()
    }
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        return FileWrapper(regularFileWithContents: data)
    }
}

enum ProjectBackup {
    static func makeBackup() -> Data {
        (try? JSONEncoder.pretty.encode(UserDefaults.standard.data(forKey: "luma.projects.v2").flatMap { try? JSONDecoder.pretty.decode([LumaProject].self, from: $0) } ?? [])) ?? Data("[]".utf8)
    }

    static func restore(_ data: Data) throws {
        let projects = try JSONDecoder.pretty.decode([LumaProject].self, from: data)
        UserDefaults.standard.set(try JSONEncoder.pretty.encode(projects), forKey: "luma.projects.v2")
    }
}


extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        let value = UInt64(cleaned, radix: 16) ?? 0x00E09C
        let red = Double((value >> 16) & 0xFF) / 255
        let green = Double((value >> 8) & 0xFF) / 255
        let blue = Double(value & 0xFF) / 255
        self.init(red: red, green: green, blue: blue)
    }

    func toHex() -> String {
        let components = UIColor(self).cgColor.components ?? [0, 0, 0, 1]
        let red = Int((components.indices.contains(0) ? components[0] : 0) * 255)
        let green = Int((components.indices.contains(1) ? components[1] : 0) * 255)
        let blue = Int((components.indices.contains(2) ? components[2] : 0) * 255)
        return String(format: "#%02X%02X%02X", red, green, blue)
    }
}
