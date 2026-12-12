#version 440
// ice-base: the screen as seen through the still ice, drawn once: blurred, bent by the ice's
// frozen waves (ice-static's slope), the colour mostly drained, cooled to blue and darkened,
// darker where the ice is thicker. ice.frag adds everything that moves on top of it.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 res;
    float seed;
    vec2 lowSize;   // shotLow's size in texels
    vec4 tint;      // the ice's cast (huewire's accent)
    vec4 deep;      // the dark it sinks into (huewire's bg)
};

layout(binding = 1) uniform sampler2D shotLow;  // the screen at lock time, about 1/16 the size
layout(binding = 2) uniform sampler2D still;    // ice-static.frag's output

float hash12(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

float noise(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash12(i), hash12(i + vec2(1, 0)), u.x),
               mix(hash12(i + vec2(0, 1)), hash12(i + vec2(1, 1)), u.x), u.y);
}

float fbm(vec2 p) {
    float v = 0.0, a = 0.5;
    mat2 r = mat2(0.8, -0.6, 0.6, 0.8);
    for (int i = 0; i < 3; i++) {
        v += a * noise(p);
        p = r * p * 2.03 + 17.1;
        a *= 0.5;
    }
    return v;
}

void main() {
    vec2 uv = qt_TexCoord0;
    float aspect = res.x / res.y;
    vec2 p = vec2((uv.x - 0.5) * aspect, uv.y - 0.5);

    vec2 slope = (texture(still, uv).rg - 0.5) / 0.04;
    vec2 bend = slope * 0.0025;
    vec2 ruv = uv + vec2(bend.x / aspect, bend.y);

    vec2 ts = 1.0 / max(lowSize, vec2(1.0));
    vec3 seen = vec3(0);
    for (int i = 0; i < 16; i++) {
        float a = float(i) * 2.39996;                        // golden-angle spiral
        float r = sqrt(float(i) + 0.5) / 4.0 * 2.2;
        seen += texture(shotLow, ruv + vec2(cos(a), sin(a)) * r * ts).rgb;
    }
    seen /= 16.0;

    float lum = dot(seen, vec3(0.2126, 0.7152, 0.0722));
    // the cast at full brightness, only half applied, so a loud accent tints and doesn't glow
    vec3 hue = tint.rgb / max(dot(tint.rgb, vec3(0.2126, 0.7152, 0.0722)), 0.05);
    vec3 cold = mix(vec3(lum), seen, 0.45) * mix(vec3(1.0), hue, 0.55);
    float thick = fbm(p * 1.4 + 3.0 + seed);
    fragColor = vec4(cold * (0.34 - 0.12 * thick) + deep.rgb * 0.2, 1.0);
}
