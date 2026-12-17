import CoreVideo
import Metal
import MetalKit
import simd
import SwiftUI

public enum MetalRendererError: Error {
    case deviceUnavailable
    case commandQueueUnavailable
    case shaderLibraryUnavailable
    case pipelineCreationFailed
    case textureCreationFailed
}

public final class MetalPixelBufferTexture {
    public let texture: MTLTexture
    fileprivate let backing: CVMetalTexture

    fileprivate init(texture: MTLTexture, backing: CVMetalTexture) {
        self.texture = texture
        self.backing = backing
    }
}

public struct MetalRenderLayer {
    public let layer: TimelineLayer
    public let texture: MTLTexture
    private let pixelBufferBacking: MetalPixelBufferTexture?

    public init(layer: TimelineLayer, texture: MTLTexture) {
        self.layer = layer
        self.texture = texture
        pixelBufferBacking = nil
    }

    public init(layer: TimelineLayer, pixelBufferTexture: MetalPixelBufferTexture) {
        self.layer = layer
        texture = pixelBufferTexture.texture
        pixelBufferBacking = pixelBufferTexture
    }
}

private struct MetalLayerUniforms {
    var transform: simd_float4x4
    var opacity: Float
}

/// GPU compositor. Source frames are uploaded/wrapped as Metal textures and all layer
/// transforms, alpha blending, and final composition are executed by Metal.
public final class MetalCompositionRenderer: NSObject, MTKViewDelegate {
    public let device: MTLDevice
    private let commandQueue: MTLCommandQueue
    private let pipeline: MTLRenderPipelineState
    private let textureLoader: MTKTextureLoader
    private let textureCache: CVMetalTextureCache
    private let lock = NSLock()
    private var layers: [MetalRenderLayer] = []
    private var compositionSize = CGSize(width: 1080, height: 1920)

    public init(device: MTLDevice? = MTLCreateSystemDefaultDevice()) throws {
        guard let device else { throw MetalRendererError.deviceUnavailable }
        guard let queue = device.makeCommandQueue() else { throw MetalRendererError.commandQueueUnavailable }
        guard let library = device.makeDefaultLibrary(),
              let vertex = library.makeFunction(name: "luma_vertex"),
              let fragment = library.makeFunction(name: "luma_fragment") else {
            throw MetalRendererError.shaderLibraryUnavailable
        }
        let descriptor = MTLRenderPipelineDescriptor()
        descriptor.vertexFunction = vertex
        descriptor.fragmentFunction = fragment
        descriptor.colorAttachments[0].pixelFormat = .bgra8Unorm
        descriptor.colorAttachments[0].isBlendingEnabled = true
        descriptor.colorAttachments[0].rgbBlendOperation = .add
        descriptor.colorAttachments[0].alphaBlendOperation = .add
        descriptor.colorAttachments[0].sourceRGBBlendFactor = .sourceAlpha
        descriptor.colorAttachments[0].sourceAlphaBlendFactor = .one
        descriptor.colorAttachments[0].destinationRGBBlendFactor = .oneMinusSourceAlpha
        descriptor.colorAttachments[0].destinationAlphaBlendFactor = .oneMinusSourceAlpha
        do {
            pipeline = try device.makeRenderPipelineState(descriptor: descriptor)
        } catch {
            throw MetalRendererError.pipelineCreationFailed
        }
        var cache: CVMetalTextureCache?
        let status = CVMetalTextureCacheCreate(kCFAllocatorDefault, nil, device, nil, &cache)
        guard status == kCVReturnSuccess, let cache else { throw MetalRendererError.textureCreationFailed }
        self.device = device
        commandQueue = queue
        textureLoader = MTKTextureLoader(device: device)
        textureCache = cache
        super.init()
    }

    public func makeView() -> MTKView {
        let view = MTKView(frame: .zero, device: device)
        view.delegate = self
        view.framebufferOnly = true
        view.colorPixelFormat = .bgra8Unorm
        view.enableSetNeedsDisplay = false
        view.isPaused = false
        view.preferredFramesPerSecond = 60
        view.clearColor = MTLClearColorMake(0, 0, 0, 1)
        return view
    }

    public func setCompositionSize(_ size: CGSize) {
        guard size.width > 0, size.height > 0 else { return }
        lock.lock()
        compositionSize = size
        lock.unlock()
    }

    public func setLayers(_ newLayers: [MetalRenderLayer]) {
        lock.lock()
        layers = newLayers.sorted { $0.layer.order < $1.layer.order }
        lock.unlock()
    }

    public func loadTexture(from url: URL) throws -> MTLTexture {
        try textureLoader.newTexture(URL: url, options: [
            .SRGB: false,
            .textureStorageMode: MTLStorageMode.private.rawValue,
            .textureUsage: MTLTextureUsage.shaderRead.rawValue
        ])
    }

    public func texture(from pixelBuffer: CVPixelBuffer) throws -> MetalPixelBufferTexture {
        let width = CVPixelBufferGetWidth(pixelBuffer)
        let height = CVPixelBufferGetHeight(pixelBuffer)
        var cvTexture: CVMetalTexture?
        let status = CVMetalTextureCacheCreateTextureFromImage(
            kCFAllocatorDefault, textureCache, pixelBuffer, nil,
            .bgra8Unorm, width, height, 0, &cvTexture
        )
        guard status == kCVReturnSuccess,
              let cvTexture,
              let texture = CVMetalTextureGetTexture(cvTexture) else {
            throw MetalRendererError.textureCreationFailed
        }
        return texture
    }

    public func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

    public func draw(in view: MTKView) {
        guard let drawable = view.currentDrawable,
              let pass = view.currentRenderPassDescriptor,
              let commandBuffer = commandQueue.makeCommandBuffer(),
              let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: pass) else { return }

        lock.lock()
        let frameLayers = layers
        let size = compositionSize
        lock.unlock()

        encoder.setRenderPipelineState(pipeline)
        for item in frameLayers where item.layer.isVisible && item.layer.type != .audio {
            var uniforms = MetalLayerUniforms(
                transform: Self.transform(for: item.layer.properties, compositionSize: size),
                opacity: Float(item.layer.properties.opacity)
            )
            encoder.setVertexBytes(&uniforms, length: MemoryLayout<MetalLayerUniforms>.stride, index: 0)
            encoder.setFragmentBytes(&uniforms, length: MemoryLayout<MetalLayerUniforms>.stride, index: 0)
            encoder.setFragmentTexture(item.texture, index: 0)
            encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 6)
        }
        encoder.endEncoding()
        commandBuffer.present(drawable)
        commandBuffer.commit()
    }

    private static func transform(for properties: LayerProperty, compositionSize: CGSize) -> simd_float4x4 {
        let width = max(Float(compositionSize.width), 1)
        let height = max(Float(compositionSize.height), 1)
        let translation = SIMD3<Float>(
            Float(properties.positionX) * 2 / width,
            -Float(properties.positionY) * 2 / height,
            0
        )
        let anchor = SIMD3<Float>(
            (Float(properties.anchorPointX) - 0.5) * 2,
            (0.5 - Float(properties.anchorPointY)) * 2,
            0
        )
        let radians = Float(properties.rotationDegrees) * .pi / 180
        let rotation = simd_float4x4(columns: (
            SIMD4(cos(radians), sin(radians), 0, 0),
            SIMD4(-sin(radians), cos(radians), 0, 0),
            SIMD4(0, 0, 1, 0),
            SIMD4(0, 0, 0, 1)
        ))
        let scale = simd_float4x4(diagonal: SIMD4(Float(properties.scaleX), Float(properties.scaleY), 1, 1))
        return translationMatrix(translation) * translationMatrix(anchor) * rotation * scale * translationMatrix(-anchor)
    }

    private static func translationMatrix(_ value: SIMD3<Float>) -> simd_float4x4 {
        simd_float4x4(columns: (
            SIMD4(1, 0, 0, 0),
            SIMD4(0, 1, 0, 0),
            SIMD4(0, 0, 1, 0),
            SIMD4(value.x, value.y, value.z, 1)
        ))
    }
}

public struct MetalPreviewSurface: UIViewRepresentable {
    public let renderer: MetalCompositionRenderer

    public init(renderer: MetalCompositionRenderer) {
        self.renderer = renderer
    }

    public func makeUIView(context: Context) -> MTKView {
        renderer.makeView()
    }

    public func updateUIView(_ uiView: MTKView, context: Context) {}
}
