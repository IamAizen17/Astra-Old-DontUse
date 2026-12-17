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

    private var visibleProjects: [LumaProject] {
        let filtered = store.projects.filter {
            search.isEmpty || $0.name.localizedCaseInsensitiveContains(search) ||
            $0.tags.contains(where: { $0.localizedCaseInsensitiveContains(search) })
        }
        switch sort {
        case .name: return filtered.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        case .recent: return filtered.sorted { $0.updatedAt > $1.updatedAt }
        case .oldest: return filtered.sorted { $0.updatedAt < $1.updatedAt }
        case .favourites: return filtered.filter(\.isFavourite)
        case .pinned: return filtered.filter(\.isPinned)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            if isSelecting { selectionHeader }
            else { searchAndSort }
            if visibleProjects.isEmpty {
                VStack(spacing: 10) { Image(systemName: "square.stack.3d.up").font(.system(size: 28)).foregroundStyle(EditorPalette.accent); Text(search.isEmpty ? "No Projects Yet" : "No Matching Projects").font(.system(size: 16, weight: .semibold)).foregroundStyle(EditorPalette.foreground); Text(search.isEmpty ? "Import a .lumapjf file or create a new composition." : "Try another project name or tag.").font(.system(size: 12)).foregroundStyle(EditorPalette.muted) }.frame(maxWidth: .infinity, maxHeight: .infinity)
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
            Button("Delete All", role: .destructive) { deleteTarget = selected.isEmpty ? Set(visibleProjects.map(\.id)) : selected }
                .font(.system(size: 12, weight: .semibold))
        }
        .foregroundStyle(EditorPalette.foreground)
        .padding(.horizontal, 18)
        .frame(height: 54)
        .background(EditorPalette.surface)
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
            .background(EditorPalette.surface, in: RoundedRectangle(cornerRadius: 11))
            Menu {
                Picker("Sort Projects", selection: $sort) {
                    ForEach(ProjectSort.allCases) { option in Text(option.title).tag(option) }
                }
            } label: {
                Label("Sort", systemImage: "arrow.up.arrow.down")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(EditorPalette.foreground)
                    .padding(.horizontal, 12)
                    .frame(height: 42)
                    .background(EditorPalette.surface, in: RoundedRectangle(cornerRadius: 11))
            }
            Button(action: onImport) {
                Image(systemName: "square.and.arrow.down")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(EditorPalette.accent)
                    .frame(width: 42, height: 42)
                    .background(EditorPalette.surface, in: RoundedRectangle(cornerRadius: 11))
            }
            .accessibilityLabel("Import Luma project")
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
            Image(systemName: "film.stack")
                .font(.system(size: 18))
                .foregroundStyle(EditorPalette.accent)
                .frame(width: 42, height: 42)
                .background(EditorPalette.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 11))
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
        .background(selected.contains(project.id) ? EditorPalette.accent.opacity(0.12) : EditorPalette.surface, in: RoundedRectangle(cornerRadius: 14))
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

    var body: some View {
        NavigationView {
            Form { TextField(placeholder, text: $value) }
                .navigationTitle(title)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Cancel", action: onClose) }
                    ToolbarItem(placement: .confirmationAction) { Button(actionTitle, action: action).disabled(value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty) }
                }
        }
        .preferredColorScheme(.dark)
        .presentationDetents([.medium])
    }
}
