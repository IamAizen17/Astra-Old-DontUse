#include <metal_stdlib>
using namespace metal;

struct LumaVertexOut {
    float4 position [[position]];
    float2 textureCoordinate;
};

struct LumaLayerUniforms {
    float4x4 transform;
    float opacity;
};

vertex LumaVertexOut luma_vertex(
    uint vertexID [[vertex_id]],
    constant LumaLayerUniforms &uniforms [[buffer(0)]]
) {
    constexpr float2 positions[6] = {
        float2(-1, -1), float2(1, -1), float2(-1, 1),
        float2(-1, 1), float2(1, -1), float2(1, 1)
    };
    constexpr float2 coordinates[6] = {
        float2(0, 1), float2(1, 1), float2(0, 0),
        float2(0, 0), float2(1, 1), float2(1, 0)
    };
    LumaVertexOut output;
    output.position = uniforms.transform * float4(positions[vertexID], 0, 1);
    output.textureCoordinate = coordinates[vertexID];
    return output;
}

fragment float4 luma_fragment(
    LumaVertexOut input [[stage_in]],
    texture2d<float> source [[texture(0)]],
    constant LumaLayerUniforms &uniforms [[buffer(0)]]
) {
    constexpr sampler textureSampler(mag_filter::linear, min_filter::linear, address::clamp_to_edge);
    float4 color = source.sample(textureSampler, input.textureCoordinate);
    color.a *= uniforms.opacity;
    return color;
}

struct LumaWaveformParameters {
    uint chunkFrameCount;
    uint channelCount;
    uint bucketCount;
    uint totalFrameCount;
    uint globalStartFrame;
};

kernel void luma_waveform(
    const device float *samples [[buffer(0)]],
    device float *sumSquares [[buffer(1)]],
    device ulong *sampleCounts [[buffer(2)]],
    constant LumaWaveformParameters &parameters [[buffer(3)]],
    uint bucket [[thread_position_in_grid]]
) {
    if (bucket >= parameters.bucketCount) return;
    const ulong bucketStart = (ulong(bucket) * ulong(parameters.totalFrameCount)) / ulong(parameters.bucketCount);
    const ulong bucketEnd = (ulong(bucket + 1) * ulong(parameters.totalFrameCount)) / ulong(parameters.bucketCount);
    const ulong chunkStart = ulong(parameters.globalStartFrame);
    const ulong chunkEnd = chunkStart + ulong(parameters.chunkFrameCount);
    const ulong startFrame = max(bucketStart, chunkStart);
    const ulong endFrame = min(bucketEnd, chunkEnd);
    if (endFrame <= startFrame) {
        sumSquares[bucket] = 0.0;
        sampleCounts[bucket] = 0;
        return;
    }

    float sum = 0.0;
    for (ulong frame = startFrame; frame < endFrame; ++frame) {
        const uint localFrame = uint(frame - chunkStart);
        for (uint channel = 0; channel < parameters.channelCount; ++channel) {
            const float sample = samples[channel * parameters.chunkFrameCount + localFrame];
            sum += sample * sample;
        }
    }
    sumSquares[bucket] = sum;
    sampleCounts[bucket] = (endFrame - startFrame) * ulong(parameters.channelCount);
}
