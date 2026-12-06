// Exponential height fog integrated along the view ray. u_fog = (rgb, density),
// u_fogShape = (height falloff, base height, sun glow, max amount). Density zero disables it.
float fogAmount(float3 eye, float3 world, float4 fog, float4 shape)
{
    if (fog.w <= 0.0)
        return 0.0;
    float3 ray = world - eye;
    float dist = length(ray);
    float falloff = max(shape.x, 1e-4);
    float dy = ray.y;
    float atEye = exp(-falloff * (eye.y - shape.y));
    float k = falloff * dy;
    float integral = abs(k) > 1e-3 ? (1.0 - exp(-k)) / k : 1.0 - 0.5 * k;
    float depth = fog.w * atEye * integral * dist;
    return min(1.0 - exp(-max(depth, 0.0)), shape.w > 0.0 ? shape.w : 1.0);
}
