#version 440
// ice-mist: soft noise that tiles, drawn once into a small square texture. ice.frag slides it
// across the screen for the mist, so a frame costs three texture reads, not fifteen octaves.
//   r, b  two mist layers     g  the warp that swirls them
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float seed;
};

float hash12(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

// value noise that repeats every `period` cells
float noise(vec2 p, float period, vec2 salt) {
    vec2 i = floor(p), f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    float a = hash12(mod(i, period) + salt);
    float b = hash12(mod(i + vec2(1, 0), period) + salt);
    float c = hash12(mod(i + vec2(0, 1), period) + salt);
    float d = hash12(mod(i + vec2(1, 1), period) + salt);
    return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float fbm(vec2 uv, float period, vec2 salt) {
    float v = 0.0, a = 0.5;
    for (int i = 0; i < 5; i++) {
        v += a * noise(uv * period, period, salt + float(i) * 19.7);
        period *= 2.0;
        a *= 0.5;
    }
    return v;
}

void main() {
    vec2 uv = qt_TexCoord0;
    vec2 salt = vec2(floor(seed * 13.0));
    fragColor = vec4(fbm(uv, 4.0, salt), fbm(uv, 4.0, salt + 101.0), fbm(uv, 4.0, salt + 211.0), 1.0);
}
