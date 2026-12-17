import Foundation

struct LumaProject: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var aspectRatio: String
    var resolution: String
    var frameRate: Int
    var updatedAt: Date

    init(name: String, aspectRatio: String, resolution: String, frameRate: Int) {
        self.id = UUID()
        self.name = name
        self.aspectRatio = aspectRatio
        self.resolution = resolution
        self.frameRate = frameRate
        self.updatedAt = .now
    }
}

@MainActor
final class ProjectStore: ObservableObject {
    @Published private(set) var projects: [LumaProject] = []

    private let storageKey = "luma.projects.v1"

    init() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let saved = try? JSONDecoder().decode([LumaProject].self, from: data) else {
            return
        }
        projects = saved.sorted { $0.updatedAt > $1.updatedAt }
    }

    func create(name: String, aspectRatio: String, resolution: String, frameRate: Int) -> LumaProject {
        let project = LumaProject(
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            aspectRatio: aspectRatio,
            resolution: resolution,
            frameRate: frameRate
        )
        projects.insert(project, at: 0)
        persist()
        return project
    }

    private func persist() {
        guard let data = try? JSONEncoder().encode(projects) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }
}
