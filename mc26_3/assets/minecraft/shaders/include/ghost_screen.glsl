// 26.3's copy of assets/minecraft/shaders/include/ghost_screen.glsl, translated by ResourcePackScripts' shader_base.py: don't edit it.
#ifndef MCME_GHOST_SCREEN_GLSL
#define MCME_GHOST_SCREEN_GLSL
// The fading ghost blocks (pack fluid kind 6): the other ghost blocks' blobs
// (stone_screen.glsl), unchanged - same pattern, size, speed and settings, so
// the two run on seamlessly where they meet - with a second layer of bigger,
// slower, clearer blobs cut through them as well: its own noise (other salts),
// so where its blobs are has nothing to do with where the first layer's are.
// Like the first layer, one fixed size and speed whatever the distance.

#define GHOST_LAYER_SIZE 1.0         // as STONE_SCREEN_SIZE, for the second layer - less is bigger (1.0: 1.75x the first layer's 1.75; 64 times it a whole number of times 16)
#define GHOST_LAYER_SPEED 0.8        // how fast they move through the world against the first layer's, 0 to 1
#define GHOST_LAYER_DARK 0.45        // as STONE_FIRE_DARK: below this its blobs are clearest - more: wider blobs, and more of them
#define GHOST_LAYER_BRIGHT 1.1       // ...and above this they leave it as it is
#define GHOST_LAYER_KEEP 0.3         // how much of its opacity the second layer's clearest pixels keep, 0 to 1 - on top of the first layer's

// stoneScreenField, on other salts and at GHOST_LAYER_SIZE.
float ghostLayerField(vec3 p, float time, float scale, float speed) {
    float t = float(STONE_FIRE_SPEED) * speed * FLUID_STEP * time * scale;
    float size = GHOST_LAYER_SIZE / scale;
    float warp = STONE_SCREEN_WARP_SIZE / scale;
    vec3 w = p - vec3(0.0, 6.0, 0.0) * t;
    vec3 q = p + (vec3(fogNoise3(w, warp, 980), fogNoise3(w, warp, 981), fogNoise3(w, warp, 982)) - 0.5) * STONE_FIRE_WARP * scale;
    float a = fogNoise3(q - vec3(0.0, 10.0, 4.0) * t, size, 990) * 0.7
            + fogNoise3(q - vec3(0.0, 14.0, 4.0) * t, size * 2.0, 991) * 0.3;
    float b = fogNoise3(q - vec3(6.0, 8.0, -6.0) * t, size * 2.0, 992) * 0.7
            + fogNoise3(q - vec3(6.0, 12.0, -6.0) * t, size * 4.0, 993) * 0.3;
    float c = fogNoise3(q - vec3(-8.0, 4.0, 8.0) * t, size, 994);
    return a * b * c * 8.0;
}

// How clear the second layer leaves it at one size and speed, 0 to 1...
float ghostLayerClear(FluidFrame f, float time, float scale, float speed) {
    float pixel = STONE_SCREEN_PIXELS ? FOG_PIXEL * max(scale, 1.0) : FOG_PIXEL;
    return 1.0 - smoothstep(GHOST_LAYER_DARK, GHOST_LAYER_BRIGHT, ghostLayerField(stoneScreenPixel(f, pixel), time, scale, speed));
}

// How much of its opacity the fragment keeps: 1 opaque - stoneScreenShimmer's
// blobs, times the second layer's.
float ghostScreenShimmer(FluidFrame f, float time) {
    float first = stoneScreenClear(f, time, STONE_SCREEN_SCALE, STONE_SCREEN_SLOW);
    float second = ghostLayerClear(f, time, STONE_SCREEN_SCALE, STONE_SCREEN_SLOW * GHOST_LAYER_SPEED);
    if (STONE_SHIMMER_STEPS > 0.0) {
        first = floor(first * STONE_SHIMMER_STEPS + 0.5) / STONE_SHIMMER_STEPS;
        second = floor(second * STONE_SHIMMER_STEPS + 0.5) / STONE_SHIMMER_STEPS;
    }
    return mix(1.0, STONE_SCREEN_CLEAR, first) * mix(1.0, GHOST_LAYER_KEEP, second);
}

// Its colour: as the other ghost blocks' (stoneScreenGlow), its glow going by
// the first layer alone, so the second's blobs are clear, not dark.
vec3 ghostScreenGlow(vec3 lit, sampler2D atlas, vec2 uv, vec2 du, vec2 dv, float shimmer, float light, float level, float night) {
    return stoneScreenGlow(lit, atlas, uv, du, dv, max(shimmer, STONE_SCREEN_CLEAR), light, level, night, night);
}
#endif
