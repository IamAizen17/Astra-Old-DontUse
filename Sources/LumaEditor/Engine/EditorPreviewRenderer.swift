import AVFoundation
import Combine
import Metal
import SwiftUI
import UIKit

private final class MetalTextureBox: NSObject {
    let texture: MTLTexture
    init(_ texture: MTLTexture) { self.texture = texture }
}

@MainActor
public final class EditorPreviewRenderer: ObservableObject {
    private struct RenderRequest {
        let project: LumaProjectModel
        let assetURLs: [UUID: URL]
        let frame: Int64
        let transformOverrides: [UUID: CGPoint]
    }
    @Published public private(set) var metalRenderer: MetalCompositionRenderer?
    @Published public private(set) var errorMessage: String?
    @Published public private(set) var waveforms: [UUID: [Float]] = [:]
    @Published public private(set) var layerSizes: [UUID: CGSize] = [:]
    private let decoder = VideoFrameDecoder()
    private let audioPlayback = AudioTimelinePlayback()
    private let textureCache = NSCache<NSString, MetalTextureBox>()
    private var updateTask: Task<Void, Never>?
    private var generation = UUID()
    private var isRendering = false
    private var pendingRequest: RenderRequest?
    private var interactiveTransformOverrides: [UUID: CGPoint] = [:]
    private var lastRequest: RenderRequest?
    private var waveformAttemptedIDs = Set<UUID>()

    public init() {
        textureCache.totalCostLimit = 96 * 1_024 * 1_024
        metalRenderer = try? MetalCompositionRenderer()
    }

    public func render(
        project: LumaProjectModel,
        assetURLs: [UUID: URL],
        frame: Int64
    ) {
        let request = RenderRequest(project: project, assetURLs: assetURLs, frame: frame, transformOverrides: interactiveTransformOverrides)
        lastRequest = request
        guard !isRendering else {
            pendingRequest = request
            return
        }
        startRendering(request)
    }

    private func startRendering(_ request: RenderRequest) {
        guard let renderer = metalRenderer,
              let composition = request.project.compositions.first(where: { $0.id == request.project.defaultCompositionID }) ?? request.project.compositions.first else {
            errorMessage = "Metal preview is unavailable on this device."
            return
        }
        let settings = composition.settings
        loadAudioWaveforms(for: composition, assetURLs: request.assetURLs)
        renderer.setCompositionSize(CGSize(width: CGFloat(settings.width), height: CGFloat(settings.height)))
        renderer.setBackgroundColor(settings.background)
        do {
            try renderer.validate(settings)
        } catch {
            errorMessage = "This composition exceeds the current GPU texture or memory limits."
            renderer.setLayers([])
            return
        }

        isRendering = true
        let token = UUID()
        generation = token
        errorMessage = nil
        updateTask = Task { [weak self] in
            guard let self else { return }
            defer { self.finishRendering(token: token) }
            var renderLayers: [MetalRenderLayer] = []
            var firstLayerError: String?
            let activeVideoURLs = Set(composition.orderedLayers.compactMap { layer -> URL? in
                guard layer.type == .video, request.frame >= layer.startFrame, request.frame < layer.endFrame,
                      let assetID = layer.assetID else { return nil }
                return request.assetURLs[assetID]
            })
            await self.decoder.retainOnly(activeVideoURLs)
            for layer in composition.orderedLayers where layer.isVisible &&
                request.frame >= layer.startFrame && request.frame < layer.endFrame && layer.type != .audio {
                guard !Task.isCancelled, self.generation == token else { return }
                var displayLayer = layer
                if let offset = request.transformOverrides[layer.id] {
                    displayLayer.properties.positionX += Double(offset.x)
                    displayLayer.properties.positionY += Double(offset.y)
                }
                do {
                    switch layer.type {
                    case .image:
                        guard let assetID = layer.assetID, let url = request.assetURLs[assetID] else { continue }
                        let key = "image:\(assetID.uuidString)" as NSString
                        let texture: MTLTexture
                        if let cached = self.textureCache.object(forKey: key) {
                            texture = cached.texture
                        } else {
                            texture = try renderer.loadTexture(from: url)
                            self.textureCache.setObject(
                                MetalTextureBox(texture),
                                forKey: key,
                                cost: texture.width * texture.height * 4
                            )
                        }
                        renderLayers.append(MetalRenderLayer(
                            layer: displayLayer,
                            texture: texture,
                            size: Self.fittedSize(texture: texture, composition: settings)
                        ))
                    case .video:
                        guard let assetID = layer.assetID, let url = request.assetURLs[assetID] else { continue }
                        let sourceFrame = layer.sourceInFrame + (request.frame - layer.startFrame)
                        let rate = settings.frameRate
                        let scaledFrame = sourceFrame.multipliedReportingOverflow(by: Int64(rate.denominator))
                        guard !scaledFrame.overflow else { continue }
                        let time = CMTime(value: scaledFrame.partialValue, timescale: rate.numerator)
                        let pixelBuffer = try await self.decoder.decodeFrame(from: url, at: time)
                        guard !Task.isCancelled, self.generation == token else { return }
                        let pixelTexture = try renderer.texture(from: pixelBuffer)
                        renderLayers.append(MetalRenderLayer(
                            layer: displayLayer,
                            pixelBufferTexture: pixelTexture,
                            size: Self.fittedSize(texture: pixelTexture.texture, composition: settings)
                        ))
                    case .shape:
                        let content = layer.content?.shape ?? ShapeLayerContent()
                        let key = "shape:\(layer.id.uuidString):\(Self.signature(content))" as NSString
                        let texture: MTLTexture
                        if let cached = self.textureCache.object(forKey: key) {
                            texture = cached.texture
                        } else {
                            let image = LayerContentTextureFactory.shapeImage(content)
                            guard let cgImage = image.cgImage else { continue }
                            texture = try renderer.loadTexture(from: cgImage)
                            self.textureCache.setObject(MetalTextureBox(texture), forKey: key, cost: texture.width * texture.height * 4)
                        }
                        renderLayers.append(MetalRenderLayer(layer: displayLayer, texture: texture, size: CGSize(width: 420, height: 420)))
                    case .text:
                        let content = layer.content?.text ?? TextLayerContent(text: layer.name)
                        let key = "text:\(layer.id.uuidString):\(Self.signature(content))" as NSString
                        let texture: MTLTexture
                        if let cached = self.textureCache.object(forKey: key) {
                            texture = cached.texture
                        } else {
                            let image = LayerContentTextureFactory.textImage(content)
                            guard let cgImage = image.cgImage else { continue }
                            texture = try renderer.loadTexture(from: cgImage)
                            self.textureCache.setObject(MetalTextureBox(texture), forKey: key, cost: texture.width * texture.height * 4)
                        }
                        renderLayers.append(MetalRenderLayer(layer: displayLayer, texture: texture, size: CGSize(width: 900, height: 450)))
                    default:
                        continue
                    }
                } catch {
                    if firstLayerError == nil {
                        firstLayerError = "A layer could not be decoded: \(error.localizedDescription)"
                    }
                }
            }
            guard !Task.isCancelled, self.generation == token else { return }
            renderer.setLayers(renderLayers)
            self.errorMessage = firstLayerError
        }
    }

    public func setInteractiveTransformOverride(_ layerID: UUID, deltaX: Double, deltaY: Double) {
        interactiveTransformOverrides[layerID] = CGPoint(x: deltaX, y: deltaY)
        guard let lastRequest else { return }
        render(project: lastRequest.project, assetURLs: lastRequest.assetURLs, frame: lastRequest.frame)
    }

    public func clearInteractiveTransformOverride(_ layerID: UUID) {
        guard interactiveTransformOverrides.removeValue(forKey: layerID) != nil,
              let lastRequest else { return }
        render(project: lastRequest.project, assetURLs: lastRequest.assetURLs, frame: lastRequest.frame)
    }

    private func finishRendering(token: UUID) {
        guard generation == token else { return }
        isRendering = false
        updateTask = nil
        if let next = pendingRequest {
            pendingRequest = nil
            startRendering(next)
        }
    }

    private func loadAudioWaveforms(for composition: Composition, assetURLs: [UUID: URL]) {
        for layer in composition.layers where layer.type == .audio {
            guard waveforms[layer.id] == nil,
                  !waveformAttemptedIDs.contains(layer.id),
                  let assetID = layer.assetID,
                  let url = assetURLs[assetID] else { continue }
            waveformAttemptedIDs.insert(layer.id)
            Task.detached(priority: .utility) { [weak self] in
                let result = try? AudioWaveformAnalyzer.envelope(from: url)
                await MainActor.run {
                    guard let self else { return }
                    if let result { self.waveforms[layer.id] = result }
                }
            }
        }
    }

    public func validate(_ settings: CompositionSettings) throws {
        guard let metalRenderer else { throw MetalRendererError.deviceUnavailable }
        try metalRenderer.validate(settings)
    }

    public func playAudio(project: LumaProjectModel, assetURLs: [UUID: URL], frame: Int64) {
        audioPlayback.play(project: project, assetURLs: assetURLs, frame: frame)
    }

    public func pauseAudio() { audioPlayback.pause() }

    public func stopAudio() { audioPlayback.stop() }

    public func updateAudio(project: LumaProjectModel, assetURLs: [UUID: URL], frame: Int64) {
        audioPlayback.update(project: project, assetURLs: assetURLs, frame: frame)
    }

    public func seekAudio(project: LumaProjectModel, assetURLs: [UUID: URL], frame: Int64) {
        audioPlayback.seek(project: project, assetURLs: assetURLs, frame: frame)
    }

    public func releaseTransientResources() {
        generation = UUID()
        updateTask?.cancel()
        updateTask = nil
        isRendering = false
        pendingRequest = nil
        interactiveTransformOverrides.removeAll()
        lastRequest = nil
        textureCache.removeAllObjects()
        layerSizes = [:]
        metalRenderer?.setLayers([])
        metalRenderer?.flushTextureCache()
        audioPlayback.stop()
        errorMessage = "Preview resources were released to reduce memory use. Scrub to rebuild the frame."
        Task { await decoder.clear() }
    }

    public func cancel() {
        generation = UUID()
        updateTask?.cancel()
        updateTask = nil
        isRendering = false
        pendingRequest = nil
        interactiveTransformOverrides.removeAll()
        lastRequest = nil
    }

    private static func fittedSize(texture: MTLTexture, composition: CompositionSettings) -> CGSize {
        let width = CGFloat(texture.width)
        let height = CGFloat(texture.height)
        let factor = min(1, CGFloat(composition.width) * 0.9 / width, CGFloat(composition.height) * 0.9 / height)
        return CGSize(width: width * factor, height: height * factor)
    }

    private static func signature<T: Encodable>(_ value: T) -> String {
        guard let data = try? JSONEncoder().encode(value) else { return UUID().uuidString }
        return data.base64EncodedString()
    }
}

private enum LayerContentTextureFactory {
    static func shapeImage(_ content: ShapeLayerContent) -> UIImage {
        let size = CGSize(width: 512, height: 512)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        return UIGraphicsImageRenderer(size: size, format: format).image { context in
            let bounds = CGRect(x: 8, y: 8, width: 496, height: 496)
            let path: UIBezierPath
            switch content.kind {
            case .rectangle:
                path = UIBezierPath(rect: bounds)
            case .roundedRectangle:
                path = UIBezierPath(roundedRect: bounds, cornerRadius: min(CGFloat(content.cornerRadius), 248))
            case .ellipse:
                path = UIBezierPath(ovalIn: bounds)
            case .line:
                path = UIBezierPath()
                path.move(to: CGPoint(x: bounds.minX, y: bounds.midY))
                path.addLine(to: CGPoint(x: bounds.maxX, y: bounds.midY))
            case .triangle, .polygon, .star:
                path = polygonPath(in: bounds, sides: content.kind == .triangle ? 3 : content.polygonSides, star: content.kind == .star)
            }
            path.lineJoinStyle = .round
            path.lineCapStyle = .round
            if content.kind != .line {
                UIColor(content.fill).setFill()
                path.fill()
            }
            if content.strokeWidth > 0 {
                UIColor(content.stroke).setStroke()
                path.lineWidth = CGFloat(content.strokeWidth)
                path.stroke()
            }
            context.cgContext.setAllowsAntialiasing(true)
            context.cgContext.setShouldAntialias(true)
        }
    }

    static func textImage(_ content: TextLayerContent) -> UIImage {
        let size = CGSize(width: 1024, height: 512)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        return UIGraphicsImageRenderer(size: size, format: format).image { _ in
            let paragraph = NSMutableParagraphStyle()
            switch content.alignment {
            case .leading: paragraph.alignment = .left
            case .center: paragraph.alignment = .center
            case .trailing: paragraph.alignment = .right
            }
            paragraph.lineBreakMode = .byWordWrapping
            let font = UIFont(name: content.fontName, size: CGFloat(content.fontSize)) ?? .systemFont(ofSize: CGFloat(content.fontSize))
            let attributes: [NSAttributedString.Key: Any] = [
                .font: font,
                .foregroundColor: UIColor(content.color),
                .paragraphStyle: paragraph
            ]
            let rect = CGRect(x: 16, y: 16, width: 992, height: 480)
            (content.text as NSString).draw(in: rect, withAttributes: attributes)
        }
    }

    private static func polygonPath(in bounds: CGRect, sides: Int, star: Bool) -> UIBezierPath {
        let path = UIBezierPath()
        let count = star ? sides * 2 : sides
        let center = CGPoint(x: bounds.midX, y: bounds.midY)
        let radius = min(bounds.width, bounds.height) * 0.48
        for index in 0..<count {
            let angle = Double(index) * .pi * 2 / Double(count) - .pi / 2
            let scale = star && index.isMultiple(of: 2) ? 1.0 : (star ? 0.45 : 1.0)
            let point = CGPoint(
                x: center.x + CGFloat(cos(angle) * Double(radius) * scale),
                y: center.y + CGFloat(sin(angle) * Double(radius) * scale)
            )
            if index == 0 { path.move(to: point) } else { path.addLine(to: point) }
        }
        path.close()
        return path
    }
}

private extension UIColor {
    convenience init(_ color: RGBAColor) {
        self.init(
            red: CGFloat(color.red),
            green: CGFloat(color.green),
            blue: CGFloat(color.blue),
            alpha: CGFloat(color.alpha)
        )
    }
}
