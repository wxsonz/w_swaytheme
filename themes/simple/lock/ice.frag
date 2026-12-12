#version 440
// ice: the lock screen's frame. The screen as it was at lock time, seen through a sheet of
// black ice (ice-base, drawn once), with frozen cracks (ice-static), a slow sheen, mist drifting
// low (ice-mist, slid across), and the odd glint. Each frame is a handful of texture reads; the
// costly noise only runs while something is happening (the fog patch, the fracture). What you type shows in the ice, not as dots:
//   a key          a ripple runs out from the middle (tapPos, tapAge)
//   typed so far   a patch of breath fogs the middle (breath, 0..1; it saturates, so it
//                  doesn't count the characters)
//   checking       the fog patch pulses (busy)
//   wrong          the ice fractures out from the middle, then heals (crack, 1 -> 0)
//   right          the ice melts from the middle out (melt, 0 -> 1)
// and on locking it freezes over from the edges (freeze, 0 -> 1).
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 res;
    float time;
    float freeze;
    float melt;
    float breath;
    float busy;
    float tapAge;
    vec2 tapPos;
    float crack;
    float seed;
    vec4 frost;   // highlights: cracks, sheen, glints, the fracture (huewire's accent, paled)
    vec4 deep;    // the dark the ice sinks into (huewire's bg)
};

layout(binding = 1) uniform sampler2D shot;   // the screen at lock time
layout(binding = 2) uniform sampler2D base;   // ice-base.frag's output: the screen under still ice
layout(binding = 3) uniform sampler2D still;  // ice-static.frag's output
layout(binding = 4) uniform sampler2D mist;   // ice-mist.frag's output, tiles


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

float fbm(vec2 p, int octaves) {
    float v = 0.0, a = 0.5;
    mat2 r = mat2(0.8, -0.6, 0.6, 0.8);
    for (int i = 0; i < octaves; i++) {
        v += a * noise(p);
        p = r * p * 2.03 + 17.1;
        a *= 0.5;
    }
    return v;
}

// the wrong-password fracture: straight-ish spokes out from the middle, shattered rings right at it.
// Returns the crack line (x) and a soft glow around it (y).
vec2 fracture(vec2 p, float px) {
    float r = length(p);
    float spokes = 11.0;
    float a = atan(p.y, p.x) / 6.28318 * spokes + (fbm(p * 7.0 + seed, 3) - 0.5) * 0.45;
    float id = floor(a + 0.5);
    float len = 0.16 + hash12(vec2(id, seed)) * 0.34;
    float across = abs(fract(a + 0.5) - 0.5) / spokes * 6.28318 * r / px;   // px off the spoke
    float reach = smoothstep(len, len * 0.5, r) * step(0.2, hash12(vec2(id, seed + 3.0)));
    float spoke = smoothstep(2.2, 0.3, across) * reach;
    float spokeGlow = exp(-across / 7.0) * reach;
    float rr = abs(fract(r * 16.0 + fbm(p * 12.0 + seed, 3) * 1.2) - 0.5) / 16.0 / px;
    float ringReach = smoothstep(0.10, 0.03, r) * step(0.45, hash12(vec2(floor(r * 16.0), id)));
    float ring = smoothstep(1.8, 0.2, rr) * ringReach;
    return vec2(clamp(spoke + ring, 0.0, 1.0), spokeGlow + exp(-rr / 6.0) * ringReach * 0.6);
}

void main() {
    vec2 uv = qt_TexCoord0;
    float aspect = res.x / res.y;
    vec2 p = vec2((uv.x - 0.5) * aspect, uv.y - 0.5);   // height = 1, centre = 0, y down
    float px = 1.0 / res.y;
    float t = time;

    vec3 mistCol = mix(deep.rgb, frost.rgb, 0.55);
    vec4 st = texture(still, uv);
    vec2 slope = (st.rg - 0.5) / 0.04;
    float cracks = st.b;
    float jag = st.a * 0.15;

    // --- how much of this spot is ice: frozen in from the edges, melted out from the middle
    float edgeDist = min(min(uv.x, 1.0 - uv.x) * aspect, min(uv.y, 1.0 - uv.y));
    float fm = edgeDist + jag;
    float front = freeze * 0.75 - 0.02;
    float frozen = smoothstep(front + 0.004, front - 0.004, fm);
    float rim = exp(-pow((fm - front) / 0.006, 2.0)) * (1.0 - freeze);

    float mr = length(p) + jag * 0.8;
    float meltFront = melt * 1.3;
    float thawed = smoothstep(meltFront + 0.006, meltFront - 0.006, mr);
    rim += exp(-pow((mr - meltFront) / 0.01, 2.0)) * step(0.001, melt) * (1.0 - melt);
    frozen *= 1.0 - thawed;

    // --- the ripple of the last key (the ice's frozen waves are in base already)
    vec2 bend = vec2(0.0);
    vec2 fromTap = p - tapPos;
    float d = length(fromTap);
    float ringR = tapAge * 0.5;
    float ripple = exp(-pow((d - ringR) / 0.018, 2.0)) * exp(-tapAge * 2.4) * step(0.0, tapAge);
    bend += normalize(fromTap + 1e-5) * ripple * 0.012;

    // --- breath fog in the middle: grows with what is typed, pulses while checking
    float fog = 0.0;
    if (breath > 0.001) {
        float bd = length(p * vec2(1.0, 1.15)) + (fbm(p * 6.0 + t * 0.03 + seed, 3) - 0.5) * 0.16;
        float br = 0.05 + 0.10 * breath;
        fog = smoothstep(br, br * 0.25, bd) * breath;
    }
    float pulse = 1.0 + busy * 0.35 * sin(t * 6.0);

    // --- the wrong-password fracture
    vec2 shatter = crack > 0.001 ? fracture(p, px) * crack : vec2(0.0);
    bend += normalize(p + 1e-5) * shatter.y * 0.008;

    // --- through the ice
    vec3 ice = texture(base, uv + vec2(bend.x / aspect, bend.y)).rgb;

    // a broad, slow sheen of light across the surface, bent by its waves
    float s = dot(p, normalize(vec2(0.8, -0.55))) + (slope.x - slope.y) * 0.012;
    float phase = sin(t * 0.045) * 0.4 - 0.1;
    float sheen = exp(-pow((s - phase) / 0.30, 2.0)) * 0.06
                + exp(-pow((s - phase - 0.05) / 0.035, 2.0)) * 0.025;
    ice += frost.rgb * sheen;

    // the frozen-in cracks catch the light where the sheen is
    ice += frost.rgb * cracks * (0.035 + sheen * 2.5);

    // mist lying on the ice, heavier towards the bottom, drifting sideways
    // (the mist texture holds 4 noise cells across, so q / 4.0 reads noise at q)
    vec2 mp = p * vec2(1.2, 2.2);
    float warp = texture(mist, (mp * 1.5 - vec2(t * 0.020, t * 0.008)) / 4.0).g;
    float m1 = texture(mist, (mp + vec2(t * 0.032, 0.0) + warp * 0.8) / 4.0).r;
    float m2 = texture(mist, (mp * 2.3 - vec2(t * 0.050, 0.0) + 4.0) / 4.0).b;
    float haze = smoothstep(0.38, 0.85, m1 * 0.7 + m2 * 0.45) * (0.3 + 0.7 * smoothstep(-0.15, 0.5, p.y));
    ice = mix(ice, mistCol, haze * 0.15);

    // glints: a few tiny points of light that twinkle now and then
    float cell = 46.0;
    vec2 gp = uv * res / cell;
    vec2 gi = floor(gp);
    float gh = hash12(gi + seed * 7.0);
    if (gh > 0.93) {
        vec2 go = (fract(gp) - (hash22(gi + seed) * 0.7 + 0.15)) * cell;   // px from the glint
        float tw = pow(max(0.0, sin(t * (0.5 + gh * 1.3) + gh * 50.0)), 30.0);
        float star = exp(-dot(go, go) * 0.6)
                   + (exp(-abs(go.x) * 0.25) * exp(-abs(go.y) * 2.0)
                   +  exp(-abs(go.y) * 0.25) * exp(-abs(go.x) * 2.0)) * 0.25;
        ice += frost.rgb * star * tw * 0.55;
    }

    // what was typed, the key ripple, the fracture
    ice = mix(ice, mistCol * 0.82 * pulse, fog * 0.42);
    ice += frost.rgb * ripple * 0.10;
    ice += frost.rgb * (shatter.x * 0.8 + shatter.y * 0.14);
    ice += frost.rgb * exp(-length(p) / 0.07) * crack * crack * crack * 0.25;   // the impact

    // darker towards the corners
    ice *= 1.0 - 0.38 * smoothstep(0.35, 1.05, length(p * vec2(0.85, 1.0)));

    vec3 col = frozen > 0.999 ? ice : mix(texture(shot, uv).rgb, ice, frozen);
    col += frost.rgb * rim * 0.45;
    col += (hash12(gl_FragCoord.xy + fract(t) * 91.0) - 0.5) / 255.0;    // dither the dark gradients
    fragColor = vec4(col, 1.0) * qt_Opacity;
}
