// 26.3's copy of assets/minecraft/shaders/include/stone_screen.glsl, translated by ResourcePackScripts' shader_base.py: don't edit it.
#ifndef MCME_STONE_SCREEN_GLSL
#define MCME_STONE_SCREEN_GLSL
// Every ghost block (pack fluid kinds 6 and 7): stone_shimmer.glsl's churning
// fire, at one fixed size and speed whatever the distance, and glowing where it
// leaves them opaque (STONE_SCREEN_GLOW_). First tried on a test block,
// ghost_bricks_screen (sulfur_wall, all sides tall, up=false), which
// stoneScreenIs still tells apart by its 128px texture, though nothing needs to now.
//
// It is fixed to the block, not to the screen.
//
// The noise repeats every 64 blocks; so must the fire, so its size here is one
// that 64 blocks hold a whole number of (STONE_SCREEN_SIZE / STONE_SCREEN_SCALE).

#define STONE_SCREEN_TEXELS 128.0  // how many texels a block its texture shows, which marks it (every other ghost face: 60 or fewer)
#define STONE_SCREEN_SCALE 2.0      // how many times bigger its blobs are than STONE_SCREEN_SIZE says, everywhere (2.0: about the size they were up close when they grew with distance) - a power of two
#define STONE_SCREEN_SLOW 0.65      // how fast it moves, as a share of STONE_FIRE_SPEED
#define STONE_SCREEN_CLEAR 0.45      // how much of its opacity the clearest pixels keep, 0 to 1
#define STONE_SCREEN_OPACITY 1.022     // how much more opaque the ghost blocks are than their textures, before the blobs clear them: 1 as the textures, more less see-through
#define STONE_SCREEN_BLOB_OPACITY 1.283 // ...and how much more opaque their blobs' clearest pixels are: STONE_SCREEN_CLEAR times this
#define STONE_SCREEN_SIZE 1.75       // as STONE_FIRE_SIZE, before STONE_SCREEN_SCALE - 64 times it over STONE_SCREEN_SCALE a whole number (112/64; 1.5 was 1.17x bigger)
#define STONE_SCREEN_WARP_SIZE 0.75  // as STONE_FIRE_WARP_SIZE, the same (48/64)
#define STONE_SCREEN_PIXELS false    // whether its pixels grow with STONE_SCREEN_SCALE, as its blobs do (false: always a 16px texture's)
#define STONE_SCREEN_GLOW_MOST 0.7   // how much its most opaque parts glow at full light: how far towards STONE_SCREEN_GLOW_BRIGHT, whatever the light, 0 to 1
#define STONE_SCREEN_GLOW_LEAST 0.45 // ...and its clearest parts
#define STONE_SCREEN_LIGHT 0.8       // how much of that glow the ghost blocks (kind 7) give in the dark, 0 to 1 - where the light makes the dark ones brighter than this, both look the same
#define STONE_SCREEN_FADE_LIGHT 0.0  // ...and the "Transparent" ones (kind 6), which are otherwise the same (0: none in the dark)
#define STONE_SCREEN_LIT_LIGHT 1.0   // how much of that glow the light of other blocks gives them at level 15, both kinds - in step with the level: level 1 a 15th of it (0: none)
#define STONE_SCREEN_GLOW_BRIGHT 1.1 // how bright the glow is: 1 its texture as in full daylight, more brighter still
// How much of their opacity the "Transparent" ones (kind 6) keep at light levels 0, 1,
// 2 and 3, block's or sky's, whichever is brighter - all of it from 4 up
#define STONE_DARK_OPACITY vec4(0.15, 0.30, 0.45, 0.60)
// ...and while the player has night vision (mcme_hook_vertex_end.glsl tells):
#define STONE_NIGHT_LIGHT 1.0        // as STONE_SCREEN_LIGHT, for both kinds - the "Transparent" ones (kind 6) only as far as STONE_NIGHT_LEVEL says
#define STONE_NIGHT_LEVEL 4.0         // the light level, block's or sky's, from which the "Transparent" ones glow as the others with night vision, so both look the same - less below it, at 0 as without it (4: where they are opaque, STONE_DARK_OPACITY)
#define STONE_NIGHT_SATURATION 1.35  // how much stronger their colours are than their textures' (1.35: the textures before they were made paler)
#define STONE_NIGHT_BRIGHTNESS 0.961 // ...and how bright (0.961: as those textures were)

// How many texels a block the face shows at uv: its texture's, as the atlas
// holds it, over the face's size - taken before branching, as it needs
// derivatives.
float stoneScreenTexels(sampler2D atlas, vec2 uv, FluidFrame f) {
    vec2 size = vec2(textureSize(atlas, 0));
    vec2 ux = dFdx(uv) * size;
    vec2 uy = dFdy(uv) * size;
    float face = length(cross(f.dx, f.dy));
    return face > 0.0 ? sqrt(abs(ux.x * uy.y - ux.y * uy.x) / face) : 0.0;
}

// Whether a face that fine is this texture's.
bool stoneScreenIs(float texels) {
    return texels > STONE_SCREEN_TEXELS * 0.75 && texels < STONE_SCREEN_TEXELS * 1.5;
}

// The fire's pattern at p, scale times as big in the world as STONE_SCREEN_SIZE
// says: stoneFireField's, every size, drift and warp scaled.
float stoneScreenField(vec3 p, float time, float scale, float speed) {
    float t = float(STONE_FIRE_SPEED) * speed * FLUID_STEP * time * scale;
    float size = STONE_SCREEN_SIZE / scale;
    float warp = STONE_SCREEN_WARP_SIZE / scale;
    vec3 w = p - vec3(0.0, 6.0, 0.0) * t;
    vec3 q = p + (vec3(fogNoise3(w, warp, 960), fogNoise3(w, warp, 961), fogNoise3(w, warp, 962)) - 0.5) * STONE_FIRE_WARP * scale;
    float a = fogNoise3(q - vec3(0.0, 10.0, 4.0) * t, size, 970) * 0.7
            + fogNoise3(q - vec3(0.0, 14.0, 4.0) * t, size * 2.0, 971) * 0.3;
    float b = fogNoise3(q - vec3(6.0, 8.0, -6.0) * t, size * 2.0, 972) * 0.7
            + fogNoise3(q - vec3(6.0, 12.0, -6.0) * t, size * 4.0, 973) * 0.3;
    float c = fogNoise3(q - vec3(-8.0, 4.0, 8.0) * t, size, 974);
    return a * b * c * 8.0;
}

// The middle of the fragment's pixel, pixel blocks big, on its face (as stonePixel).
vec3 stoneScreenPixel(FluidFrame f, float pixel) {
    vec3 n = fluidNormal(f);
    bool top = abs(n.y) > 0.6;
    vec3 axisU = top ? vec3(1.0, 0.0, 0.0) : abs(n.x) > abs(n.z) ? vec3(0.0, 0.0, 1.0) : vec3(1.0, 0.0, 0.0);
    vec3 axisV = top ? vec3(0.0, 0.0, 1.0) : vec3(0.0, 1.0, 0.0);
    vec2 s = vec2(dot(f.world, axisU), dot(f.world, axisV));
    vec2 snap = (floor(s / pixel) + 0.5) * pixel - s;
    return f.world + axisU * snap.x + axisV * snap.y - n * (0.5 * FOG_PIXEL);
}

// How clear the fire leaves it at one size and speed, 0 to 1.
float stoneScreenClear(FluidFrame f, float time, float scale, float speed) {
    float pixel = STONE_SCREEN_PIXELS ? FOG_PIXEL * max(scale, 1.0) : FOG_PIXEL;
    return 1.0 - smoothstep(STONE_FIRE_DARK, STONE_FIRE_BRIGHT, stoneScreenField(stoneScreenPixel(f, pixel), time, scale, speed));
}

// How much of its opacity the fragment keeps: 1 opaque, STONE_SCREEN_CLEAR clearest.
float stoneScreenShimmer(FluidFrame f, float time) {
    float clear = stoneScreenClear(f, time, STONE_SCREEN_SCALE, STONE_SCREEN_SLOW);
    if (STONE_SHIMMER_STEPS > 0.0) clear = floor(clear * STONE_SHIMMER_STEPS + 0.5) / STONE_SHIMMER_STEPS;
    return mix(1.0, STONE_SCREEN_CLEAR, clear);
}

// How much of its opacity a "Transparent" ghost block keeps at a light level (over 15,
// 0 to 1): STONE_DARK_OPACITY's, and evenly between two levels, as smooth
// lighting makes them. With night vision too.
float stoneDarkOpacity(float level) {
    float l = level * 15.0;
    vec4 o = STONE_DARK_OPACITY;
    float keep = mix(o.x, o.y, clamp(l, 0.0, 1.0));
    keep = mix(keep, o.z, clamp(l - 1.0, 0.0, 1.0));
    keep = mix(keep, o.w, clamp(l - 2.0, 0.0, 1.0));
    return mix(keep, 1.0, clamp(l - 3.0, 0.0, 1.0));
}

// How much of the night vision's glow a "Transparent" ghost block has at a light
// level (over 15, 0 to 1): all of it from STONE_NIGHT_LEVEL up.
float stoneNightGlow(float level, float night) {
    return night * clamp(level * 15.0 / STONE_NIGHT_LEVEL, 0.0, 1.0);
}

// A ghost block's colour with night vision, night 0 (none) to 1: stronger.
vec3 stoneNightColor(vec3 color, float night) {
    float grey = dot(color, vec3(0.299, 0.587, 0.114));
    vec3 strong = max(vec3(grey * STONE_NIGHT_BRIGHTNESS) + (color - grey) * STONE_NIGHT_SATURATION, 0.0);
    return mix(color, strong, night);
}

// Its colour, lit as any block's (lit), glowing where the fire leaves it
// opaque (shimmer: stoneScreenShimmer's, 1 opaque) and less where it leaves it
// clear: its texture, unlit, mixed in - read pixel-sharp, as the terrain
// shaders' sampleNearest reads it, with uv's derivatives (du, dv) taken before
// branching. (A plain texture() read of the atlas is filtered: blurry.)
// Every ghost block glows by the light other blocks cast on it (level: the
// block light's over 15, 0 to 1), STONE_SCREEN_LIT_LIGHT of the full glow at
// level 15, and is never darker than light (0 to 1) of it: so the ones with
// more light shine in the dark, but match the others where it is light. With
// night vision (night, 0 to 1) all have stronger colours, and glow by
// STONE_NIGHT_LIGHT as much as nightGlow says (0 to 1: 0 as without it).
vec3 stoneScreenGlow(vec3 lit, sampler2D atlas, vec2 uv, vec2 du, vec2 dv, float shimmer, float light, float level, float night, float nightGlow) {
    vec2 pixel = 1.0 / vec2(textureSize(atlas, 0));
    vec2 texels = uv / pixel;
    vec2 centre = round(texels) - 0.5;
    vec2 offset = clamp((texels - centre - 0.5) * pixel / max(sqrt(du * du + dv * dv), vec2(1e-9)) + 0.5, 0.0, 1.0);
    vec3 own = textureGrad(atlas, (centre + offset) * pixel, du, dv).rgb * STONE_SCREEN_GLOW_BRIGHT;
    float opaque = clamp((shimmer - STONE_SCREEN_CLEAR) / (1.0 - STONE_SCREEN_CLEAR), 0.0, 1.0);
    float full = mix(STONE_SCREEN_GLOW_LEAST, STONE_SCREEN_GLOW_MOST, opaque);
    float glow = full * mix(max(level * STONE_SCREEN_LIT_LIGHT, STONE_SCREEN_FADE_LIGHT), STONE_NIGHT_LIGHT, nightGlow);
    float least = full * mix(light, STONE_NIGHT_LIGHT, nightGlow);
    lit = stoneNightColor(lit, night);
    own = stoneNightColor(own, night);
    return max(mix(lit, max(lit, own), glow), own * least);
}
#endif
