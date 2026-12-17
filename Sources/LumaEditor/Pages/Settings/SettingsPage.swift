import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct SettingsPage: View {
    @ObservedObject var store: ProjectStore
    @EnvironmentObject private var toastCenter: LumaToastCenter
    @AppStorage("luma.language") private var language = "en"
    @AppStorage("luma.theme") private var theme = "Luma Default"
    @AppStorage("luma.customAccentHex") private var customAccentHex = "#00E09C"
    @AppStorage("luma.showTouches") private var showTouches = false
    @AppStorage("luma.defaultRatio") private var defaultRatio = "16:9"
    @AppStorage("luma.defaultCustomWidth") private var defaultCustomWidth = "1920"
    @AppStorage("luma.defaultCustomHeight") private var defaultCustomHeight = "1080"
    @AppStorage("luma.defaultResolution") private var defaultResolution = "1080p"
    @AppStorage("luma.defaultCustomResolutionWidth") private var defaultCustomResolutionWidth = "1080"
    @AppStorage("luma.defaultCustomResolutionHeight") private var defaultCustomResolutionHeight = "1080"
    @AppStorage("luma.defaultFrameRate") private var defaultFrameRate = 30
    @AppStorage("luma.defaultCustomFrameRate") private var defaultCustomFrameRate = "30"
    @AppStorage("luma.reduceMotion") private var reduceMotion = false
    @AppStorage("luma.uiStyleOverride") private var uiStyleOverride = "System"
    @State private var showBackupShareSheet = false
    @State private var showRestoreImporter = false
    @State private var showBackupPasswordPrompt = false
    @State private var pendingBackupPassword: String?
    @State private var showRestorePasswordPrompt = false
    @State private var pendingRestoreData: Data?
    @State private var backupFileURL: URL?

    private let themes = ["Luma Default", "Light", "Dark", "AMOLED", "Eye Protection", "Custom"]

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0.1.0"
    }

    private var appBuild: String {
        let value = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "7"
        return String(format: "%04d", Int(value) ?? 0)
    }

    private func cleanupBackupFile() {
        guard let backupFileURL else { return }
        try? FileManager.default.removeItem(at: backupFileURL)
        self.backupFileURL = nil
    }

    var body: some View {
        NavigationStack {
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
                            .labelsHidden()
                            .tint(EditorPalette.accent)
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
                            .labelsHidden()
                            .tint(EditorPalette.accent)
                        }
                        if theme == "Custom" {
                            divider
                            settingRow("Accent Colour", icon: "paintpalette") {
                                ColorPicker("Accent Colour", selection: customAccentBinding, supportsOpacity: false).labelsHidden()
                            }
                        }
                        if #available(iOS 26.0, *) {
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
                                Text("Custom").tag(0)
                            }.labelsHidden().tint(EditorPalette.accent)
                        }
                        if defaultFrameRate == 0 {
                            divider
                            settingRow("Custom Frame Rate (FPS)", icon: "number") {
                                TextField("1–240", text: $defaultCustomFrameRate)
                                    .keyboardType(.numberPad)
                                    .multilineTextAlignment(.trailing)
                                    .frame(width: 72)
                            }
                        }
                        divider
                        actionRow("Backup Projects", icon: "icloud.and.arrow.up") {
                            showBackupPasswordPrompt = true
                        }
                        divider
                        actionRow("Restore Projects", icon: "arrow.clockwise.icloud") {
                            showRestoreImporter = true
                        }
                    }

                    section("PERFORMANCE") {
                        navigationRow("Stress Test", icon: "waveform.path.ecg", destination: StressTestPage())
                        divider
                        navigationRow("Storage Management", icon: "externaldrive", destination: StorageManagementPage())
                        divider
                        navigationRow("Device Information", icon: "iphone", destination: DeviceInformationPage())
                    }

                    section("SUPPORT") {
                        navigationRow("Open Source Licenses", icon: "doc.text", destination: OpenSourceLicensesPage())
                        divider
                        actionRow("Discord Community", icon: "bubble.left.and.bubble.right") { open("https://discord.com") }
                        divider
                        actionRow("Report a Bug", icon: "ladybug") { open("https://github.com/IamAizen17/Astra-Old-DontUse/issues") }
                        divider
                        navigationRow("About Luma", icon: "info.circle", destination: AboutPage())
                    }

                    VStack(spacing: 13) {
                        Text("FOLLOW LUMA").font(.system(size: 10, weight: .bold)).tracking(1.8).foregroundStyle(EditorPalette.muted)
                        HStack(spacing: 24) {
                            linkButton("TikTok", icon: "music.note", url: "https://www.tiktok.com")
                            linkButton("YouTube", icon: "play.rectangle", url: "https://www.youtube.com")
                            linkButton("Privacy Policy", icon: "hand.raised", url: "https://github.com/IamAizen17/Astra-Old-DontUse")
                        }
                        Text("LUMA - VIDEO EDITOR").font(.system(size: 10, weight: .bold)).tracking(1.4).foregroundStyle(EditorPalette.muted)
                        Text("Version \(appVersion) · Build \(appBuild)")
                            .font(.system(size: 10)).foregroundStyle(EditorPalette.muted.opacity(0.7))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                }
                .padding(18)
                .frame(maxWidth: 760)
                .frame(maxWidth: .infinity)
            }
            .background(EditorPalette.background.ignoresSafeArea())
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.hidden, for: .navigationBar)
        }
        .sheet(isPresented: $showBackupShareSheet, onDismiss: cleanupBackupFile) {
            LumaShareSheet(items: backupFileURL.map { [$0] } ?? [])
        }
        .sheet(isPresented: $showBackupPasswordPrompt, onDismiss: {
            guard let password = pendingBackupPassword else { return }
            pendingBackupPassword = nil
            makeEncryptedBackup(password: password)
        }) {
            ProjectBackupPasswordSheet(
                title: "Encrypt Project Backup",
                message: "Create a password-protected backup. You will need this password to restore it on any device.",
                requiresConfirmation: true,
                onConfirm: { pendingBackupPassword = $0 }
            )
        }
        .sheet(isPresented: $showRestorePasswordPrompt) {
            ProjectBackupPasswordSheet(
                title: "Unlock Project Backup",
                message: "Enter the password used when this backup was created.",
                requiresConfirmation: false,
                onConfirm: restoreEncryptedBackup
            )
        }
        .fileImporter(
            isPresented: $showRestoreImporter,
            allowedContentTypes: [UTType(filenameExtension: "lumabackup") ?? .data, .json]
        ) { result in
            do {
                let url = try result.get()
                let access = url.startAccessingSecurityScopedResource()
                defer { if access { url.stopAccessingSecurityScopedResource() } }
                let data = try Data(contentsOf: url)
                if ProjectBackupCodec.isEncrypted(data) {
                    pendingRestoreData = data
                    showRestorePasswordPrompt = true
                } else {
                    try store.restore(from: data)
                    toastCenter.show("Legacy project backup restored successfully.", kind: .success)
                }
            } catch {
                toastCenter.show("Could not restore backup: \(error.localizedDescription)", kind: .error)
            }
        }
        .onAppear {
            language = LumaLanguage.normalizedCode(for: language)
            if defaultRatio == "Custom" && defaultResolution == "Custom" {
                defaultResolution = "1080p"
            }
        }
        .onChange(of: defaultRatio) { value in
            if value == "Custom" && defaultResolution == "Custom" {
                defaultResolution = "1080p"
            }
        }
        .onChange(of: defaultResolution) { value in
            if value == "Custom" && defaultRatio == "Custom" {
                defaultRatio = "16:9"
            }
        }
    }

    private func makeEncryptedBackup(password: String) {
        do {
            let projectData = try store.exportData()
            let encrypted = try ProjectBackupCodec.encode(projectData, password: password)
            let url = FileManager.default.temporaryDirectory
                .appendingPathComponent("Luma-Projects-Backup-\(UUID().uuidString)")
                .appendingPathExtension("lumabackup")
            try encrypted.write(to: url, options: .atomic)
            backupFileURL = url
            showBackupShareSheet = true
        } catch {
            toastCenter.show("Could not export backup: \(error.localizedDescription)", kind: .error)
        }
    }

    private func restoreEncryptedBackup(password: String) {
        guard let pendingRestoreData else { return }
        do {
            let decoded = try ProjectBackupCodec.decode(pendingRestoreData, password: password)
            try store.restore(from: decoded)
            self.pendingRestoreData = nil
            toastCenter.show("Project backup restored successfully.", kind: .success)
        } catch {
            toastCenter.show("Could not restore backup: \(error.localizedDescription)", kind: .error)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                showRestorePasswordPrompt = true
            }
        }
    }

    private var customAccentBinding: Binding<Color> {
        Binding(get: { Color(hex: customAccentHex) }, set: { customAccentHex = $0.toHex() })
    }

    private var divider: some View { EditorPalette.line.frame(height: 1) }

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(LocalizedStringKey(title)).font(.system(size: 10, weight: .bold)).tracking(1.7).foregroundStyle(EditorPalette.muted)
            VStack(spacing: 0, content: content)
                .padding(.horizontal, 13)
                .modifier(LumaGlassSurface(radius: 14))
        }
    }

    private func settingRow<Control: View>(_ title: String, icon: String, @ViewBuilder control: () -> Control) -> some View {
        HStack(spacing: 11) {
            Image(systemName: icon).foregroundStyle(EditorPalette.accent).frame(width: 22)
            VStack(alignment: .leading, spacing: 3) {
                Text(LocalizedStringKey(title)).font(.system(size: 13, weight: .medium)).foregroundStyle(EditorPalette.foreground)
                if let detail = settingDescription(for: title) {
                    Text(LocalizedStringKey(detail))
                        .font(.system(size: 10))
                        .foregroundStyle(EditorPalette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 6)
            control().font(.system(size: 12))
        }
        .frame(minHeight: 54)
    }

    private func actionRow(_ title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            rowLabel(title, icon: icon)
        }
        .buttonStyle(.plain)
    }

    private func navigationRow<Destination: View>(_ title: String, icon: String, destination: Destination) -> some View {
        NavigationLink(destination: destination.toolbar(.visible, for: .navigationBar)) {
            rowLabel(title, icon: icon)
        }
        .buttonStyle(.plain)
    }

    private func rowLabel(_ title: String, icon: String) -> some View {
        HStack(spacing: 11) {
            Image(systemName: icon).foregroundStyle(EditorPalette.accent).frame(width: 22)
            VStack(alignment: .leading, spacing: 3) {
                Text(LocalizedStringKey(title)).font(.system(size: 13, weight: .medium)).foregroundStyle(EditorPalette.foreground)
                if let detail = settingDescription(for: title) {
                    Text(LocalizedStringKey(detail))
                        .font(.system(size: 10))
                        .foregroundStyle(EditorPalette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer()
            Image(systemName: "chevron.right").font(.system(size: 10, weight: .semibold)).foregroundStyle(EditorPalette.muted)
        }
        .padding(.vertical, 8)
        .contentShape(Rectangle())
    }

    private func settingDescription(for title: String) -> String? {
        switch title {
        case "App Language": return "Choose the language used throughout Luma."
        case "Show Touches": return "Display touch points and multitouch movement while using the app."
        case "Reduce Motion": return "Limit decorative animations and transitions."
        case "App Theme": return "Choose the colour palette used across the interface."
        case "Accent Colour": return "Set the highlight colour for the Custom theme."
        case "UI Compatibility": return "Choose the visual material style used by supported iOS versions."
        case "Aspect Ratio": return "Set the default shape of new compositions."
        case "Custom Ratio Width": return "Set the width used to calculate the custom aspect ratio."
        case "Custom Ratio Height": return "Set the height used to calculate the custom aspect ratio."
        case "Custom Width (px)": return "Set the custom composition width in pixels."
        case "Custom Height (px)": return "Set the custom composition height in pixels."
        case "Resolution": return "Set the default pixel dimensions of new compositions."
        case "Frame Rate": return "Set the default playback and export frame rate."
        case "Custom Frame Rate (FPS)": return "Enter a frame rate from 1 to 240 frames per second."
        case "Backup Projects": return "Create an encrypted backup that can be restored later."
        case "Restore Projects": return "Decode and restore a Luma backup from Files."
        case "Stress Test": return "Measure a short CPU and GPU workload on this device."
        case "Storage Management": return "Review Luma storage use and clear regenerable files."
        case "Device Information": return "View device, performance, battery, and storage details."
        case "Open Source Licenses": return "Review open-source components and their licence terms."
        case "Discord Community": return "Open the Luma community server."
        case "Report a Bug": return "Open the issue tracker to report a problem."
        case "About Luma": return "View app information, version, build, and update notes."
        default: return nil
        }
    }

    private func linkButton(_ title: String, icon: String, url: String) -> some View {
        Button { open(url) } label: {
            VStack(spacing: 6) {
                Image(systemName: icon).font(.system(size: 17))
                Text(LocalizedStringKey(title)).font(.system(size: 10, weight: .medium))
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
