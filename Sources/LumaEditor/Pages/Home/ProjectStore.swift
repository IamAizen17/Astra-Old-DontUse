import SwiftUI

enum LumaProjectFileNaming {
    static func baseName(for projectName: String) -> String {
        let forbidden = CharacterSet(charactersIn: "/\\\\:?%*|\"<>")
        let normalized = projectName
            .components(separatedBy: forbidden)
            .filter { !$0.isEmpty }
            .joined(separator: "-")
            .trimmingCharacters(in: .whitespacesAndNewlines.union(CharacterSet(charactersIn: ".")))
        let bounded = String(normalized.prefix(100))
        return bounded.isEmpty ? "Luma_Project" : bounded
    }

    static func fileName(for projectName: String) -> String {
        baseName(for: projectName) + ".lumapjf"
    }
}

struct ProjectCredits: Codable, Equatable {
    var watermarkEnabled: Bool
    var creatorName: String
    var socialLink: String

    init(watermarkEnabled: Bool = false, creatorName: String = "", socialLink: String = "") {
        self.watermarkEnabled = watermarkEnabled
        self.creatorName = String(creatorName.prefix(80))
        self.socialLink = String(socialLink.prefix(240))
    }

    var hasContent: Bool {
        !creatorName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
        !socialLink.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}

struct LumaProject: Identifiable, Codable, Equatable {
    var id: UUID
    var name: String
    var aspectRatio: String
    var resolution: String
    var frameRate: Int
    var updatedAt: Date
    var isPinned: Bool
    var isFavourite: Bool
    var tags: [String]
    var credits: ProjectCredits

    init(id: UUID = UUID(), name: String, aspectRatio: String, resolution: String, frameRate: Int, updatedAt: Date = .now, isPinned: Bool = false, isFavourite: Bool = false, tags: [String] = [], credits: ProjectCredits = ProjectCredits()) {
        self.id = id
        self.name = name
        self.aspectRatio = aspectRatio
        self.resolution = resolution
        self.frameRate = frameRate
        self.updatedAt = updatedAt
        self.isPinned = isPinned
        self.isFavourite = isFavourite
        self.tags = tags
        self.credits = credits
    }

    var estimatedSize: String { "0 KB" }

    private enum CodingKeys: String, CodingKey {
        case id, name, aspectRatio, resolution, frameRate, updatedAt, isPinned, isFavourite, tags, credits
    }

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        id = try values.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        name = try values.decode(String.self, forKey: .name)
        aspectRatio = try values.decode(String.self, forKey: .aspectRatio)
        resolution = try values.decode(String.self, forKey: .resolution)
        frameRate = try values.decode(Int.self, forKey: .frameRate)
        updatedAt = try values.decodeIfPresent(Date.self, forKey: .updatedAt) ?? .distantPast
        isPinned = try values.decodeIfPresent(Bool.self, forKey: .isPinned) ?? false
        isFavourite = try values.decodeIfPresent(Bool.self, forKey: .isFavourite) ?? false
        tags = try values.decodeIfPresent([String].self, forKey: .tags) ?? []
        credits = try values.decodeIfPresent(ProjectCredits.self, forKey: .credits) ?? ProjectCredits()
    }
}

@MainActor
final class ProjectStore: ObservableObject {
    @Published private(set) var projects: [LumaProject] = []
    private let storageKey = "luma.projects.v2"

    init() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let saved = try? JSONDecoder.pretty.decode([LumaProject].self, from: data) {
            projects = saved
        } else if let data = UserDefaults.standard.data(forKey: "luma.projects.v1"),
                  let old = try? JSONDecoder.pretty.decode([LumaProject].self, from: data) {
            projects = old
            persist()
        }
        sortPinnedFirst()
    }

    func create(name: String, aspectRatio: String, resolution: String, frameRate: Int, credits: ProjectCredits = ProjectCredits()) -> LumaProject {
        let requested = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let unique = uniqueName(for: requested.isEmpty ? "New Project" : requested)
        let project = LumaProject(name: unique, aspectRatio: aspectRatio, resolution: resolution, frameRate: frameRate, credits: credits)
        projects.insert(project, at: 0)
        persist()
        return project
    }

    private func uniqueName(for requested: String) -> String {
        let names = Set(projects.map { $0.name.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current) })
        let normalized = requested.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
        guard names.contains(normalized) else { return requested }
        var index = 1
        while true {
            let candidate = "\(requested) \(index)"
            if !names.contains(candidate.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)) { return candidate }
            index += 1
        }
    }

    func update(_ project: LumaProject) {
        guard let index = projects.firstIndex(where: { $0.id == project.id }) else { return }
        var updated = project
        updated.updatedAt = .now
        projects[index] = updated
        sortPinnedFirst()
        persist()
    }

    func delete(ids: Set<UUID>) {
        let packageStore = LumaProjectPackageStore()
        for id in ids {
            try? packageStore.deleteSavedProjects(for: id)
            try? packageStore.deleteAutosave(for: id)
        }
        projects.removeAll { ids.contains($0.id) }
        persist()
    }

    func insertImported(_ project: LumaProject) {
        if let index = projects.firstIndex(where: { $0.id == project.id }) {
            projects[index] = project
        } else {
            projects.insert(project, at: 0)
        }
        sortPinnedFirst()
        persist()
    }

    func duplicate(_ project: LumaProject) throws -> LumaProject {
        let copy = LumaProject(
            name: uniqueName(for: project.name + " Copy"),
            aspectRatio: project.aspectRatio,
            resolution: project.resolution,
            frameRate: project.frameRate,
            isFavourite: project.isFavourite,
            tags: project.tags,
            credits: project.credits
        )
        let packageStore = LumaProjectPackageStore()
        if let saved = try packageStore.loadSavedProject(for: project.id) {
            var model = saved.project
            model.id = copy.id
            model.name = copy.name
            let mediaFiles = Dictionary(uniqueKeysWithValues: saved.project.assets.map {
                ($0.id, saved.url.appendingPathComponent($0.relativePath))
            })
            let documents = try FileManager.default.url(
                for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: true
            )
            let folder = documents.appendingPathComponent("Luma Projects", isDirectory: true)
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            var destination = folder.appendingPathComponent(LumaProjectFileNaming.fileName(for: copy.name), isDirectory: true)
            if FileManager.default.fileExists(atPath: destination.path) {
                destination = folder.appendingPathComponent(
                    "\(LumaProjectFileNaming.baseName(for: copy.name))-\(UUID().uuidString.prefix(8)).lumapjf",
                    isDirectory: true
                )
            }
            _ = try packageStore.save(model, mediaFiles: mediaFiles, to: destination)
        }
        projects.insert(copy, at: 0)
        persist()
        return copy
    }

    func restore(from data: Data) throws {
        projects = try JSONDecoder.pretty.decode([LumaProject].self, from: data)
        sortPinnedFirst()
        persist()
    }

    func replace(with imported: [LumaProject]) {
        for project in imported where !projects.contains(where: { $0.id == project.id }) {
            projects.insert(project, at: 0)
        }
        sortPinnedFirst()
        persist()
    }

    func exportData(ids: Set<UUID>? = nil) throws -> Data {
        let selected = projects.filter { project in
            guard let ids else { return true }
            return ids.contains(project.id)
        }
        return try JSONEncoder.pretty.encode(selected)
    }

    private func sortPinnedFirst() {
        projects.sort {
            if $0.isPinned != $1.isPinned { return $0.isPinned }
            return $0.updatedAt > $1.updatedAt
        }
    }

    private func persist() {
        guard let data = try? JSONEncoder.pretty.encode(projects) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }
}

extension JSONEncoder {
    static var pretty: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .custom { date, encoder in
            let formatter = ISO8601DateFormatter()
            formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            var container = encoder.singleValueContainer()
            try container.encode(formatter.string(from: date))
        }
        return encoder
    }
}

extension JSONDecoder {
    static var pretty: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let value = try container.decode(String.self)
            let formatter = ISO8601DateFormatter()
            formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            if let date = formatter.date(from: value) {
                return date
            }
            formatter.formatOptions = [.withInternetDateTime]
            if let date = formatter.date(from: value) {
                return date
            }
            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Expected an ISO-8601 date with or without fractional seconds."
            )
        }
        return decoder
    }
}
