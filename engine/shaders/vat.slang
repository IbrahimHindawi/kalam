// Vertex animation textures: a crowd model's baked frames, one column per vertex and two rows per frame
// (position, then normal), drawn instanced. Instances live in a second texture, five texels each, 512 to a
// row: the placement as three rows of an affine matrix (rotation columns in xyz, translation in w), the
// frames (first, second, blend from first to second), and a recolour (rgb used when w is 1). An instance
// finds its texels by SV_InstanceID: the draw carries a dummy instance buffer only to be instanced, since
// this bgfx build feeds instance attributes per vertex on Direct3D 11.
Texture2D<float4> s_vatTexture : register(t6);
SamplerState s_vatSampler : register(s6);
Texture2D<float4> s_vatInstancesTexture : register(t8);
SamplerState s_vatInstancesSampler : register(s8);

static const int VAT_INSTANCES_PER_ROW = 512;

struct VatInstance {
    float4 row0, row1, row2, frames, recolour;
};

VatInstance vatInstance(uint id) {
    int index = int(id);
    int x = (index % VAT_INSTANCES_PER_ROW) * 5, y = index / VAT_INSTANCES_PER_ROW;
    VatInstance i;
    i.row0 = s_vatInstancesTexture.Load(int3(x, y, 0));
    i.row1 = s_vatInstancesTexture.Load(int3(x + 1, y, 0));
    i.row2 = s_vatInstancesTexture.Load(int3(x + 2, y, 0));
    i.frames = s_vatInstancesTexture.Load(int3(x + 3, y, 0));
    i.recolour = s_vatInstancesTexture.Load(int3(x + 4, y, 0));
    return i;
}

struct VatVertex {
    float3 position;
    float3 normal;
};

VatVertex vatVertex(float index, VatInstance i) {
    int column = int(index + 0.5);
    int a = int(i.frames.x + 0.5) * 2, b = int(i.frames.y + 0.5) * 2;
    float3 position = lerp(s_vatTexture.Load(int3(column, a, 0)).xyz, s_vatTexture.Load(int3(column, b, 0)).xyz, i.frames.z);
    float3 normal = lerp(s_vatTexture.Load(int3(column, a + 1, 0)).xyz, s_vatTexture.Load(int3(column, b + 1, 0)).xyz, i.frames.z);
    VatVertex v;
    v.position = i.row0.xyz * position.x + i.row1.xyz * position.y + i.row2.xyz * position.z + float3(i.row0.w, i.row1.w, i.row2.w);
    v.normal = i.row0.xyz * normal.x + i.row1.xyz * normal.y + i.row2.xyz * normal.z;
    return v;
}
