import SwiftUI
import UniformTypeIdentifiers
import UIKit
import UniformTypeIdentifiers

enum LumaPage: String, CaseIterable {
    case home = "Home"
    case projects = "Projects"
    case ai = "AI"
    case settings = "Settings"

    var title: LocalizedStringKey {
        switch self {
        case .home: return LocalizedStringKey("LUMA - HOME")
        case .projects: return LocalizedStringKey("LUMA - PROJECTS")
        case .ai: return LocalizedStringKey("LUMA - AI")
        case .settings: return LocalizedStringKey("LUMA - SETTINGS")
        }
    }

    var symbol: String {
        switch self {
        case .home: return "house.fill"
        case .projects: return "square.stack.3d.up.fill"
        case .ai: return "sparkles"
        case .settings: return "slider.horizontal.3"
        }
    }
}

struct AppShellView: View {
    @StateObject private var projectStore = ProjectStore()
    @StateObject private var toastCenter = LumaToastCenter()
    @AppStorage("luma.theme") private var theme = "Luma Default"
    @AppStorage("luma.language") private var language = "en"
    @State private var selectedPage: LumaPage = .home
    @State private var pageTransitionEdge: Edge = .trailing
    @State private var isComposerPresented = false
    @State private var activeProject: LumaProject?
    @State private var isEditorPresented = false
    @State private var showImporter = false
    @State private var showShareSheet = false
    @State private var exportedFileURL: URL?
    @State private var exportDirectoryURL: URL?
    @State private var pendingExportIDs = Set<UUID>()
    @State private var showExportCreditsSheet = false
    @State private var showShellAlert = false
    @State private var selectedProjectIDs = Set<UUID>()
    @State private var isProjectMultiSelect = false
    @AppStorage("luma.showTouches") private var showTouches = false
    @AppStorage("luma.reduceMotion") private var reduceMotion = false
    @Environment(\.accessibilityReduceMotion) private var systemReduceMotion

    var body: some View {
        rootContent
    }

    private var rootContent: some View {
        let editorPresented = isEditorPresented
        let editorProjectName = activeProject?.name ?? "New Project"
        return attachRootPresentations(
            to: GeometryReader { geometry in
                ZStack {
                    shell(isLandscape: geometry.size.width > geometry.size.height)
                    if editorPresented {
                        EditorWorkspaceView(
                            projectID: activeProject?.id ?? UUID(),
                            projectName: editorProjectName,
                            aspectRatio: activeProject?.aspectRatio ?? "16:9",
                            resolution: activeProject?.resolution ?? "1080p",
                            frameRate: activeProject?.frameRate ?? 30,
                            onCompositionChange: { ratio, resolution, frameRate in
                                guard var project = activeProject else { return }
                                project.aspectRatio = ratio
                                project.resolution = resolution
                                project.frameRate = frameRate
                                projectStore.update(project)
                                activeProject = project
                                persistCompositionDefaults(ratio: ratio, resolution: resolution, frameRate: frameRate)
                            },
                            onClose: {
                                isEditorPresented = false
                                activeProject = nil
                            },
                            onRename: { name in
                                guard var project = activeProject, project.name != name else { return }
                                project.name = name
                                projectStore.update(project)
                                activeProject = project
                            }
                        )
                        .zIndex(1)
                    }
                }
            }
        )
        .environmentObject(toastCenter)
        .environment(\.locale, Locale(identifier: LumaLanguage.localeIdentifier(for: language)))
        .environment(\.layoutDirection, language == "ar" ? .rightToLeft : .leftToRight)
        .overlay(alignment: .top) {
            if let toast = toastCenter.toast {
                LumaToastView(toast: toast) { toastCenter.dismiss(toast.id) }.zIndex(20)
            }
        }
        .animation(.spring(response: 0.32, dampingFraction: 0.86), value: toastCenter.toast?.id)
        .onChange(of: selectedPage) { _ in toastCenter.dismiss() }
    }

    private func attachRootPresentations<Content: View>(to content: Content) -> some View {
        content
            .sheet(isPresented: $showImporter) {
                LumaProjectImportPicker { url in
                    showImporter = false
                    importProject(.success(url))
                }
                .ignoresSafeArea()
            }
            .sheet(isPresented: $showShareSheet) {
                LumaShareSheet(items: shareSheetItems)
                    .onDisappear(perform: cleanupExportFile)
            }
            .sheet(isPresented: $isComposerPresented) {
                CompositionSheet(onCreate: createProject)
            }
            .sheet(isPresented: $showExportCreditsSheet) {
                ProjectCreditsExportSheet(initialCredits: selectedExportCredits) { credits in
                    for var project in projectStore.projects where pendingExportIDs.contains(project.id) {
                        project.credits = credits
                        projectStore.update(project)
                    }
                    showExportCreditsSheet = false
                    writeProjectExport(ids: pendingExportIDs)
                }
            }
    }

    private func shell(isLandscape: Bool) -> some View {
        shellContent.overlay(alignment: isLandscape ? .leading : .bottom) {
            projectDock(isLandscape: isLandscape)
                .padding(isLandscape ? .leading : .bottom, 12)
                .padding(isLandscape ? .vertical : .horizontal, 10)
        }
    }

    private var shellContent: some View {
        ZStack {
            EditorPalette.background.ignoresSafeArea()
            VStack(spacing: 0) {
                pageHeader
                ZStack {
                    switch selectedPage {
                    case .home:
                        HomePage(
                            projects: Array(projectStore.projects.sorted { $0.updatedAt > $1.updatedAt }.prefix(3)),
                            onOpenProject: openProject,
                            onViewAll: { navigate(to: .projects) },
                            onCreateProject: { isComposerPresented = true }
                        )
                    case .projects:
                        ProjectsPage(
                            store: projectStore,
                            onOpen: openProject,
                            onImport: { showImporter = true },
                            onExport: exportProjects,
                            onSelectionChanged: { ids, active in
                                selectedProjectIDs = ids
                                isProjectMultiSelect = active
                            }
                        )
                    case .ai:
                        AIComingSoonPage()
                    case .settings:
                        SettingsPage(store: projectStore)
                    }
                }
                .id(selectedPage)
                .transition((reduceMotion || systemReduceMotion) ? .identity : .asymmetric(
                    insertion: .move(edge: pageTransitionEdge).combined(with: .opacity),
                    removal: .move(edge: pageTransitionEdge == .trailing ? .leading : .trailing).combined(with: .opacity)
                ))
                .animation(
                    (reduceMotion || systemReduceMotion) ? nil : .easeInOut(duration: 0.22),
                    value: selectedPage
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .overlay(alignment: .topLeading) {
            if showTouches {
                TouchCaptureOverlay()
                    .frame(width: 1, height: 1)
                    .allowsHitTesting(false)
            }
        }
        .preferredColorScheme(theme == "Light" ? .light : .dark)
    }

    private func projectDock(isLandscape: Bool) -> LumaDock {
        LumaDock(
            selectedPage: $selectedPage,
            onNavigate: navigate,
            onCreate: { isComposerPresented = true },
            selectedCount: selectedProjectIDs.count,
            isSelecting: isProjectMultiSelect,
            onExport: { exportProjects(selectedProjectIDs) },
            onDuplicate: duplicateSelectedProjects,
            onDelete: presentDeleteConfirmation,
            isLandscape: isLandscape
        )
    }

    private func duplicateSelectedProjects() {
        let selectedProjects = projectStore.projects.filter { selectedProjectIDs.contains($0.id) }
        for project in selectedProjects {
            do {
                _ = try projectStore.duplicate(project)
            } catch {
                presentError("Could not duplicate \(project.name): \(error.localizedDescription)")
                return
            }
        }
    }

    private func createProject(name: String, ratio: String, resolution: String, frameRate: Int, credits: ProjectCredits) {
        persistCompositionDefaults(ratio: ratio, resolution: resolution, frameRate: frameRate)
        let project = projectStore.create(
            name: name,
            aspectRatio: ratio,
            resolution: resolution,
            frameRate: frameRate,
            credits: credits
        )
        isComposerPresented = false
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            activeProject = project
            isEditorPresented = true
            toastCenter.show("Composition created.", kind: .success)
        }
    }

    private func importProject(_ result: Result<URL, Error>) {
        do {
            let url = try result.get()
            let hasSecurityScope = url.startAccessingSecurityScopedResource()
            defer {
                if hasSecurityScope { url.stopAccessingSecurityScopedResource() }
            }
            var isDirectory: ObjCBool = false
            FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory)
            if isDirectory.boolValue && url.pathExtension.lowercased() == "lumapjf" {
                let packageStore = LumaProjectPackageStore()
                var imported = try packageStore.open(from: url)
                if projectStore.projects.contains(where: { $0.id == imported.id }) {
                    imported.id = UUID()
                }
                let mediaFiles = Dictionary(uniqueKeysWithValues: imported.assets.map {
                    ($0.id, url.appendingPathComponent($0.relativePath))
                })
                let documents = try FileManager.default.url(
                    for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: true
                )
                let folder = documents.appendingPathComponent("Luma Projects", isDirectory: true)
                try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
                let baseName = LumaProjectFileNaming.baseName(for: imported.name)
                var destination = folder.appendingPathComponent(LumaProjectFileNaming.fileName(for: imported.name), isDirectory: true)
                if FileManager.default.fileExists(atPath: destination.path) {
                    destination = folder.appendingPathComponent("\(baseName)-\(UUID().uuidString.prefix(8)).lumapjf", isDirectory: true)
                }
                let saved = try packageStore.save(imported, mediaFiles: mediaFiles, to: destination)
                guard let composition = saved.compositions.first(where: { $0.id == saved.defaultCompositionID }) ?? saved.compositions.first else {
                    throw ProjectPackageError.missingPackageDocument
                }
                let settings = composition.settings
                let metadata = LumaProject(
                    id: saved.id,
                    name: saved.name,
                    aspectRatio: "\(settings.width):\(settings.height)",
                    resolution: Self.resolutionLabel(for: settings.height),
                    frameRate: Int(settings.frameRate.framesPerSecond.rounded())
                )
                projectStore.insertImported(metadata)
            } else {
                let data = try Data(contentsOf: url)
                let imported = try JSONDecoder.pretty.decode([LumaProject].self, from: data)
                projectStore.replace(with: imported)
            }
            navigate(to: .projects)
            toastCenter.show("Project imported successfully.", kind: .success)
        } catch {
            presentError(error.localizedDescription)
        }
    }

    private static func resolutionLabel(for height: Int) -> String {
        switch height {
        case 0..<600: return "480p"
        case 600..<900: return "720p"
        case 900..<1300: return "1080p"
        case 1300..<1900: return "2K"
        default: return "4K"
        }
    }

    private var pageHeader: some View {
        ZStack {
            Text(selectedPage.title)
                .font(.system(size: 17, weight: .heavy, design: .rounded))
                .tracking(2.1)
                .foregroundStyle(EditorPalette.foreground)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            HStack {
                LumaBrandMark(size: 28)
                    .accessibilityHidden(true)
                Spacer()
                if selectedPage == .projects {
                    Menu {
                        Button { showImporter = true } label: {
                            Label("Luma Project File (.lumapjf)", systemImage: "doc.zipper")
                        }
                        Button {} label: {
                            Label("After Effects Project (.aep) · Coming Soon", systemImage: "clock")
                        }
                        .disabled(true)
                    } label: {
                        Image(systemName: "square.and.arrow.down")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(EditorPalette.accent)
                            .frame(width: 44, height: 44)
                    }
                    .accessibilityLabel("Import Luma project files")
                } else { Color.clear.frame(width: 44, height: 44) }
            }
        }
        .frame(height: 54)
        .padding(.horizontal, 16)
        .background(EditorPalette.background)
        .overlay(alignment: .bottom) { EditorPalette.line.frame(height: 1) }
        .confirmationDialog("Delete selected projects?", isPresented: $showShellAlert, titleVisibility: .visible) {
            Button("Delete Permanently", role: .destructive) {
                projectStore.delete(ids: selectedProjectIDs)
                selectedProjectIDs = []
                isProjectMultiSelect = false
                toastCenter.show("Selected projects deleted.", kind: .success)
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This permanently deletes the selected project metadata. This action cannot be undone.")
        }
    }

    private func navigate(to page: LumaPage) {
        guard page != selectedPage else { return }
        let order: [LumaPage] = [.home, .projects, .ai, .settings]
        let currentIndex = order.firstIndex(of: selectedPage) ?? 0
        let nextIndex = order.firstIndex(of: page) ?? currentIndex
        let edge: Edge = nextIndex >= currentIndex ? .trailing : .leading
        withAnimation((reduceMotion || systemReduceMotion) ? nil : .easeInOut(duration: 0.22)) {
            pageTransitionEdge = edge
            selectedPage = page
        }
    }

    private func openProject(_ project: LumaProject) {
        activeProject = project
        isEditorPresented = true
    }

    private var selectedExportCredits: ProjectCredits {
        projectStore.projects.first(where: { pendingExportIDs.contains($0.id) })?.credits ?? ProjectCredits()
    }

    private func exportProjects(_ ids: Set<UUID>) {
        guard !ids.isEmpty else { return }
        pendingExportIDs = ids
        showExportCreditsSheet = true
    }

    private func writeProjectExport(ids: Set<UUID>) {
        do {
            let selected = projectStore.projects.filter { ids.contains($0.id) }
            guard !selected.isEmpty else { return }
            let packageStore = LumaProjectPackageStore()
            let exportDirectory = FileManager.default.temporaryDirectory
                .appendingPathComponent("LumaExport-\(UUID().uuidString)", isDirectory: true)
            exportDirectoryURL = exportDirectory
            try FileManager.default.createDirectory(at: exportDirectory, withIntermediateDirectories: true)

            var exportedPackages: [URL] = []
            for metadata in selected {
                let saved = try packageStore.loadSavedProject(for: metadata.id)
                var project: LumaProjectModel
                var mediaFiles: [UUID: URL] = [:]
                if let saved {
                    project = saved.project
                    mediaFiles = Dictionary(uniqueKeysWithValues: saved.project.assets.map {
                        ($0.id, saved.url.appendingPathComponent($0.relativePath))
                    })
                    project.name = metadata.name
                } else {
                    let dimensions = Self.compositionDimensions(
                        resolution: metadata.resolution,
                        aspectRatio: metadata.aspectRatio
                    )
                    let rate = try RationalFrameRate(Int32(min(max(metadata.frameRate, 1), 240)))
                    let settings = CompositionSettings(
                        width: dimensions.width,
                        height: dimensions.height,
                        frameRate: rate,
                        durationFrames: Int64(min(max(metadata.frameRate, 1), 240) * 30)
                    )
                    project = try LumaProjectFactory.create(name: metadata.name, settings: settings)
                    project.id = metadata.id
                }
                let destination = exportDirectory.appendingPathComponent(
                    LumaProjectFileNaming.fileName(for: metadata.name), isDirectory: true
                )
                let savedExport = try packageStore.save(project, mediaFiles: mediaFiles, to: destination)
                guard savedExport.id == metadata.id else { throw ProjectPackageError.invalidManifest }
                exportedPackages.append(destination)
            }
            exportedFileURL = selected.count == 1 ? exportedPackages[0] : exportDirectory
            showShareSheet = true
        } catch {
            if let exportDirectoryURL {
                try? FileManager.default.removeItem(at: exportDirectoryURL)
            }
            exportDirectoryURL = nil
            exportedFileURL = nil
            presentError(error.localizedDescription)
        }
    }

    private static func compositionDimensions(resolution: String, aspectRatio: String) -> (width: Int, height: Int) {
        let height: Int
        switch resolution {
        case "480p": height = 480
        case "720p": height = 720
        case "2K": height = 1440
        case "4K": height = 2160
        default: height = 1080
        }
        let parts = aspectRatio.split(separator: ":").compactMap { Int($0) }
        let ratio = parts.count == 2 && parts.allSatisfy({ $0 > 0 }) ? Double(parts[0]) / Double(parts[1]) : 16.0 / 9.0
        return (min(max(Int((Double(height) * ratio).rounded()), 1), 16_384), height)
    }

    private var shareSheetItems: [Any] {
        guard let exportedFileURL else { return [] }
        return [exportedFileURL]
    }

    private func cleanupExportFile() {
        if let exportDirectoryURL {
            try? FileManager.default.removeItem(at: exportDirectoryURL)
        }
        exportedFileURL = nil
        exportDirectoryURL = nil
    }

    private func presentError(_ message: String) {
        toastCenter.show(message, kind: .error)
    }

    private func presentDeleteConfirmation() {
        showShellAlert = true
    }

    private func persistCompositionDefaults(ratio: String, resolution: String, frameRate: Int) {
        let standardRatios = ["16:9", "9:16", "1:1", "4:5", "4:3", "3:2"]
        let ratioParts = ratio.split(separator: ":")
        if standardRatios.contains(ratio) {
            UserDefaults.standard.set(ratio, forKey: "luma.defaultRatio")
        } else if ratioParts.count == 2,
                  let width = Int(ratioParts[0]), let height = Int(ratioParts[1]),
                  width > 0, height > 0, width <= 16384, height <= 16384 {
            UserDefaults.standard.set("Custom", forKey: "luma.defaultRatio")
            UserDefaults.standard.set(String(width), forKey: "luma.defaultCustomWidth")
            UserDefaults.standard.set(String(height), forKey: "luma.defaultCustomHeight")
        }

        let standardResolutions = ["480p", "720p", "1080p", "2K", "4K"]
        UserDefaults.standard.set(standardResolutions.contains(resolution) ? resolution : "1080p", forKey: "luma.defaultResolution")
        if [24, 25, 30, 50, 60, 120].contains(frameRate) {
            UserDefaults.standard.set(frameRate, forKey: "luma.defaultFrameRate")
        } else {
            UserDefaults.standard.set(0, forKey: "luma.defaultFrameRate")
            UserDefaults.standard.set(String(frameRate), forKey: "luma.defaultCustomFrameRate")
        }
    }
}

private struct ProjectCreditsExportSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var includeCredits: Bool
    @State private var creatorName: String
    @State private var socialLink: String
    let onExport: (ProjectCredits) -> Void

    init(initialCredits: ProjectCredits, onExport: @escaping (ProjectCredits) -> Void) {
        _includeCredits = State(initialValue: initialCredits.watermarkEnabled || initialCredits.hasContent)
        _creatorName = State(initialValue: initialCredits.creatorName)
        _socialLink = State(initialValue: initialCredits.socialLink)
        self.onExport = onExport
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 13) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("PROJECT FILE CREDITS")
                        .font(.system(size: 10, weight: .bold))
                        .tracking(1.4)
                        .foregroundStyle(EditorPalette.accent)
                    Text("Add creator watermark")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundStyle(EditorPalette.foreground)
                }
                Spacer()
                Button { dismiss() } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(EditorPalette.muted)
                        .frame(width: 34, height: 34)
                        .background(EditorPalette.surface, in: Circle())
                }
                .accessibilityLabel("Cancel export")
            }
            Toggle("Include credits in project file", isOn: $includeCredits)
                .font(.system(size: 13, weight: .semibold))
                .tint(EditorPalette.accent)
            if includeCredits {
                TextField("Creator name", text: $creatorName)
                    .font(.system(size: 13))
                    .padding(12)
                    .background(EditorPalette.surface, in: RoundedRectangle(cornerRadius: 10))
                    .textInputAutocapitalization(.words)
                TextField("Social media link", text: $socialLink)
                    .font(.system(size: 13))
                    .padding(12)
                    .background(EditorPalette.surface, in: RoundedRectangle(cornerRadius: 10))
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                Text("Credits are saved to the selected project records and carried into duplicated projects. They are project-file metadata, not a watermark rendered onto video frames.")
                    .font(.system(size: 10))
                    .foregroundStyle(EditorPalette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Text("The exported project file will not include creator credits.")
                    .font(.system(size: 11))
                    .foregroundStyle(EditorPalette.muted)
            }
            Button {
                let credits = includeCredits
                    ? ProjectCredits(watermarkEnabled: true, creatorName: creatorName, socialLink: socialLink)
                    : ProjectCredits()
                onExport(credits)
                dismiss()
            } label: {
                Text("Export Project File")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity)
                    .frame(height: 46)
                    .background(EditorPalette.accent, in: RoundedRectangle(cornerRadius: 12))
            }
            .buttonStyle(.plain)
        }
        .padding(20)
        .frame(maxWidth: 440)
        .background(EditorPalette.background)
        .presentationDetents([.height(includeCredits ? 330 : 220), .medium])
        .presentationDragIndicator(.visible)
    }
}

private struct LumaDock: View {
    @Binding var selectedPage: LumaPage
    @AppStorage("luma.theme") private var theme = "Luma Default"
    @AppStorage("luma.reduceMotion") private var reduceMotion = false
    @Environment(\.accessibilityReduceMotion) private var systemReduceMotion
    let onNavigate: (LumaPage) -> Void
    let onCreate: () -> Void
    let selectedCount: Int
    let isSelecting: Bool
    let onExport: () -> Void
    let onDuplicate: () -> Void
    let onDelete: () -> Void
    let isLandscape: Bool

    var body: some View {
        Group {
            if isSelecting {
                Group {
                    if isLandscape {
                        VStack(spacing: 4) {
                            action("Export", icon: "square.and.arrow.up", disabled: selectedCount != 1, onExport)
                            action("Duplicate", icon: "plus.square.on.square", disabled: selectedCount == 0, onDuplicate)
                            action("Delete", icon: "trash", disabled: selectedCount == 0, onDelete)
                        }
                    } else {
                        HStack(spacing: 4) {
                            action("Export", icon: "square.and.arrow.up", disabled: selectedCount != 1, onExport)
                            action("Duplicate", icon: "plus.square.on.square", disabled: selectedCount == 0, onDuplicate)
                            action("Delete", icon: "trash", disabled: selectedCount == 0, onDelete)
                        }
                    }
                }
                .padding(7)
            } else {
                Group {
                    if isLandscape {
                        VStack(spacing: 3) {
                            item("Home", icon: "house.fill", page: .home)
                            item("Project", icon: "square.stack.3d.up.fill", page: .projects)
                            createButton
                            item("AI", icon: "sparkles", page: .ai)
                            item("Settings", icon: "slider.horizontal.3", page: .settings)
                        }
                        .padding(.vertical, 7)
                        .padding(.horizontal, 5)
                    } else {
                        HStack(spacing: 8) {
                            item("Home", icon: "house.fill", page: .home)
                            item("Project", icon: "square.stack.3d.up.fill", page: .projects)
                            createButton
                            item("AI", icon: "sparkles", page: .ai)
                            item("Settings", icon: "slider.horizontal.3", page: .settings)
                        }
                        .padding(.horizontal, 7)
                        .padding(.vertical, 6)
                    }
                }
            }
        }
        .background(theme == "Light" ? AnyShapeStyle(EditorPalette.surface) : AnyShapeStyle(.ultraThinMaterial), in: Capsule())
        .overlay(Capsule().stroke(EditorPalette.line.opacity(0.85), lineWidth: 1))
        .shadow(color: .black.opacity(0.22), radius: 16, y: 6)
    }

    private var createButton: some View {
        Button(action: onCreate) {
            Image(systemName: "plus")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(.black)
                .frame(width: 50, height: 50)
                .background(
                    LinearGradient(
                        colors: [EditorPalette.accent, Color(red: 0.30, green: 0.88, blue: 1.0)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    in: RoundedRectangle(cornerRadius: 16, style: .continuous)
                )
                .shadow(color: EditorPalette.accent.opacity(0.22), radius: 10, y: 3)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Create new composition")
    }

    private func action(_ title: String, icon: String, disabled: Bool, _ perform: @escaping () -> Void) -> some View {
        Button(action: perform) {
            VStack(spacing: 4) {
                Image(systemName: icon).font(.system(size: 17))
                Text(LocalizedStringKey(title)).font(.system(size: 10, weight: .semibold))
            }
            .foregroundStyle(disabled ? EditorPalette.muted.opacity(0.4) : EditorPalette.accent)
            .frame(width: isLandscape ? 58 : 74, height: 48)
            .contentShape(Rectangle())
        }
        .disabled(disabled)
        .buttonStyle(.plain)
    }

    private func item(_ title: String, icon: String, page: LumaPage) -> some View {
        Button {
            onNavigate(page)
        } label: {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: selectedPage == page ? .semibold : .regular))
                    .frame(height: 21)
                Text(LocalizedStringKey(title))
                    .font(.system(size: 9, weight: selectedPage == page ? .semibold : .medium))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            .foregroundStyle(selectedPage == page ? EditorPalette.accent : EditorPalette.muted)
            .frame(width: isLandscape ? 54 : 58, height: 50)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selectedPage == page ? .isSelected : [])
    }
}
private struct ProjectsLandingPage: View {
    let projects: [LumaProject]
    let onOpenProject: (LumaProject) -> Void
    let onCreateProject: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                    Text("Search projects")
                        .foregroundStyle(EditorPalette.muted)
                    Spacer()
                    Image(systemName: "arrow.up.arrow.down")
                        .foregroundStyle(EditorPalette.muted)
                }
                .font(.system(size: 14))
                .padding(14)
                .background(EditorPalette.surface, in: RoundedRectangle(cornerRadius: 13))
                if projects.isEmpty {
                    EmptyProjectsView(onCreateProject: onCreateProject)
                } else {
                    ForEach(projects) { project in
                        Button { onOpenProject(project) } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "film.stack")
                                    .font(.system(size: 19))
                                    .foregroundStyle(EditorPalette.accent)
                                    .frame(width: 42, height: 42)
                                    .background(EditorPalette.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 11))
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(project.name).font(.system(size: 14, weight: .semibold)).foregroundStyle(EditorPalette.foreground)
                                    Text("\(project.aspectRatio)  ·  \(project.resolution)  ·  \(project.frameRate) FPS")
                                        .font(.system(size: 11)).foregroundStyle(EditorPalette.muted)
                                }
                                Spacer()
                                Image(systemName: "chevron.right").foregroundStyle(EditorPalette.muted)
                            }
                            .padding(12)
                            .background(EditorPalette.surface, in: RoundedRectangle(cornerRadius: 14))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(20)
            .frame(maxWidth: 760)
            .frame(maxWidth: .infinity)
        }
    }
}

private struct AIComingSoonPage: View {
    @State private var isOrbiting = false
    @State private var isPulsing = false
    @AppStorage("luma.reduceMotion") private var reduceMotion = false
    @Environment(\.accessibilityReduceMotion) private var systemReduceMotion

    var body: some View {
        GeometryReader { geometry in
            let compact = geometry.size.height < 450
            let diameter = min(210, max(128, geometry.size.height * 0.46))
            VStack(spacing: compact ? 10 : 22) {
                Spacer(minLength: 0)
                ZStack {
                    Circle()
                        .fill(EditorPalette.accent.opacity(0.07))
                        .frame(width: diameter, height: diameter)
                        .scaleEffect(isPulsing ? 1.12 : 0.88)
                    Circle()
                        .stroke(EditorPalette.accent.opacity(0.22), lineWidth: 1)
                        .frame(width: diameter * 0.79, height: diameter * 0.79)
                    Circle()
                        .trim(from: 0.08, to: 0.78)
                        .stroke(EditorPalette.accent, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                        .frame(width: diameter * 0.79, height: diameter * 0.79)
                        .rotationEffect(.degrees(isOrbiting ? 360 : 0))
                    Image(systemName: "sparkles")
                        .font(.system(size: diameter * 0.26, weight: .light))
                        .foregroundStyle(EditorPalette.accent)
                    Image(systemName: "sparkle")
                        .font(.system(size: diameter * 0.095, weight: .medium))
                        .foregroundStyle(EditorPalette.foreground)
                        .offset(x: diameter * 0.39, y: -diameter * 0.25)
                        .rotationEffect(.degrees(isOrbiting ? 360 : 0))
                }
                .animation((reduceMotion || systemReduceMotion) ? nil : .linear(duration: 12).repeatForever(autoreverses: false), value: isOrbiting)
                .animation((reduceMotion || systemReduceMotion) ? nil : .easeInOut(duration: 2.4).repeatForever(autoreverses: true), value: isPulsing)
                Text("A smarter way to create")
                    .font(.system(size: compact ? 19 : 23, weight: .bold, design: .rounded))
                    .foregroundStyle(EditorPalette.foreground)
                Text("LUMA AI IS COMING SOON")
                    .font(.system(size: 10, weight: .bold))
                    .tracking(2.2)
                    .foregroundStyle(EditorPalette.accent)
                Text("Creative tools are being prepared for a future update.")
                    .font(.system(size: compact ? 11 : 13))
                    .foregroundStyle(EditorPalette.muted)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 280)
                Spacer(minLength: 0)
            }
            .padding(compact ? 10 : 24)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .onAppear {
            guard !reduceMotion && !systemReduceMotion else { return }
            isOrbiting = true
            isPulsing = true
        }
        .onChange(of: reduceMotion) { _ in updateMotion() }
        .onChange(of: systemReduceMotion) { _ in updateMotion() }
    }
    private func updateMotion() {
        let shouldAnimate = !reduceMotion && !systemReduceMotion
        isOrbiting = shouldAnimate
        isPulsing = shouldAnimate
    }
}

private struct SettingsLandingPage: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                settingsGroup("GENERAL", rows: [("App Language", "globe"), ("Show Touches", "hand.tap"), ("App Theme", "circle.lefthalf.filled")])
                settingsGroup("PROJECT", rows: [("Default Project Settings", "slider.horizontal.3"), ("Backup Projects", "icloud.and.arrow.up"), ("Restore Projects", "arrow.clockwise")])
                settingsGroup("PERFORMANCE", rows: [("Stress Test", "speedometer"), ("Storage Management", "externaldrive"), ("Clear Cache", "trash"), ("Device Information", "iphone")])
                settingsGroup("SUPPORT", rows: [("Open Source Licenses", "doc.text"), ("Discord", "bubble.left.and.bubble.right"), ("Report a Bug", "ladybug"), ("About", "info.circle")])
                VStack(spacing: 9) {
                    Text("Follow Luma").font(.system(size: 14, weight: .semibold)).foregroundStyle(EditorPalette.foreground)
                    Text("TikTok  ·  YouTube  ·  Privacy Policy").font(.system(size: 12)).foregroundStyle(EditorPalette.muted)
                    Text("Luma - Video Editor").font(.system(size: 10, weight: .medium)).foregroundStyle(EditorPalette.muted.opacity(0.8))
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 12)
            }
            .padding(20)
            .frame(maxWidth: 760)
            .frame(maxWidth: .infinity)
        }
    }

    private func settingsGroup(_ title: String, rows: [(String, String)]) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            Text(LocalizedStringKey(title)).font(.system(size: 10, weight: .bold)).tracking(1.8).foregroundStyle(EditorPalette.muted)
            VStack(spacing: 0) {
                ForEach(Array(rows.enumerated()), id: \.offset) { entry in
                    let row = entry.element
                    HStack(spacing: 12) {
                        Image(systemName: row.1).foregroundStyle(EditorPalette.accent).frame(width: 23)
                        Text(LocalizedStringKey(row.0)).font(.system(size: 14, weight: .medium)).foregroundStyle(EditorPalette.foreground)
                        Spacer()
                        Image(systemName: "chevron.right").font(.system(size: 11, weight: .semibold)).foregroundStyle(EditorPalette.muted)
                    }
                    .frame(minHeight: 48)
                    if row.0 != rows.last?.0 { EditorPalette.line.frame(height: 1) }
                }
            }
            .padding(.horizontal, 13)
            .background(EditorPalette.surface, in: RoundedRectangle(cornerRadius: 14))
        }
    }
}

private struct EmptyProjectsView: View {
    let onCreateProject: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "film.stack")
                .font(.system(size: 28, weight: .light))
                .foregroundStyle(EditorPalette.accent)
            Text("Your projects will live here")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(EditorPalette.foreground)
            Text("Create your first composition to start editing.")
                .font(.system(size: 12))
                .foregroundStyle(EditorPalette.muted)
                .multilineTextAlignment(.center)
            Button(action: onCreateProject) {
                Label("Create Project", systemImage: "plus")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.black)
                    .padding(.horizontal, 17)
                    .frame(height: 42)
                    .background(EditorPalette.accent, in: Capsule())
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 48)
        .background(EditorPalette.surface.opacity(0.65), in: RoundedRectangle(cornerRadius: 17))
    }
}

private struct CompositionSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var projectName = "New Project"
    @State private var selectedRatio = {
        let value = UserDefaults.standard.string(forKey: "luma.defaultRatio") ?? "16:9"
        return ["16:9", "9:16", "1:1", "4:5", "4:3", "3:2"].contains(value) ? value : "Custom"
    }()
    @State private var customWidth = UserDefaults.standard.string(forKey: "luma.defaultCustomWidth") ?? "1920"
    @State private var customHeight = UserDefaults.standard.string(forKey: "luma.defaultCustomHeight") ?? "1080"
    @State private var selectedResolution = {
        let value = UserDefaults.standard.string(forKey: "luma.defaultResolution") ?? "1080p"
        return ["480p", "720p", "1080p", "2K", "4K"].contains(value) ? value : "1080p"
    }()
    @State private var selectedFrameRate = {
        guard UserDefaults.standard.object(forKey: "luma.defaultFrameRate") != nil else { return 30 }
        let stored = UserDefaults.standard.integer(forKey: "luma.defaultFrameRate")
        if stored != 0 { return stored }
        return Int(UserDefaults.standard.string(forKey: "luma.defaultCustomFrameRate") ?? "30") ?? 30
    }()
    @State private var customFrameRateText = UserDefaults.standard.string(forKey: "luma.defaultCustomFrameRate") ?? "30"
    @State private var showCreditsOptions = false
    @State private var watermarkEnabled = false
    @State private var creatorName = ""
    @State private var socialLink = ""
    @State private var usesCustomFrameRate = {
        guard UserDefaults.standard.object(forKey: "luma.defaultFrameRate") != nil else { return false }
        return UserDefaults.standard.integer(forKey: "luma.defaultFrameRate") == 0
    }()

    let onCreate: (String, String, String, Int, ProjectCredits) -> Void

    private let ratios = ["16:9", "9:16", "1:1", "4:5", "4:3", "3:2", "Custom"]
    private let resolutions = ["480p", "720p", "1080p", "2K", "4K"]
    @AppStorage("luma.reduceMotion") private var reduceMotion = false
    @Environment(\.accessibilityReduceMotion) private var systemReduceMotion
    private let frameRates = [24, 25, 30, 50, 60, 120]

    private var ratioValue: CGFloat {
        let values = selectedRatio == "Custom" ? (Double(customWidth), Double(customHeight)) : {
            let parts = selectedRatio.split(separator: ":").compactMap { Double($0) }
            return (parts.first, parts.count > 1 ? parts[1] : nil)
        }()
        guard let width = values.0, let height = values.1, width > 0, height > 0 else { return 16.0 / 9.0 }
        return CGFloat(width / height)
    }

    private var resolvedRatio: String {
        selectedRatio == "Custom" ? "\(customWidth):\(customHeight)" : selectedRatio
    }

    private var resolvedResolution: String { selectedResolution }

    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    ZStack {
                        VStack(spacing: 4) {
                            Text("NEW COMPOSITION").font(.system(size: 10, weight: .bold)).tracking(1.8).foregroundStyle(EditorPalette.accent)
                            Text("Create Project").font(.system(size: 23, weight: .bold, design: .rounded)).foregroundStyle(EditorPalette.foreground)
                        }
                        HStack {
                            Spacer()
                            Button { dismiss() } label: {
                                Image(systemName: "xmark").font(.system(size: 13, weight: .bold)).foregroundStyle(.white.opacity(0.8)).frame(width: 38, height: 38).background(EditorPalette.surface, in: Circle())
                            }
                            .accessibilityLabel("Close")
                        }
                    }
                    fieldLabel("PROJECT NAME")
                    TextField("Project name", text: $projectName)
                        .font(.system(size: 15, weight: .medium))
                        .padding(13)
                        .background(EditorPalette.surface, in: RoundedRectangle(cornerRadius: 11))
                        .textInputAutocapitalization(.words)
                        .submitLabel(.done)
                    fieldLabel("ASPECT RATIO")
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(ratios, id: \.self) { ratio in
                                Button { selectedRatio = ratio } label: {
                                    Text(ratio)
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundStyle(selectedRatio == ratio ? Color.black : .white)
                                        .padding(.horizontal, 13)
                                        .frame(height: 36)
                                        .background(selectedRatio == ratio ? EditorPalette.accent : EditorPalette.surface, in: Capsule())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    HStack(spacing: 15) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 7).fill(EditorPalette.accent.opacity(0.12))
                            RoundedRectangle(cornerRadius: 5).stroke(EditorPalette.accent, lineWidth: 1.5)
                        }
                        .aspectRatio(ratioValue, contentMode: .fit)
                        .frame(maxWidth: 105, maxHeight: 70)
                        .animation(reduceMotion || systemReduceMotion ? nil : .spring(response: 0.42, dampingFraction: 0.78), value: ratioValue)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(resolvedRatio).font(.system(size: 17, weight: .bold, design: .rounded)).foregroundStyle(EditorPalette.foreground)
                            Text("Composition shape preview").font(.system(size: 11)).foregroundStyle(EditorPalette.muted)
                        }
                        Spacer()
                    }
                    if selectedRatio == "Custom" {
                        HStack(spacing: 10) {
                            ratioInput("Width", value: $customWidth)
                            Text(":").foregroundStyle(EditorPalette.muted)
                            ratioInput("Height", value: $customHeight)
                        }
                    }
                    fieldLabel("RESOLUTION")
                    selectionRow(options: resolutions, selected: selectedResolution) { selectedResolution = $0 }
                    fieldLabel("FRAME RATE")
                    selectionRow(options: frameRates.map { "\($0) FPS" } + ["Custom"], selected: usesCustomFrameRate ? "Custom" : "\(selectedFrameRate) FPS") { value in
                        if value == "Custom" {
                            usesCustomFrameRate = true
                            selectedFrameRate = Int(customFrameRateText) ?? 30
                        } else {
                            usesCustomFrameRate = false
                            selectedFrameRate = Int(value.replacingOccurrences(of: " FPS", with: "")) ?? 30
                        }
                    }
                    if usesCustomFrameRate {
                        ratioInput("Custom FPS (1–240)", value: $customFrameRateText)
                            .onChange(of: customFrameRateText) { value in
                                if let parsed = Int(value), (1...240).contains(parsed) {
                                    selectedFrameRate = parsed
                                }
                            }
                    }
                    VStack(alignment: .leading, spacing: 10) {
                        Button {
                            withAnimation(.easeInOut(duration: 0.18)) { showCreditsOptions.toggle() }
                        } label: {
                            HStack(spacing: 9) {
                                Image(systemName: "person.crop.rectangle.badge.checkmark")
                                    .foregroundStyle(EditorPalette.accent)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Creator credits & watermark")
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundStyle(EditorPalette.foreground)
                                    Text("Optional project ownership details")
                                        .font(.system(size: 10))
                                        .foregroundStyle(EditorPalette.muted)
                                }
                                Spacer()
                                Image(systemName: showCreditsOptions ? "chevron.up" : "chevron.down")
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundStyle(EditorPalette.muted)
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        if showCreditsOptions {
                            Toggle("Keep watermark with this project", isOn: $watermarkEnabled)
                                .font(.system(size: 12, weight: .medium))
                                .tint(EditorPalette.accent)
                            TextField("Creator name (optional)", text: $creatorName)
                                .textContentType(.name)
                                .textInputAutocapitalization(.words)
                                .font(.system(size: 13))
                                .padding(11)
                                .background(EditorPalette.background, in: RoundedRectangle(cornerRadius: 9))
                            TextField("Social link (optional)", text: $socialLink)
                                .keyboardType(.URL)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .font(.system(size: 13))
                                .padding(11)
                                .background(EditorPalette.background, in: RoundedRectangle(cornerRadius: 9))
                            Text("Credits are saved in the project file and copied when the project is duplicated. This currently stores project metadata; it does not stamp exported video frames.")
                                .font(.system(size: 10))
                                .foregroundStyle(EditorPalette.muted)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .padding(13)
                    .background(EditorPalette.surface.opacity(0.72), in: RoundedRectangle(cornerRadius: 12))
                    HStack(spacing: 10) {
                        Image(systemName: "paintpalette").foregroundStyle(EditorPalette.accent)
                        Text("Preview backdrop colour").font(.system(size: 13, weight: .medium)).foregroundStyle(EditorPalette.foreground)
                        Spacer()
                        Text("LATER").font(.system(size: 9, weight: .bold)).tracking(1).foregroundStyle(EditorPalette.muted)
                    }
                    .padding(13)
                    .background(EditorPalette.surface.opacity(0.65), in: RoundedRectangle(cornerRadius: 11))
                    Button {
                        let trimmed = projectName.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !trimmed.isEmpty else { return }
                        if selectedRatio == "Custom" {
                            guard let width = Int(customWidth), let height = Int(customHeight),
                                  width > 0, height > 0, width <= 16384, height <= 16384 else { return }
                        }
                        if usesCustomFrameRate {
                            guard let fps = Int(customFrameRateText), (1...240).contains(fps) else { return }
                            selectedFrameRate = fps
                        }
                        onCreate(trimmed, resolvedRatio, resolvedResolution, selectedFrameRate, ProjectCredits(watermarkEnabled: watermarkEnabled, creatorName: creatorName, socialLink: socialLink))
                    } label: {
                        Text("Create Project")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(Color.black)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(EditorPalette.accent, in: RoundedRectangle(cornerRadius: 13))
                    }
                    .buttonStyle(.plain)
                    .disabled(projectName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .opacity(projectName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.45 : 1)
                }
                .padding(22)
                .frame(maxWidth: 540)
                .frame(maxWidth: .infinity)
            }
            .scrollDismissesKeyboard(.interactively)
            .frame(maxHeight: geometry.size.height)
        }
        .background(EditorPalette.background.ignoresSafeArea())
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    private func fieldLabel(_ title: String) -> some View {
        Text(LocalizedStringKey(title)).font(.system(size: 10, weight: .bold)).tracking(1.5).foregroundStyle(EditorPalette.muted)
    }

    private func ratioInput(_ title: String, value: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(LocalizedStringKey(title)).font(.system(size: 10, weight: .medium)).foregroundStyle(EditorPalette.muted)
            TextField("16", text: value)
                .keyboardType(.numberPad)
                .padding(11)
                .background(EditorPalette.surface, in: RoundedRectangle(cornerRadius: 9))
        }
        .frame(maxWidth: .infinity)
    }

    private func selectionRow(options: [String], selected: String, action: @escaping (String) -> Void) -> some View {
        HStack(spacing: 7) {
            ForEach(options, id: \.self) { option in
                Button { action(option) } label: {
                    Text(LocalizedStringKey(option))
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(selected == option ? Color.black : .white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 38)
                        .background(selected == option ? EditorPalette.accent : EditorPalette.surface, in: RoundedRectangle(cornerRadius: 9))
                }
                .buttonStyle(.plain)
            }
        }
    }
}


private extension UTType {
    static let lumaProjectPackage = UTType(exportedAs: "com.toxxictech.luma.project", conformingTo: .package)
}

private struct LumaProjectImportPicker: UIViewControllerRepresentable {
    let onPick: (URL) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onPick: onPick)
    }

    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let types: [UTType] = [.lumaProjectPackage, .package, .folder, .json]
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: types, asCopy: true)
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ controller: UIDocumentPickerViewController, context: Context) {}

    final class Coordinator: NSObject, UIDocumentPickerDelegate {
        private let onPick: (URL) -> Void

        init(onPick: @escaping (URL) -> Void) {
            self.onPick = onPick
        }

        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            guard let url = urls.first else { return }
            onPick(url)
        }
    }
}
