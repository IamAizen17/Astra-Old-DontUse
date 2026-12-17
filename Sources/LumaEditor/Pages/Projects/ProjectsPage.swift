import SwiftUI
import UniformTypeIdentifiers

struct ProjectsPage: View {
    @ObservedObject var store: ProjectStore
    let onOpen: (LumaProject) -> Void
    let onImport: () -> Void
    let onExport: (Set<UUID>) -> Void
    let onSelectionChanged: (Set<UUID>, Bool) -> Void
    @State private var search = ""
    @State private var sort: ProjectSort = .recent
    @State private var selected = Set<UUID>()
    @State private var isSelecting = false
    @State private var projectForRename: LumaProject?
    @State private var renameText = ""
    @State private var projectForTags: LumaProject?
    @State private var tagsText = ""
    @State private var deleteTarget: Set<UUID>?
    @State private var exportTarget: Set<UUID>?
    @State private var showExportOptions = false
    @State private var includeMedia = false
    @State private var selectedLibraryTab: ProjectsLibraryTab = .project
    @AppStorage("luma.reduceMotion") private var reduceMotion = false
    @Environment(\.accessibilityReduceMotion) private var systemReduceMotion

    private var visibleProjects: [LumaProject] {
        let filtered = store.projects.filter {
            search.isEmpty || $0.name.localizedCaseInsensitiveContains(search) ||
            $0.tags.contains(where: { $0.localizedCaseInsensitiveContains(search) })
        }
        switch sort {
        case .name: return filtered.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        case .recent: return filtered.sorted { if $0.isPinned != $1.isPinned { return $0.isPinned }; return $0.updatedAt > $1.updatedAt }
        case .oldest: return filtered.sorted { $0.updatedAt < $1.updatedAt }
        case .favourites: return filtered.filter(\.isFavourite)
        case .pinned: return filtered.filter(\.isPinned)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            if isSelecting {
                selectionHeader
            } else {
                libraryTabs
                if selectedLibraryTab == .project {
                    searchAndSort
                }
            }

            if selectedLibraryTab == .project {
                if visibleProjects.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: "square.stack.3d.up")
                            .font(.system(size: 28))
                            .foregroundStyle(EditorPalette.accent)
                        Text(search.isEmpty ? "No Projects Yet" : "No Matching Projects")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(EditorPalette.foreground)
                        Text(search.isEmpty ? "Import a .lumapjf file or create a new composition." : "Try another project name or tag.")
                            .font(.system(size: 12))
                            .foregroundStyle(EditorPalette.muted)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        LazyVStack(spacing: 9) {
                            ForEach(visibleProjects) { project in projectRow(project) }
                        }
                        .padding(.horizontal, 18)
                        .padding(.vertical, 14)
                        .frame(maxWidth: 850)
                        .frame(maxWidth: .infinity)
                    }
                }
            } else {
                plannedFeaturePage
            }
        }
        .sheet(item: $projectForRename) { project in
            FormSheet(title: "Rename Project", value: $renameText, placeholder: "Project name", actionTitle: "Save") {
                var updated = project
                updated.name = renameText.trimmingCharacters(in: .whitespacesAndNewlines)
                if !updated.name.isEmpty { store.update(updated) }
                projectForRename = nil
            } onClose: { projectForRename = nil }
        }
        .sheet(item: $projectForTags) { project in
            FormSheet(title: "Project Tags", value: $tagsText, placeholder: "Separate tags with commas", actionTitle: "Save") {
                var updated = project
                updated.tags = tagsText.split(separator: ",").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
                store.update(updated)
                projectForTags = nil
            } onClose: { projectForTags = nil }
        }
        .onChange(of: store.projects.map(\.id)) { currentIDs in
            let valid = selected.intersection(Set(currentIDs))
            if valid != selected {
                selected = valid
                if selected.isEmpty { isSelecting = false }
                onSelectionChanged(selected, isSelecting)
            }
        }
        .confirmationDialog("Delete \(deleteTarget?.count ?? 0) project(s)?", isPresented: Binding(get: { deleteTarget != nil }, set: { if !$0 { deleteTarget = nil } }), titleVisibility: .visible) {
            Button("Delete Permanently", role: .destructive) {
                if let ids = deleteTarget { store.delete(ids: ids); selected.subtract(ids) }
                deleteTarget = nil
                if selected.isEmpty { isSelecting = false }
                onSelectionChanged(selected, isSelecting)
            }
            Button("Cancel", role: .cancel) { deleteTarget = nil }
        } message: {
            Text("This permanently removes the selected project metadata from this device. This action cannot be undone.")
        }
        .confirmationDialog("Export Project", isPresented: $showExportOptions, titleVisibility: .visible) {
            Button("Export .lumapjf without media") { includeMedia = false; onExport(selectedExportIDs) }
            Button("Export .lumapjf with media") { includeMedia = true; onExport(selectedExportIDs) }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Media packaging is not implemented yet. Both options currently export project metadata only.")
        }
    }


    private var libraryTabs: some View {
        HStack(spacing: 8) {
            ForEach(ProjectsLibraryTab.allCases) { tab in
                Button {
                    withAnimation((reduceMotion || systemReduceMotion) ? nil : .easeInOut(duration: 0.18)) {
                        selectedLibraryTab = tab
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: tab.symbol)
                            .font(.system(size: 12, weight: .semibold))
                        Text(LocalizedStringKey(tab.rawValue))
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundStyle(selectedLibraryTab == tab ? EditorPalette.accent : EditorPalette.muted)
                    .frame(maxWidth: .infinity)
                    .frame(height: 38)
                    .background(
                        selectedLibraryTab == tab ? EditorPalette.accent.opacity(0.12) : EditorPalette.surface.opacity(0.6),
                        in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                    )
                    .overlay {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(selectedLibraryTab == tab ? EditorPalette.accent.opacity(0.3) : EditorPalette.line, lineWidth: 1)
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 18)
        .padding(.top, 10)
        .padding(.bottom, 2)
    }

    private var plannedFeaturePage: some View {
        VStack(spacing: 12) {
            Image(systemName: selectedLibraryTab == .presets ? "square.grid.2x2" : "puzzlepiece.extension")
                .font(.system(size: 34, weight: .light))
                .foregroundStyle(EditorPalette.accent)
                .padding(.bottom, 3)
            Text(selectedLibraryTab == .presets ? "Presets are planned" : "Plugins are planned")
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .foregroundStyle(EditorPalette.foreground)
            Text(selectedLibraryTab == .presets
                 ? "Install and manage motion, title, transition, and effect presets here in a future update."
                 : "Discover and install supported Luma plugins here in a future update.")
                .font(.system(size: 12))
                .foregroundStyle(EditorPalette.muted)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 290)
            Text("PLANNED FEATURE")
                .font(.system(size: 9, weight: .bold))
                .tracking(1.4)
                .foregroundStyle(EditorPalette.accent)
                .padding(.horizontal, 11)
                .padding(.vertical, 7)
                .background(EditorPalette.accent.opacity(0.1), in: Capsule())
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(24)
    }

    private var selectedExportIDs: Set<UUID> { selected }
    private var selectionHeader: some View {
        HStack(spacing: 12) {
            Button { selected.removeAll(); isSelecting = false; onSelectionChanged([], false) } label: {
                Image(systemName: "xmark").font(.system(size: 14, weight: .bold)).frame(width: 34, height: 34)
            }
            Text("\(selected.count) PROJECTS SELECTED").font(.system(size: 12, weight: .bold)).tracking(1).lineLimit(1)
            Spacer(minLength: 4)
            Button("Select All") { selected = Set(visibleProjects.map(\.id)); onSelectionChanged(selected, true) }
                .font(.system(size: 12, weight: .semibold))
            Button("Deselect All") { selected.removeAll(); isSelecting = false; onSelectionChanged([], false) }
                .font(.system(size: 12, weight: .semibold))
        }
        .foregroundStyle(EditorPalette.foreground)
        .padding(.horizontal, 18)
        .frame(height: 54)
        .modifier(LumaGlassSurface(radius: 12))
    }

    private var searchAndSort: some View {
        HStack(spacing: 9) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass").foregroundStyle(EditorPalette.muted)
                TextField("Search projects", text: $search)
                    .font(.system(size: 14))
                    .foregroundStyle(EditorPalette.foreground)
                    .textInputAutocapitalization(.never)
            }
            .padding(.horizontal, 12)
            .frame(height: 42)
            .modifier(LumaGlassSurface(radius: 11))
            Menu {
                Picker("Sort Projects · \(sort.title)", selection: $sort) {
                    ForEach(ProjectSort.allCases) { option in Text(LocalizedStringKey(option.title)).tag(option) }
                }
            } label: {
                Label("Sort · \(sort.title)", systemImage: "arrow.up.arrow.down")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(EditorPalette.foreground)
                    .padding(.horizontal, 12)
                    .frame(height: 42)
                    .modifier(LumaGlassSurface(radius: 11))
            }

        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
    }

    private func projectRow(_ project: LumaProject) -> some View {
        HStack(spacing: 11) {
            if isSelecting {
                Image(systemName: selected.contains(project.id) ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20))
                    .foregroundStyle(selected.contains(project.id) ? EditorPalette.accent : EditorPalette.muted)
            }
            ProjectThumbnail(project: project, compact: true)
                .frame(width: 72, height: 48)
                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 6) {
                    Text(project.name).font(.system(size: 14, weight: .semibold)).foregroundStyle(EditorPalette.foreground).lineLimit(1)
                    if project.isPinned { Image(systemName: "pin.fill").font(.system(size: 9)).foregroundStyle(EditorPalette.accent) }
                    if project.isFavourite { Image(systemName: "star.fill").font(.system(size: 9)).foregroundStyle(.yellow) }
                }
                Text("\(project.aspectRatio)  ·  \(project.resolution)  ·  \(project.frameRate) FPS  ·  \(project.estimatedSize)")
                    .font(.system(size: 10, weight: .medium)).foregroundStyle(EditorPalette.muted).lineLimit(1)
                if !project.tags.isEmpty {
                    Text(project.tags.joined(separator: "  ·  ")).font(.system(size: 9)).foregroundStyle(EditorPalette.accent.opacity(0.85)).lineLimit(1)
                }
                if project.credits.watermarkEnabled && project.credits.hasContent {
                    HStack(spacing: 4) {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.caption2)
                        Text(creatorCreditLabel(project.credits))
                            .font(.caption2.weight(.medium))
                            .lineLimit(1)
                    }
                    .foregroundStyle(EditorPalette.accent.opacity(0.9))
                    .accessibilityLabel("Project creator credits: \(creatorCreditLabel(project.credits))")
                }
            }
            Spacer(minLength: 3)
            if !isSelecting {
                Menu { projectActions(project) } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(.white.opacity(0.8))
                        .frame(width: 34, height: 40)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel("Actions for \(project.name)")
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 11)
        .background(EditorPalette.surface, in: RoundedRectangle(cornerRadius: 14))
        .modifier(LumaGlassSurface(radius: 14))
        .overlay {
            if selected.contains(project.id) {
                RoundedRectangle(cornerRadius: 14).fill(EditorPalette.accent.opacity(0.12))
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            if isSelecting {
                if selected.contains(project.id) { selected.remove(project.id) } else { selected.insert(project.id) }
                if selected.isEmpty { isSelecting = false }
                onSelectionChanged(selected, isSelecting)
            } else { onOpen(project) }
        }
        .onLongPressGesture(minimumDuration: 0.45) {
            if !isSelecting { isSelecting = true }
            selected.insert(project.id)
            onSelectionChanged(selected, true)
        }
        .accessibilityElement(children: .contain)
    }

    private func creatorCreditLabel(_ credits: ProjectCredits) -> String {
        let name = credits.creatorName.trimmingCharacters(in: .whitespacesAndNewlines)
        let link = credits.socialLink.trimmingCharacters(in: .whitespacesAndNewlines)
        switch (name.isEmpty, link.isEmpty) {
        case (false, false): return "By \(name) · \(link)"
        case (false, true): return "By \(name)"
        case (true, false): return link
        case (true, true): return "Creator credit enabled"
        }
    }

    @ViewBuilder private func projectActions(_ project: LumaProject) -> some View {
        Button("Select") { isSelecting = true; selected.insert(project.id); onSelectionChanged(selected, true) }
        Button(project.isPinned ? "Unpin from top" : "Pin to top") { var p = project; p.isPinned.toggle(); store.update(p) }
        Button(project.isFavourite ? "Remove Favourite" : "Add to Favourite") { var p = project; p.isFavourite.toggle(); store.update(p) }
        Button("Tags") { projectForTags = project; tagsText = project.tags.joined(separator: ", ") }
        Button("Export as .lumapjf") { selected = [project.id]; showExportOptions = true }
        Button("Rename") { projectForRename = project; renameText = project.name }
        Button("Duplicate") { _ = store.duplicate(project) }
        Button("Delete", role: .destructive) { deleteTarget = [project.id] }
    }
}

enum ProjectSort: String, CaseIterable, Identifiable {
    case recent, name, oldest, favourites, pinned
    var id: String { rawValue }
    var title: String {
        switch self {
        case .recent: return "Recently Updated"
        case .name: return "Name"
        case .oldest: return "Oldest Updated"
        case .favourites: return "Favourites"
        case .pinned: return "Pinned"
        }
    }
}

private struct FormSheet: View {
    let title: String
    @Binding var value: String
    let placeholder: String
    let actionTitle: String
    let action: () -> Void
    let onClose: () -> Void
    @FocusState private var isFieldFocused: Bool

    private var canSave: Bool {
        !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(LocalizedStringKey(title))
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(EditorPalette.foreground)
                    Text(title == "Rename Project" ? "Choose a clear name for this project." : "Separate tags with commas.")
                        .font(.system(size: 11))
                        .foregroundStyle(EditorPalette.muted)
                }
                Spacer()
                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(EditorPalette.muted)
                        .frame(width: 30, height: 30)
                        .background(EditorPalette.surface, in: Circle())
                }
                .accessibilityLabel("Close rename")
            }

            TextField(placeholder, text: $value)
                .font(.system(size: 14, weight: .medium))
                .textInputAutocapitalization(.words)
                .submitLabel(.done)
                .focused($isFieldFocused)
                .padding(.horizontal, 12)
                .frame(height: 44)
                .background(EditorPalette.surface, in: RoundedRectangle(cornerRadius: 10))
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(EditorPalette.line, lineWidth: 1))
                .onSubmit {
                    if canSave { action() }
                }

            HStack(spacing: 9) {
                Button("Cancel", action: onClose)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(EditorPalette.foreground)
                    .frame(maxWidth: .infinity)
                    .frame(height: 40)
                    .background(EditorPalette.surface, in: RoundedRectangle(cornerRadius: 10))
                Button(actionTitle, action: action)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Color.black)
                    .frame(maxWidth: .infinity)
                    .frame(height: 40)
                    .background(EditorPalette.accent, in: RoundedRectangle(cornerRadius: 10))
                    .disabled(!canSave)
                    .opacity(canSave ? 1 : 0.45)
            }
        }
        .padding(18)
        .frame(maxWidth: 480)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(EditorPalette.background.ignoresSafeArea())
        .presentationDetents([.height(225)])
        .presentationDragIndicator(.visible)
        .onAppear { isFieldFocused = true }
    }
}


private enum ProjectsLibraryTab: String, CaseIterable, Identifiable {
    case project = "Project"
    case presets = "Presets"
    case plugins = "Plugins"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .project: return "folder.fill"
        case .presets: return "square.grid.2x2"
        case .plugins: return "puzzlepiece.extension"
        }
    }
}
