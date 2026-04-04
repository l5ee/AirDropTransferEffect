#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>

using namespace metal;

[[ stitchable ]] half4 airdrop(float2 position, SwiftUI::Layer layer, float t, float2 viewSize) {
    float2 positionYFlip = float2(position.x, viewSize.y - position.y);

    float uvYDynamicIslandOffset = 0.46;

    float t2 = pow(t, 2.0);
    float t3 = pow(t, 3.0);
    float2 uv = positionYFlip / viewSize;
    float2 uvStretch = float2(
        uv.x + ((uv.x - 0.5) * pow(uv.y, 6.0) * t3 * 0.1),
        uv.y * (uv.y * pow((1.0 - (t2 * 0.01)), 8.0)) + (1.0 - uv.y) * uv.y
    );
    uvStretch = mix(uv, uvStretch, smoothstep(1.1, 1.0, t));

    float4 color = float4(layer.sample(uvStretch * viewSize));
    float2 bangOffset = float2(0.0);
    float bangDistance = 0.0;

    if (t >= 1.0) {
        float aT = t - 1.0;
        float2 uv2 = uv;
        uv2 -= 0.5;
        uv2.x *= viewSize.x / viewSize.y;
        uv2.x -= 0.1;

        float2 bangOrigin = float2(uv2.x, uv2.y - uvYDynamicIslandOffset);
        bangDistance = (aT * 0.16) / length(bangOrigin);
        bangDistance = smoothstep(0.09, 0.05, bangDistance) * smoothstep(0.04, 0.07, bangDistance) * (uv.y + 0.05);
        bangOffset = float2(-8.0 * bangDistance * uv2.x, -4.0 * bangDistance * (uv2.y - 0.4)) * 0.1;

        float bangDistance2 = ((aT - 0.085) * 0.14) / length(bangOrigin);
        bangDistance2 = smoothstep(0.09, 0.05, bangDistance2) * smoothstep(0.04, 0.07, bangDistance2) * (uv.y + 0.05);
        bangOffset += float2(-8.0 * bangDistance2 * uv2.x, -4.0 * bangDistance2 * (uv2.y - 0.4)) * -0.02;
    }

    float2 uvStretchBang = uvStretch + bangOffset;
    color = float4(layer.sample(uvStretchBang * viewSize));
    color += bangDistance * 500.0 * smoothstep(1.05, 1.1, t);

    float pi = 6.28318530718 * 2.0;
    float directions = 20.0;
    float quality = 4.0;
    float radius = t2 * 0.1 * pow(uv.y, 6.0) * 0.5;
    radius *= smoothstep(1.3, 0.9, t);
    radius += bangDistance * 0.05;

    for (float direction = 0.0; direction < pi; direction += pi / directions) {
        for (float qualityStep = 1.0 / quality; qualityStep <= 1.0; qualityStep += 1.0 / quality) {
            float2 blurPosition = uvStretchBang + float2(cos(direction), sin(direction)) * radius * qualityStep;
            color += float4(layer.sample(blurPosition * viewSize));
        }
    }

    color /= quality * directions;

    uv -= 0.5;
    uv.x *= viewSize.x / viewSize.y;
    uv.x -= 0.1;

    float2 lightUV = float2(uv.x * 0.65, uv.y - t + 0.5);
    float lightDistance = smoothstep(0.0, 0.6, 0.1 / length(lightUV) - uvYDynamicIslandOffset) * 0.25;
    lightDistance *= smoothstep(0.0, 0.3, t);
    color = color + float4(color.r * lightDistance, color.g * lightDistance, 0.0, 1.0);

    float2 whiteUV = float2(uv.x * 0.4, uv.y - uvYDynamicIslandOffset);
    float whiteDistance = smoothstep(0.0, 0.5, pow(1.0 - length(whiteUV), 28.0)) * 0.5;
    whiteDistance *= smoothstep(0.0, 1.0, t2);
    whiteDistance *= smoothstep(1.13, 1.0, t);
    color = float4(color.rgb * (1.0 - whiteDistance), 1.0) + float4(float3(whiteDistance), 1.0);

    return half4(color);
}
