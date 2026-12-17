import XCTest
import UniformTypeIdentifiers
@testable import Luma

final class EngineFoundationTests: XCTestCase {
    private func fixture() throws -> (LumaProjectModel, UUID, UUID) {
        let compositionID = UUID()
        let layer = TimelineLayer(name: "Video", type: .video, order: 0, startFrame: 10,
                                  sourceInFrame: 0, sourceOutFrame: 100, sourceDurationFrames: 120)
        let composition = Composition(id: compositionID, name: "Main",
                                      settings: CompositionSettings(width: 1920, height: 1080,
                                                                    frameRate: try RationalFrameRate(30),
                                                                    durationFrames: 300),
                                      layers: [layer])
        let project = LumaProjectModel(name: "Test Project", compositions: [composition])
        return (project, compositionID, layer.id)
    }

    @MainActor
    func testEditorSessionCreatesPersistentDomainLayersAndUndoRedo() throws {
        let id = UUID()
        let session = EditorSession(projectID: id, name: "Session Fixture", aspectRatio: "16:9", resolution: "1080p", frameRate: 30)
        XCTAssertEqual(session.document.id, id)
        let shapeID = try session.addLayer(type: .shape, name: "Shape Layer")
        XCTAssertEqual(session.layers.count, 1)
        XCTAssertEqual(session.layers.first?.id, shapeID)
        XCTAssertTrue(session.canUndo)
        try session.undo()
        XCTAssertTrue(session.layers.isEmpty)
        try session.redo()
        XCTAssertEqual(session.layers.first?.id, shapeID)
        session.select(shapeID)
        let duplicateSource = try XCTUnwrap(session.layers.first)
        try session.duplicateSelected()
        XCTAssertEqual(session.layers.count, 2)
        XCTAssertEqual(Set(session.layers.map(\.id)).count, 2)
        XCTAssertEqual(duplicateSource.name, "Shape Layer")
        try session.rename(shapeID, to: "Renamed Shape")
        XCTAssertEqual(session.layers.first(where: { $0.id == shapeID })?.name, "Renamed Shape")
    }

    func testLayerAnchorPointDefaultsAndLegacyDecode() throws {
        let legacy = Data(#"{"opacity":1,"positionX":0,"positionY":0,"scaleX":1,"scaleY":1,"rotationDegrees":0,"keyframes":{}}"#.utf8)
        let decoded = try JSONDecoder().decode(LayerProperty.self, from: legacy)
        XCTAssertEqual(decoded.anchorPointX, 0.5)
        XCTAssertEqual(decoded.anchorPointY, 0.5)
    }

    func testCompositionSettingsCommandIsUndoableAndValidated() throws {
        let (project, compositionID, _) = try fixture()
        let engine = try EditingCommandEngine(document: project)
        let settings = CompositionSettings(width: 1280, height: 720, frameRate: try RationalFrameRate(60), durationFrames: 300)
        try engine.perform(.setCompositionSettings(compositionID: compositionID, settings: settings), label: "Composition Settings")
        XCTAssertEqual(engine.document.compositions[0].settings, settings)
        try engine.undo()
        XCTAssertEqual(engine.document.compositions[0].settings.width, 1920)
    }

    func testTimelineSnappingUsesNearestCandidateWithinThreshold() {
        XCTAssertEqual(TimelineSnapping.snappedFrame(97, candidates: [80, 100, 140], thresholdFrames: 5), 100)
        XCTAssertEqual(TimelineSnapping.snappedFrame(97, candidates: [80, 140], thresholdFrames: 5), 97)
        XCTAssertEqual(TimelineSnapping.snappedFrame(97, candidates: [95, 99], thresholdFrames: 5), 95)
    }

    @MainActor
    func testEditorSessionImportsMediaAsAssetBackedLayer() async throws {
        let id = UUID()
        let source = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".png")
        let png = Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+/l2sAAAAASUVORK5CYII=")!
        try png.write(to: source)
        defer { try? FileManager.default.removeItem(at: source) }
        let session = EditorSession(projectID: id, name: "Media Fixture", aspectRatio: "16:9", resolution: "720p", frameRate: 30)
        let layerID = try await session.importMedia(from: source)
        let layer = try XCTUnwrap(session.layers.first(where: { $0.id == layerID }))
        XCTAssertEqual(layer.type, .image)
        XCTAssertNotNil(layer.assetID)
        XCTAssertEqual(session.document.assets.count, 1)
        try await session.flush()
        let recovered = try XCTUnwrap(LumaProjectPackageStore().recoverableProjects().first(where: { $0.id == id }))
        XCTAssertEqual(recovered.assets.count, 1)
        XCTAssertEqual(recovered.compositions.first?.layers.first?.assetID, layer.assetID)
    }

    func testProjectRenameCommandRejectsEmptyNamesAndIsUndoable() throws {
        let (project, _, _) = try fixture()
        let engine = try EditingCommandEngine(document: project)
        try engine.perform(.renameProject(name: "Renamed"), label: "Rename Project")
        XCTAssertEqual(engine.document.name, "Renamed")
        try engine.undo()
        XCTAssertEqual(engine.document.name, "Test Project")
        XCTAssertThrowsError(try engine.perform(.renameProject(name: "   ")))
    }

    func testRationalFrameRateNormalizesAndConvertsFrames() throws {
        let rate = try RationalFrameRate(60_000, 2_002)
        XCTAssertEqual(rate.numerator, 30_000)
        XCTAssertEqual(rate.denominator, 1_001)
        let time = try FrameTimebase.time(forFrame: 30_000, at: rate)
        XCTAssertEqual(time.value, 30_030_000)
        XCTAssertEqual(time.timescale, 30_000)
        XCTAssertEqual(try FrameTimebase.frame(for: time, at: rate), 30_000)
    }

    func testFrameConversionRejectsOverflowAndInvalidRate() throws {
        XCTAssertThrowsError(try RationalFrameRate(0))
        let slowRate = try RationalFrameRate(1, 2)
        XCTAssertThrowsError(try FrameTimebase.time(forFrame: Int64.max, at: slowRate))

        let fastRate = try RationalFrameRate(2)
        let maximumTime = try RationalTime(value: Int64.max, timescale: 1)
        XCTAssertThrowsError(try FrameTimebase.frame(for: maximumTime, at: fastRate))
    }

    func testTimelineViewportCoordinateRoundTripAndAnchoredZoom() throws {
        let viewport = try TimelineViewport(originFrame: 120, pointsPerFrame: 2, width: 600)
        XCTAssertEqual(viewport.frame(forX: viewport.x(forFrame: 240)), 240, accuracy: 0.0001)
        let anchor = 210.0
        let before = viewport.frame(forX: anchor)
        let zoomed = try viewport.zoomed(by: 2, anchoredAtX: anchor)
        XCTAssertEqual(zoomed.frame(forX: anchor), before, accuracy: 0.0001)
    }

    func testTrimmingIsSourceBoundedAndFrameAccurate() throws {
        let (_, _, layerID) = try fixture()
        let layer = TimelineLayer(id: layerID, name: "Clip", type: .video, order: 0,
                                  startFrame: 20, sourceInFrame: 5, sourceOutFrame: 80,
                                  sourceDurationFrames: 80)
        let trimmed = try TimelineEditing.trimStart(layer, toTimelineFrame: 30)
        XCTAssertEqual(trimmed.sourceInFrame, 15)
        XCTAssertEqual(trimmed.endFrame, layer.endFrame)
        XCTAssertThrowsError(try TimelineEditing.trimEnd(layer, toTimelineFrame: 200))
    }

    func testSplitPreservesSourceAndTimelineContinuity() throws {
        let layer = TimelineLayer(name: "Clip", type: .video, order: 0,
                                  startFrame: 10, sourceInFrame: 5, sourceOutFrame: 105,
                                  sourceDurationFrames: 120)
        let (left, right) = try TimelineEditing.split(layer, atTimelineFrame: 60)
        XCTAssertEqual(left.endFrame, 60)
        XCTAssertEqual(right.startFrame, 60)
        XCTAssertEqual(left.sourceOutFrame, right.sourceInFrame)
        XCTAssertNotEqual(left.id, right.id)
    }

    func testProjectValidatorRejectsInvalidLayerSourceRange() throws {
        let (project, compositionID, _) = try fixture()
        var invalid = project
        invalid.compositions[0].layers[0].sourceOutFrame = 500
        XCTAssertThrowsError(try ProjectValidator.validate(invalid)) { error in
            XCTAssertEqual(error as? ProjectValidationError, .invalidLayerTiming(invalid.compositions[0].layers[0].id))
        }
        XCTAssertEqual(invalid.compositions[0].id, compositionID)
    }

    func testProjectValidatorDetectsPrecompositionCycles() throws {
        let firstID = UUID()
        let secondID = UUID()
        let firstLayer = TimelineLayer(name: "B", type: .precomposition, order: 0,
                                       sourceOutFrame: 10, precompositionID: secondID)
        let secondLayer = TimelineLayer(name: "A", type: .precomposition, order: 0,
                                        sourceOutFrame: 10, precompositionID: firstID)
        let first = Composition(id: firstID, name: "A", settings: CompositionSettings(durationFrames: 30), layers: [firstLayer])
        let second = Composition(id: secondID, name: "B", settings: CompositionSettings(durationFrames: 30), layers: [secondLayer])
        let project = LumaProjectModel(name: "Cycle", compositions: [first, second])
        XCTAssertThrowsError(try ProjectValidator.validate(project)) { error in
            XCTAssertEqual(error as? ProjectValidationError, .compositionCycle)
        }
    }

    func testEditingTransactionsUndoRedoAndRollback() throws {
        let (project, compositionID, layerID) = try fixture()
        let engine = try EditingCommandEngine(document: project)
        try engine.performTransaction([
            .renameLayer(compositionID: compositionID, layerID: layerID, name: "Renamed"),
            .setProperty(compositionID: compositionID, layerID: layerID, key: .opacity, value: 0.5)
        ], label: "Rename and adjust")
        XCTAssertEqual(engine.document.compositions[0].layers[0].name, "Renamed")
        XCTAssertEqual(engine.document.compositions[0].layers[0].properties.opacity, 0.5)
        XCTAssertTrue(engine.canUndo)
        try engine.undo()
        XCTAssertEqual(engine.document.compositions[0].layers[0].name, "Video")
        try engine.redo()
        XCTAssertEqual(engine.document.compositions[0].layers[0].name, "Renamed")

        let revision = engine.revision
        XCTAssertThrowsError(try engine.performTransaction([
            .renameLayer(compositionID: compositionID, layerID: layerID, name: "Should Roll Back"),
            .setProperty(compositionID: compositionID, layerID: layerID, key: .opacity, value: 4)
        ]))
        XCTAssertEqual(engine.revision, revision)
        XCTAssertEqual(engine.document.compositions[0].layers[0].name, "Renamed")
    }

    func testEditingSplitAndDuplicateMaintainUniqueLayerIDsAndOrder() throws {
        let (project, compositionID, layerID) = try fixture()
        let engine = try EditingCommandEngine(document: project)
        try engine.perform(.splitLayer(compositionID: compositionID, layerID: layerID, atFrame: 50))
        try engine.perform(.duplicateLayer(compositionID: compositionID, layerID: layerID))
        let layers = engine.document.compositions[0].layers
        XCTAssertEqual(Set(layers.map(\.id)).count, layers.count)
        XCTAssertEqual(Set(layers.map(\.order)).count, layers.count)
        XCTAssertEqual(layers.count, 3)
    }

    func testRemovingLayerPreservesExistingTimelineOrder() throws {
        let first = TimelineLayer(name: "First", type: .video, order: 0, sourceOutFrame: 20)
        let second = TimelineLayer(name: "Second", type: .video, order: 1, sourceOutFrame: 20)
        let removed = TimelineLayer(name: "Remove", type: .video, order: 2, sourceOutFrame: 20)
        let compositionID = UUID()
        let composition = Composition(id: compositionID, name: "Main",
                                      settings: CompositionSettings(durationFrames: 100),
                                      layers: [second, removed, first])
        let engine = try EditingCommandEngine(document: LumaProjectModel(name: "Order", compositions: [composition]))
        try engine.perform(.removeLayer(compositionID: compositionID, layerID: removed.id))
        XCTAssertEqual(engine.document.compositions[0].orderedLayers.map(\.name), ["First", "Second"])
        XCTAssertEqual(engine.document.compositions[0].orderedLayers.map(\.order), [0, 1])
    }

    func testProjectValidatorRejectsParentLayerCycles() throws {
        let firstID = UUID()
        let secondID = UUID()
        let first = TimelineLayer(id: firstID, name: "First", type: .null, order: 0,
                                  sourceOutFrame: 20, parentLayerID: secondID)
        let second = TimelineLayer(id: secondID, name: "Second", type: .null, order: 1,
                                   sourceOutFrame: 20, parentLayerID: firstID)
        let composition = Composition(name: "Main", settings: CompositionSettings(durationFrames: 100),
                                      layers: [first, second])
        let project = LumaProjectModel(name: "Parent Cycle", compositions: [composition])
        XCTAssertThrowsError(try ProjectValidator.validate(project)) { error in
            XCTAssertEqual(error as? ProjectValidationError, .parentLayerCycle)
        }
    }

    func testLayerCommandsPreserveTrackMembership() throws {
        let (base, compositionID, layerID) = try fixture()
        var project = base
        project.compositions[0].tracks = [TimelineTrack(name: "Video Track", order: 0, layerIDs: [layerID])]
        let engine = try EditingCommandEngine(document: project)
        try engine.perform(.splitLayer(compositionID: compositionID, layerID: layerID, atFrame: 50))
        var members = engine.document.compositions[0].tracks[0].layerIDs
        XCTAssertEqual(members.count, 2)
        let splitCopyID = members[1]
        try engine.perform(.duplicateLayer(compositionID: compositionID, layerID: layerID))
        members = engine.document.compositions[0].tracks[0].layerIDs
        XCTAssertEqual(members.count, 3)
        let duplicateID = try XCTUnwrap(members.last)
        try engine.perform(.removeLayer(compositionID: compositionID, layerID: duplicateID))
        XCTAssertEqual(engine.document.compositions[0].tracks[0].layerIDs.count, 2)
        XCTAssertTrue(engine.document.compositions[0].layers.contains(where: { $0.id == splitCopyID }))
    }

    func testLumapjfPackageRoundTripAndAssetPortability() throws {
        let (base, _, _) = try fixture()
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: root) }
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        let media = root.appendingPathComponent("source.mov")
        try Data([0, 1, 2, 3]).write(to: media)
        var project = base
        let asset = MediaAsset(relativePath: "external/source.mov", mediaType: .video)
        project.assets = [asset]
        project.compositions[0].layers[0].assetID = asset.id
        let package = root.appendingPathComponent("Project.lumapjf", isDirectory: true)
        let store = LumaProjectPackageStore()
        let saved = try store.save(project, mediaFiles: [asset.id: media], to: package)
        let reopened = try store.open(from: package)
        XCTAssertEqual(reopened.id, saved.id)
        XCTAssertEqual(reopened.compositions, saved.compositions)
        XCTAssertEqual(reopened.assets.first?.relativePath, "Assets/\(asset.id.uuidString).mov")
        XCTAssertTrue(FileManager.default.fileExists(atPath: package.appendingPathComponent(reopened.assets[0].relativePath).path))
        var updated = saved
        updated.name = "Updated Project"
        _ = try store.save(updated, to: package)
        XCTAssertEqual(try store.open(from: package).name, "Updated Project")
    }

    func testLumapjfRejectsMalformedAndUnsupportedProjects() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let package = root.appendingPathComponent("Broken.lumapjf", isDirectory: true)
        try FileManager.default.createDirectory(at: package, withIntermediateDirectories: true)
        let validProject = try fixture().0
        try JSONEncoder().encode(ProjectPackageManifest(project: validProject)).write(to: package.appendingPathComponent("manifest.json"))
        try Data("not-json".utf8).write(to: package.appendingPathComponent("project.json"))
        XCTAssertThrowsError(try LumaProjectPackageStore().open(from: package))
    }

    func testMetadataExportDocumentRetainsPayload() {
        let payload = Data("[{\"name\":\"Project\"}]".utf8)
        let document = LumaProjectDocument(data: payload)
        XCTAssertEqual(document.data, payload)
        XCTAssertEqual(LumaProjectDocument.readableContentTypes.count, 2)
    }

    func testProjectFactoryCreatesValidatedComposition() throws {
        let settings = CompositionSettings(width: 1280, height: 720, frameRate: try RationalFrameRate(24), durationFrames: 240)
        let project = try LumaProjectFactory.create(name: "  New Project  ", settings: settings)
        XCTAssertEqual(project.name, "New Project")
        XCTAssertEqual(project.compositions.count, 1)
        XCTAssertEqual(project.defaultCompositionID, project.compositions[0].id)
        XCTAssertEqual(project.compositions[0].settings, settings)
    }

    func testValidatorRejectsUnsupportedSchemaVersion() throws {
        var project = try fixture().0
        project.schemaVersion = LumaProjectModel.currentSchemaVersion + 1
        XCTAssertThrowsError(try ProjectValidator.validate(project)) { error in
            XCTAssertEqual(error as? ProjectValidationError, .unsupportedSchema(project.schemaVersion))
        }
    }

    func testPackageMigratesVersionZeroDocument() throws {
        let (project, _, _) = try fixture()
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: root) }
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        let package = root.appendingPathComponent("Migration.lumapjf", isDirectory: true)
        let store = LumaProjectPackageStore()
        try store.save(project, to: package)

        let projectURL = package.appendingPathComponent("project.json")
        var projectObject = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(contentsOf: projectURL)) as? [String: Any])
        projectObject["schemaVersion"] = 0
        try JSONSerialization.data(withJSONObject: projectObject, options: [.sortedKeys]).write(to: projectURL)

        let manifestURL = package.appendingPathComponent("manifest.json")
        var manifestObject = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(contentsOf: manifestURL)) as? [String: Any])
        manifestObject["schemaVersion"] = 0
        try JSONSerialization.data(withJSONObject: manifestObject, options: [.sortedKeys]).write(to: manifestURL)

        let reopened = try store.open(from: package)
        XCTAssertEqual(reopened.schemaVersion, LumaProjectModel.currentSchemaVersion)
        XCTAssertEqual(reopened.id, project.id)
    }

    func testCABIFrameConversionAndInvalidArguments() {
        var value: Int64 = 0
        var scale: Int32 = 0
        XCTAssertEqual(luma_engine_frame_to_time(90, 30, 1, &value, &scale), LUMA_ENGINE_OK)
        XCTAssertEqual(value, 90)
        XCTAssertEqual(scale, 30)
        XCTAssertEqual(luma_engine_frame_to_time(-1, 30, 1, &value, &scale), LUMA_ENGINE_INVALID_ARGUMENT)
        XCTAssertEqual(luma_engine_frame_to_time(90, 30, 1, nil, &scale), LUMA_ENGINE_INVALID_ARGUMENT)
        XCTAssertEqual(luma_engine_frame_to_time(Int64.max, 30, 2, &value, &scale), LUMA_ENGINE_INVALID_ARGUMENT)
    }

    func testCABIEngineHandleCanBeCreatedAndDestroyedRepeatedly() {
        for _ in 0..<100 {
            let handle = luma_engine_create()
            XCTAssertNotNil(handle)
            if let handle { luma_engine_destroy(handle) }
        }
    }

    @MainActor
    func testProjectBackupExportsReadableJSONAndRestoresProjects() throws {
        let defaults = UserDefaults.standard
        let originalData = defaults.data(forKey: "luma.projects.v2")
        let originalLegacyData = defaults.data(forKey: "luma.projects.v1")
        defer {
            defaults.set(originalData, forKey: "luma.projects.v2")
            defaults.set(originalLegacyData, forKey: "luma.projects.v1")
        }

        defaults.removeObject(forKey: "luma.projects.v2")
        defaults.removeObject(forKey: "luma.projects.v1")
        let store = ProjectStore()
        let project = store.create(
            name: "Backup Fixture",
            aspectRatio: "16:9",
            resolution: "1080p",
            frameRate: 30
        )

        let backup = try store.exportData()
        let json = try XCTUnwrap(String(data: backup, encoding: .utf8))
        XCTAssertTrue(json.contains("Backup Fixture"))
        XCTAssertFalse(json.hasPrefix("LUMABAK1"))

        try store.restore(from: Data("[]".utf8))
        XCTAssertTrue(store.projects.isEmpty)

        try store.restore(from: backup)
        XCTAssertEqual(store.projects, [project])
    }

    func testProjectFileNamesUseProjectNameAndStripPathSeparators() {
        XCTAssertEqual(LumaProjectFileNaming.fileName(for: "  My/Project: Edit  "), "My-Project- Edit.lumapjf")
        XCTAssertEqual(LumaProjectFileNaming.fileName(for: "..."), "Luma_Project.lumapjf")
    }

    @MainActor
    func testProjectStoreAddsIncrementingSuffixForDuplicateNames() {
        let defaults = UserDefaults.standard
        defaults.removeObject(forKey: "luma.projects.v2")
        defaults.removeObject(forKey: "luma.projects.v1")
        defer {
            defaults.removeObject(forKey: "luma.projects.v2")
            defaults.removeObject(forKey: "luma.projects.v1")
        }
        let store = ProjectStore()
        XCTAssertEqual(store.create(name: "New Project", aspectRatio: "16:9", resolution: "1080p", frameRate: 30).name, "New Project")
        XCTAssertEqual(store.create(name: "New Project", aspectRatio: "16:9", resolution: "1080p", frameRate: 30).name, "New Project 1")
        XCTAssertEqual(store.create(name: "New Project 1", aspectRatio: "16:9", resolution: "1080p", frameRate: 30).name, "New Project 1 1")
        XCTAssertEqual(store.create(name: "New Project", aspectRatio: "16:9", resolution: "1080p", frameRate: 30).name, "New Project 2")
    }

    func testTextAndShapeLayerContentPersistsAndValidates() throws {
        let text = TimelineLayer(
            name: "Title", type: .text, order: 0, sourceOutFrame: 120,
            content: LayerContent(text: TextLayerContent(
                text: "Luma", fontName: "Helvetica Neue", fontSize: 96,
                color: RGBAColor(red: 1, green: 0.8, blue: 0.2), alignment: .center
            ))
        )
        let shape = TimelineLayer(
            name: "Rounded Rectangle", type: .shape, order: 1, sourceOutFrame: 120,
            content: LayerContent(shape: ShapeLayerContent(
                kind: .roundedRectangle,
                fill: RGBAColor(red: 0.1, green: 0.4, blue: 0.9),
                stroke: RGBAColor(red: 1, green: 1, blue: 1),
                strokeWidth: 4, cornerRadius: 32
            ))
        )
        let project = LumaProjectModel(
            name: "Content",
            compositions: [Composition(name: "Main", settings: CompositionSettings(durationFrames: 120), layers: [text, shape])]
        )
        try ProjectValidator.validate(project)
        let decoded = try JSONDecoder().decode(LumaProjectModel.self, from: JSONEncoder().encode(project))
        XCTAssertEqual(decoded.compositions[0].layers[0].content?.text?.text, "Luma")
        XCTAssertEqual(decoded.compositions[0].layers[1].content?.shape?.kind, .roundedRectangle)
        XCTAssertEqual(decoded.compositions[0].layers[1].content?.shape?.strokeWidth, 4)
    }

    func testTextContentCommandsAreUndoableAndValidated() throws {
        let layer = TimelineLayer(name: "Text", type: .text, order: 0, sourceOutFrame: 60,
                                  content: LayerContent(text: TextLayerContent()))
        let composition = Composition(name: "Main", settings: CompositionSettings(durationFrames: 60), layers: [layer])
        let engine = try EditingCommandEngine(document: LumaProjectModel(name: "Content Commands", compositions: [composition]))
        let edited = LayerContent(text: TextLayerContent(text: "Editable title", fontSize: 128))
        try engine.perform(.setLayerContent(compositionID: composition.id, layerID: layer.id, content: edited), label: "Edit Text")
        XCTAssertEqual(engine.document.compositions[0].layers[0].content?.text?.text, "Editable title")
        try engine.undo()
        XCTAssertEqual(engine.document.compositions[0].layers[0].content?.text?.text, "Text")
        XCTAssertThrowsError(try engine.perform(.setLayerContent(
            compositionID: composition.id, layerID: layer.id,
            content: LayerContent(text: TextLayerContent(fontSize: .infinity))
        )))
    }


    func testProjectValidatorRejectsRendererImpossibleDimensionsAndFrameRates() throws {
        let base = try fixture().0
        var oversized = base
        oversized.compositions[0].settings.width = 16_385
        XCTAssertThrowsError(try ProjectValidator.validate(oversized)) { error in
            XCTAssertEqual(error as? ProjectValidationError, .invalidResolution)
        }

        var excessiveRate = base
        excessiveRate.compositions[0].settings.frameRate = try RationalFrameRate(300)
        XCTAssertThrowsError(try ProjectValidator.validate(excessiveRate)) { error in
            XCTAssertEqual(error as? ProjectValidationError, .invalidFrameRate)
        }
    }


    @MainActor
    func testEditorSessionExplicitSaveReloadsProjectWithoutRecoveryPrompt() async throws {
        let id = UUID()
        let session = EditorSession(
            projectID: id, name: "Saved Session", aspectRatio: "16:9", resolution: "720p", frameRate: 30
        )
        let layerID = try session.addLayer(type: .text, name: "Saved Title")
        let savedURL = try await session.saveProject()
        defer {
            try? FileManager.default.removeItem(at: savedURL)
            try? LumaProjectPackageStore().deleteAutosave(for: id)
        }

        XCTAssertFalse(session.isDirty)
        XCTAssertTrue(FileManager.default.fileExists(atPath: savedURL.appendingPathComponent("project.json").path))
        let reopened = EditorSession(
            projectID: id, name: "Metadata Name", aspectRatio: "1:1", resolution: "480p", frameRate: 24
        )
        XCTAssertNil(reopened.recoveryCandidate)
        XCTAssertFalse(reopened.isDirty)
        XCTAssertEqual(reopened.document.name, "Saved Session")
        XCTAssertEqual(reopened.layers.first?.id, layerID)
        XCTAssertEqual(reopened.savedPackageURL, savedURL)
    }

    @MainActor
    func testEditorSessionOffersRecoveryAndCanDiscardAutosave() async throws {
        let id = UUID()
        let first = EditorSession(
            projectID: id, name: "Recovery Session", aspectRatio: "16:9", resolution: "720p", frameRate: 30
        )
        _ = try first.addLayer(type: .shape, name: "Recovered Shape")
        try await first.flush()
        defer { try? LumaProjectPackageStore().deleteAutosave(for: id) }

        let reopened = EditorSession(
            projectID: id, name: "Recovery Session", aspectRatio: "16:9", resolution: "720p", frameRate: 30
        )
        XCTAssertNotNil(reopened.recoveryCandidate)
        XCTAssertTrue(reopened.layers.isEmpty)
        try await reopened.discardRecovery()
        XCTAssertNil(reopened.recoveryCandidate)
        XCTAssertTrue(reopened.layers.isEmpty)
        XCTAssertFalse(try LumaProjectPackageStore().recoverableProjects().contains(where: { $0.id == id }))
    }


    @MainActor
    func testEmptyNewProjectDoesNotCreateRecoverySnapshotOnClose() async throws {
        let id = UUID()
        let session = EditorSession(
            projectID: id, name: "Empty Session", aspectRatio: "16:9", resolution: "720p", frameRate: 30
        )
        try await session.flush()
        defer { try? LumaProjectPackageStore().deleteAutosave(for: id) }
        XCTAssertFalse(try LumaProjectPackageStore().recoverableProjects().contains(where: { $0.id == id }))
    }

}
