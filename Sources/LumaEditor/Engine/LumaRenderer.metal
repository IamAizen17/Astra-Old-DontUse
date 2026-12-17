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
        float2(-0.5, -0.5), float2(0.5, -0.5), float2(-0.5, 0.5),
        float2(-0.5, 0.5), float2(0.5, -0.5), float2(0.5, 0.5)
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
