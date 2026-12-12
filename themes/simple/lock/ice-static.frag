#version 440
// ice-static: the parts of the black ice that never move, drawn once per screen.
// ice.frag reads them back from this texture so each animated frame only pays for the mist.
//   r, g  the surface's slope (x, y), 0.5 = flat: bends the screen seen through the ice
//   b     the hairline cracks frozen into it
//   a     how ragged the freezing front is at this spot
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 res;
    float seed;
};

float hash12(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

vec2 hash22(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.xx + p3.yz) * p3.zy);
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
    for (int i = 0; i < 5; i++) {
        v += a * noise(p);
        p = r * p * 2.03 + 17.1;
        a *= 0.5;
    }
    return v;
}

// distance to the nearest border between cells of a jittered grid (the cracks run along the borders)
float cellEdge(vec2 p) {
    vec2 n = floor(p), f = fract(p);
    vec2 mg = vec2(0), mr = vec2(0);
    float md = 8.0;
    for (int j = -1; j <= 1; j++)
        for (int i = -1; i <= 1; i++) {
            vec2 g = vec2(i, j);
            vec2 r = g + hash22(n + g) - f;
            float d = dot(r, r);
            if (d < md) { md = d; mr = r; mg = g; }
        }
    md = 8.0;
    for (int j = -2; j <= 2; j++)
        for (int i = -2; i <= 2; i++) {
            vec2 g = mg + vec2(i, j);
            vec2 r = g + hash22(n + g) - f;
            if (dot(mr - r, mr - r) > 1e-5)
                md = min(md, dot(0.5 * (mr + r), normalize(r - mr)));
        }
    return md;
}

float height(vec2 p) {
    return fbm(p * 3.0 + seed);
}

void main() {
    vec2 uv = qt_TexCoord0;
    float aspect = res.x / res.y;
    vec2 p = vec2((uv.x - 0.5) * aspect, uv.y - 0.5);   // height = 1, centre = 0
    float px = 1.0 / res.y;

    float e = 0.002;
    float h = height(p);
    vec2 slope = vec2(height(p + vec2(e, 0)) - h, height(p + vec2(0, e)) - h) / e;

    // two sizes of crack, each only where a slow mask lets it through, so they read as
    // a few long fractures and not as a mesh over everything
    float big = cellEdge(p * 3.2 + 7.0 + seed);
    float fine = cellEdge(p * 9.0 + 1.3 + seed);
    float bigMask = smoothstep(0.42, 0.62, fbm(p * 1.8 + 11.0 + seed));
    float fineMask = smoothstep(0.55, 0.70, fbm(p * 3.0 + 5.0 + seed)) * bigMask;
    float cracks = smoothstep(1.4 * px * 3.2, 0.0, big) * bigMask
                 + smoothstep(1.0 * px * 9.0, 0.0, fine) * fineMask * 0.45;

    float jag = fbm(p * 6.0 + seed) * 0.12 + fbm(p * 22.0 + seed) * 0.03;

    fragColor = vec4(clamp(slope * 0.04 + 0.5, 0.0, 1.0), clamp(cracks, 0.0, 1.0), jag / 0.15);
}
