import Foundation

public enum ProjectPackageError: Error, Equatable {
    case invalidPackageExtension
    case missingPackageDocument
    case missingAsset(UUID)
    case assetSourceUnavailable(UUID)
    case packageWriteFailed
    case invalidManifest
}

public struct SavedProjectPackage {
    public let project: LumaProjectModel
    public let url: URL

    public init(project: LumaProjectModel, url: URL) {
        self.project = project
        self.url = url
    }
}

public struct ProjectPackageManifest: Codable, Equatable {
    public let packageFormatVersion: Int
    public let projectID: UUID
    public let schemaVersion: Int

    public init(project: LumaProjectModel) {
        packageFormatVersion = 1
        projectID = project.id
        schemaVersion = project.schemaVersion
    }
}

public final class LumaProjectPackageStore {
    private let fileManager: FileManager
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    public init(fileManager: FileManager = .default) {
        self.fileManager = fileManager
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        self.encoder = encoder
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        self.decoder = decoder
    }

    @discardableResult
    public func save(_ input: LumaProjectModel, mediaFiles: [UUID: URL] = [:], to destination: URL) throws -> LumaProjectModel {
        guard destination.pathExtension.lowercased() == "lumapjf" else { throw ProjectPackageError.invalidPackageExtension }
        try ProjectValidator.validate(input)
        var project = input
        project.touch()
        let temporary = destination.deletingLastPathComponent()
            .appendingPathComponent(".\(destination.lastPathComponent).\(UUID().uuidString).tmp", isDirectory: true)
        let backup = destination.deletingLastPathComponent()
            .appendingPathComponent(".\(destination.lastPathComponent).\(UUID().uuidString).bak", isDirectory: true)

        do {
            try fileManager.createDirectory(at: temporary, withIntermediateDirectories: true)
            let assetsDirectory = temporary.appendingPathComponent("Assets", isDirectory: true)
            try fileManager.createDirectory(at: assetsDirectory, withIntermediateDirectories: true)

            for index in project.assets.indices {
                let asset = project.assets[index]
                let assetDestination: URL
                if let source = mediaFiles[asset.id] {
                    guard fileManager.fileExists(atPath: source.path) else { throw ProjectPackageError.assetSourceUnavailable(asset.id) }
                    let ext = source.pathExtension.isEmpty ? "bin" : source.pathExtension
                    let filename = "\(asset.id.uuidString).\(ext)"
                    assetDestination = assetsDirectory.appendingPathComponent(filename)
                    try fileManager.copyItem(at: source, to: assetDestination)
                    project.assets[index].relativePath = "Assets/\(filename)"
                    let attributes = try? fileManager.attributesOfItem(atPath: assetDestination.path)
                    project.assets[index].byteCount = (attributes?[.size] as? NSNumber)?.int64Value
                } else {
                    let relative = asset.relativePath
                    guard Self.isSafeRelativePath(relative) else { throw ProjectValidationError.invalidAssetPath(relative) }
                    let packageRoot = destination.resolvingSymlinksInPath().standardizedFileURL.path + "/"
                    let sourceInPackage = destination.appendingPathComponent(relative).resolvingSymlinksInPath().standardizedFileURL
                    guard sourceInPackage.path.hasPrefix(packageRoot), fileManager.fileExists(atPath: sourceInPackage.path) else {
                        throw ProjectPackageError.missingAsset(asset.id)
                    }
                    assetDestination = temporary.appendingPathComponent(relative)
                    try fileManager.createDirectory(at: assetDestination.deletingLastPathComponent(), withIntermediateDirectories: true)
                    try fileManager.copyItem(at: sourceInPackage, to: assetDestination)
                }
            }

            try ProjectValidator.validate(project)
            let projectData = try encoder.encode(project)
            try projectData.write(to: temporary.appendingPathComponent("project.json"), options: .atomic)
            let manifestData = try encoder.encode(ProjectPackageManifest(project: project))
            try manifestData.write(to: temporary.appendingPathComponent("manifest.json"), options: .atomic)

            if fileManager.fileExists(atPath: destination.path) {
                try fileManager.moveItem(at: destination, to: backup)
                do {
                    try fileManager.moveItem(at: temporary, to: destination)
                    try? fileManager.removeItem(at: backup)
                } catch {
                    if fileManager.fileExists(atPath: backup.path) {
                        try? fileManager.moveItem(at: backup, to: destination)
                    }
                    throw error
                }
            } else {
                try fileManager.moveItem(at: temporary, to: destination)
            }
            return project
        } catch {
            try? fileManager.removeItem(at: temporary)
            throw error
        }
    }

    public func open(from packageURL: URL) throws -> LumaProjectModel {
        guard packageURL.pathExtension.lowercased() == "lumapjf" else { throw ProjectPackageError.invalidPackageExtension }
        let packageRoot = packageURL.resolvingSymlinksInPath().standardizedFileURL.path + "/"
        let documentURL = packageURL.appendingPathComponent("project.json").resolvingSymlinksInPath().standardizedFileURL
        guard documentURL.path.hasPrefix(packageRoot), fileManager.fileExists(atPath: documentURL.path) else {
            throw ProjectPackageError.missingPackageDocument
        }
        let manifestURL = packageURL.appendingPathComponent("manifest.json").resolvingSymlinksInPath().standardizedFileURL
        guard manifestURL.path.hasPrefix(packageRoot), fileManager.fileExists(atPath: manifestURL.path) else {
            throw ProjectPackageError.invalidManifest
        }
        let manifest = try decoder.decode(ProjectPackageManifest.self, from: Data(contentsOf: manifestURL))
        guard manifest.packageFormatVersion == 1 else { throw ProjectPackageError.invalidManifest }
        let data = try Data(contentsOf: documentURL)
        let rawObject = try JSONSerialization.jsonObject(with: data)
        guard let rawDictionary = rawObject as? [String: Any] else { throw ProjectPackageError.missingPackageDocument }
        let sourceSchemaVersion = rawDictionary["schemaVersion"] as? Int ?? 0
        guard let rawProjectID = rawDictionary["id"] as? String,
              let projectID = UUID(uuidString: rawProjectID),
              manifest.projectID == projectID,
              manifest.schemaVersion == sourceSchemaVersion else { throw ProjectPackageError.invalidManifest }
        let project = try Self.decodeAndMigrate(data, decoder: decoder)
        try ProjectValidator.validate(project)
        for asset in project.assets {
            guard Self.isSafeRelativePath(asset.relativePath) else { throw ProjectValidationError.invalidAssetPath(asset.relativePath) }
            let assetURL = packageURL.appendingPathComponent(asset.relativePath).resolvingSymlinksInPath().standardizedFileURL
            guard assetURL.path.hasPrefix(packageRoot), fileManager.fileExists(atPath: assetURL.path) else {
                throw ProjectPackageError.missingAsset(asset.id)
            }
        }
        return project
    }

    public func autosavePackageURL(for projectID: UUID) throws -> URL {
        let current = try autosaveDirectory().appendingPathComponent("\(projectID.uuidString).lumapjf", isDirectory: true)
        if fileManager.fileExists(atPath: current.path) { return current }
        let legacy = try legacyAutosaveDirectory().appendingPathComponent("\(projectID.uuidString).lumapjf", isDirectory: true)
        return fileManager.fileExists(atPath: legacy.path) ? legacy : current
    }

    public func deleteSavedProjects(for projectID: UUID) throws {
        let documents = try fileManager.url(
            for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: true
        )
        let folders = [
            documents.appendingPathComponent("Luma Projects", isDirectory: true),
            documents.appendingPathComponent("Luma Project Copies", isDirectory: true)
        ]
        for folder in folders where fileManager.fileExists(atPath: folder.path) {
            let urls = try fileManager.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
                .filter { $0.pathExtension.lowercased() == "lumapjf" }
            for url in urls {
                guard let project = try? open(from: url), project.id == projectID else { continue }
                try fileManager.removeItem(at: url)
            }
        }
    }

    public func loadSavedProject(for projectID: UUID) throws -> SavedProjectPackage? {
        let documents = try fileManager.url(
            for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: true
        )
        let folders = [
            documents.appendingPathComponent("Luma Projects", isDirectory: true),
            documents.appendingPathComponent("Luma Project Copies", isDirectory: true)
        ]
        var matches: [SavedProjectPackage] = []
        for folder in folders where fileManager.fileExists(atPath: folder.path) {
            let urls = try fileManager.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
                .filter { $0.pathExtension.lowercased() == "lumapjf" }
            for url in urls {
                guard let project = try? open(from: url), project.id == projectID else { continue }
                matches.append(SavedProjectPackage(project: project, url: url))
            }
        }
        return matches.max { $0.project.modifiedAt < $1.project.modifiedAt }
    }

    public func deleteAutosave(for projectID: UUID) throws {
        let current = try autosaveDirectory().appendingPathComponent("\(projectID.uuidString).lumapjf", isDirectory: true)
        let legacy = try legacyAutosaveDirectory().appendingPathComponent("\(projectID.uuidString).lumapjf", isDirectory: true)
        for url in [current, legacy] where fileManager.fileExists(atPath: url.path) {
            try fileManager.removeItem(at: url)
        }
    }

    public func saveAutosave(_ project: LumaProjectModel, mediaFiles: [UUID: URL] = [:]) throws -> URL {
        let root = try autosaveDirectory()
        let destination = root.appendingPathComponent("\(project.id.uuidString).lumapjf", isDirectory: true)
        try save(project, mediaFiles: mediaFiles, to: destination)
        return destination
    }

    public func recoverableProjects() throws -> [LumaProjectModel] {
        let roots = [try autosaveDirectory(), try legacyAutosaveDirectory()]
        var urls: [URL] = []
        for root in roots where fileManager.fileExists(atPath: root.path) {
            urls.append(contentsOf: try fileManager.contentsOfDirectory(at: root, includingPropertiesForKeys: nil)
                .filter { $0.pathExtension.lowercased() == "lumapjf" })
        }
        let projects = urls.compactMap { try? open(from: $0) }
        return Dictionary(grouping: projects, by: \.id).compactMap { $0.value.max { $0.modifiedAt < $1.modifiedAt } }
            .sorted { $0.modifiedAt > $1.modifiedAt }
    }

    private func autosaveDirectory() throws -> URL {
        let base = try fileManager.url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
        let directory = base.appendingPathComponent("Luma/Luma_Backup", isDirectory: true)
        try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        return directory
    }

    private func legacyAutosaveDirectory() throws -> URL {
        let base = try fileManager.url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
        return base.appendingPathComponent("Luma/Autosaves", isDirectory: true)
    }

    private static func isSafeRelativePath(_ path: String) -> Bool {
        !path.isEmpty && !path.hasPrefix("/") && !path.contains("\\") &&
        !path.split(separator: "/").contains("..")
    }

    private static func decodeAndMigrate(_ data: Data, decoder: JSONDecoder) throws -> LumaProjectModel {
        let object = try JSONSerialization.jsonObject(with: data)
        guard var dictionary = object as? [String: Any] else { throw ProjectPackageError.missingPackageDocument }
        let version = dictionary["schemaVersion"] as? Int ?? 0
        guard version <= LumaProjectModel.currentSchemaVersion else { throw ProjectValidationError.unsupportedSchema(version) }
        if version == 0 {
            dictionary["schemaVersion"] = LumaProjectModel.currentSchemaVersion
        }
        let migrated = try JSONSerialization.data(withJSONObject: dictionary, options: [.sortedKeys])
        return try decoder.decode(LumaProjectModel.self, from: migrated)
    }
}

public final class ProjectAutosaveController {
    private let store: LumaProjectPackageStore
    private let queue = DispatchQueue(label: "com.toxxictech.luma.autosave", qos: .utility)
    private let lock = NSLock()
    private let delay: TimeInterval
    private let onError: ((Error) -> Void)?
    private var pendingWork: DispatchWorkItem?

    public init(store: LumaProjectPackageStore = LumaProjectPackageStore(), delay: TimeInterval = 1.5,
                onError: ((Error) -> Void)? = nil) {
        self.store = store
        self.delay = max(0, delay)
        self.onError = onError
    }

    public func schedule(_ document: LumaProjectModel, mediaFiles: [UUID: URL] = [:]) {
        let work = DispatchWorkItem { [store, onError] in
            do {
                _ = try store.saveAutosave(document, mediaFiles: mediaFiles)
            } catch {
                onError?(error)
            }
        }
        lock.lock()
        pendingWork?.cancel()
        pendingWork = work
        lock.unlock()
        queue.asyncAfter(deadline: .now() + delay, execute: work)
    }

    public func flush(_ document: LumaProjectModel, mediaFiles: [UUID: URL] = [:]) async throws {
        cancelPending()
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            queue.async {
                do {
                    _ = try self.store.saveAutosave(document, mediaFiles: mediaFiles)
                    continuation.resume()
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    public func cancelPending() {
        lock.lock()
        pendingWork?.cancel()
        pendingWork = nil
        lock.unlock()
    }

    public func cancelPendingAndWait() async {
        cancelPending()
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            queue.async { continuation.resume() }
        }
    }
}
