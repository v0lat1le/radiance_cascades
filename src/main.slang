#include <NoGraphicsAPI/shader.slang>

#include "shared_types.h"


GPU_ROOT(CascadeData, cascade_data);


static const float2 positions[] = {
    float2(-1.0f, -3.0f),
    float2(3.0f, 1.0f),
    float2(-1.0f, 1.0f)
};

struct VertexOutput {
    float4 position: SV_Position;
    float2 uv: TEXCOORD0;
};

[shader("vertex")]
VertexOutput main_vertex(uint vertex_index: SV_VertexID) {
    VertexOutput output;
    output.position = float4(positions[vertex_index], 0.0f, 1.0f);
    output.uv = positions[vertex_index]*0.5+0.5;
    return output;
}

[shader("fragment")]
float4 main_fragment(VertexOutput input): SV_Target0 {
    const uint geometry_index = cascade_data.texture_indices & 0xFF;
    const uint cascade_index = (cascade_data.texture_indices >> 8) & 0xFF;
    Texture2D<float4> geometry = gpu_texture<Texture2D<float4>>(geometry_index);
    Texture2D<float3> cascade0 = gpu_texture<Texture2D<float3>>(cascade_index);
    SamplerState nearest = gpu_sampler(0);

    float2 cascade0_size;
    cascade0.GetDimensions(cascade0_size.x, cascade0_size.y);

    const float2 cascade0_extents = float2(cascade_data.width1, cascade_data.height1);
    const uint3 cascade0_coords = uint3(uint2(input.uv*cascade0_extents), 0);
    const float3 fluenence = cascade0.Load(cascade0_coords);
    const float4 sample_value = geometry.Sample(nearest, input.uv);
    return float4(sample_value.rgb + (1.0-sample_value.a)*fluenence, sample_value.a);
}