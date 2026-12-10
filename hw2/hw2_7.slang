StructuredBuffer<float3> vertices;
StructuredBuffer<float3> vertex_normals;
StructuredBuffer<float2> vertex_uvs;
uniform float4x4 MVP;
uniform float4x4 model_matrix;
uniform float3x3 normal_matrix; // inverse transpose of the top-left 3x3 above
uniform float3 light_dir;
uniform float3 light_color;
uniform float3 camera_position;
uniform float3 Ks;
uniform float exponent;
uniform int material_type;
Texture2D<float4> Kd_texture;
Texture2D<float4> sdf_texture;
SamplerState Kd_sampler;

// material_to_int_dict = {'default': 0, 'face': 1, 'eye': 2, 'hair': 3}

static const float SHADOW_STEP_THRESHOLD = 0.3f;
static const float3 SHADOW_COLOR = float3(0.9, 0.7, 0.7);
static const int DEFAULT_MATERIAL = 0;
static const int FACE_MATERIAL = 1;
static const int EYE_MATERIAL = 2;
static const int HAIR_MATERIAL = 3;

struct VertexOutput
{
    float4 position : SV_Position;
    float3 world_position : TEXCOORD0;
    float3 world_normal : TEXCOORD1;
    float2 uv : TEXCOORD2;
};

[shader("vertex")]
VertexOutput vertex_main(uint vid: SV_VertexID)
{
    // HW 2.6: your code here
    float4 vertexCoordinate = float4(vertices[vid], 1);

    float4 screenCoordinateAfterMVP = mul(MVP, vertexCoordinate);
    float2 vertexUv = vertex_uvs[vid];
    float3 worldNormal = normalize(mul(normal_matrix, vertex_normals[vid]));
    float4 worldPositionWithOneAttached = mul(model_matrix, vertexCoordinate);
    float3 worldPosition = worldPositionWithOneAttached.xyz;

    return VertexOutput(screenCoordinateAfterMVP, worldPosition, worldNormal, vertexUv);
}

float4 GetDefaultColor(VertexOutput input)
{
    float2 flippedUV = float2(input.uv.x, 1 - input.uv.y);
    float4 albedoColorFloat4 = Kd_texture.Sample(Kd_sampler, flippedUV);
    float3 albedoColor = albedoColorFloat4.xyz;
    float3 normalizedWorldNormal = normalize(input.world_normal);
    // return float4(combinedColor, 1.0);
    float nDotLAddOneMultiPlyZeroPointFive = (dot(normalizedWorldNormal, light_dir) + 1) * 0.5;

    float4 colorAfterApplyingShadow = float4(albedoColor, 1.0);
    if (nDotLAddOneMultiPlyZeroPointFive < SHADOW_STEP_THRESHOLD)
    {
        float3 albedoColorAfterApplyingShadow = albedoColor * SHADOW_COLOR;
        colorAfterApplyingShadow = float4(albedoColorAfterApplyingShadow, 1);
    }
    return colorAfterApplyingShadow;
}
float4 GetEyeMaterial(VertexOutput input)
{
    float2 flippedUV = float2(input.uv.x, 1 - input.uv.y);
    float4 albedoColorFloat4 = Kd_texture.Sample(Kd_sampler, flippedUV);
    return albedoColorFloat4;
}

float3 GetFloat3FromFloat4(float4 homogenousFloat4)
{
    return float3(homogenousFloat4.x, homogenousFloat4.y, homogenousFloat4.z);
}

float4 GetFaceMaterial(VertexOutput input)
{
    float4 modelFrontWorldCoordinate = mul(model_matrix, float4(0, 0, 1, 0));
    float4 modelRightWorldCoordinate = mul(model_matrix, float4(-1, 0, 0, 0));
    float4 normalizedRight = normalize(float4(modelRightWorldCoordinate.x, 0, modelRightWorldCoordinate.z, 0));
    float3 lightDirectionWithoutY = float3(light_dir.x, 0, light_dir.z);
    float2 uvCoordinate = float2(input.uv.x, 1 - input.uv.y);
    float2 uvCoordinateForFacialSDF = float2(input.uv.x, 1 - input.uv.y);
    if (dot(GetFloat3FromFloat4(normalizedRight), lightDirectionWithoutY) < 0)
    {
        uvCoordinateForFacialSDF = float2(1 - input.uv.x, 1 - input.uv.y);
    }

    float4 albedoColorFloat4 = Kd_texture.Sample(Kd_sampler, uvCoordinate);
    float3 albedoColor = albedoColorFloat4.xyz;

    float4 normalizedFront = normalize(float4(modelFrontWorldCoordinate.x, 0, modelFrontWorldCoordinate.z, 0));

    float threshold = (1 - dot(GetFloat3FromFloat4(normalizedFront), lightDirectionWithoutY)) / 2;

    float sdfSamplingValue = (sdf_texture.Sample(Kd_sampler, uvCoordinateForFacialSDF).r + sdf_texture.Sample(Kd_sampler, uvCoordinateForFacialSDF).g) / 2;

    // no shadow
    if (sdfSamplingValue > threshold)
    {
        return float4(albedoColor, 1.0);
    }
    // shadow
    else
    {
        float3 albedoColorAfterApplyingShadow = albedoColor * SHADOW_COLOR;
        return float4(albedoColorAfterApplyingShadow, 1.0);
    }
}
[shader("fragment")]
float4 fragment_main(VertexOutput input) : SV_Target
{
    switch (material_type)
    {
        case DEFAULT_MATERIAL:
            return GetDefaultColor(input);
        case FACE_MATERIAL:
            // return GetDefaultColor(input);
            return GetFaceMaterial(input);
        case EYE_MATERIAL:
            return GetEyeMaterial(input);
        case HAIR_MATERIAL:
            return GetDefaultColor(input);
    }
    return float4(0, 0, 0, 1);
}
