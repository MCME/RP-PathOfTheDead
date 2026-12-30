// 26.4's copy of assets/minecraft/shaders/include/mcme_hook_fragment_main.glsl, translated by ResourcePackScripts' shader_base.py: don't edit it.
#ifndef MCME_MCME_HOOK_FRAGMENT_MAIN_GLSL
#define MCME_MCME_HOOK_FRAGMENT_MAIN_GLSL
// MCME_PASS_HAS comes from the shader base's mcme_pass.glsl (ResourcePackScripts
// d5dec3b, development). A build with an older base - production builds with
// ResourcePackScripts master - has no mcme_pass.glsl import, so fall back to
// drawing these in every pass, as that base does.
#ifndef MCME_PASS_HAS
#define MCME_PASS_HAS(kind) true
#endif
// The base has told which fluid the face is (fluid) and where on it
// (fluidHere), and drawn its water.
// the fog blocks and clouds: the fog the view passes through behind the face,
// lit by the light alone - no shading of its faces, which would show them -
// and as if under the open sky, as much as FOG_OPEN says
if (fluid == FOG_BLOCK) {
    vec4 fog = fogLook(fluidHere, fogEye, Sampler0, MCME_TEXCOORD, MCME_SECONDS, MCME_FOG_COLOR.rgb);
    color = vec4(fog.rgb * mix(lightColor.rgb, fogLight.rgb, FOG_OPEN), fog.a);
}
// the texture's derivatives, for the ghost blocks' glow (stone_screen.glsl) -
// taken here, before branching, as they must be
vec2 stoneScreenDu = dFdx(MCME_TEXCOORD);
vec2 stoneScreenDv = dFdy(MCME_TEXCOORD);
// the ghost blocks: churning fire, at a fixed size and glowing where it is
// opaque (stone_screen.glsl), more opaque than their textures
// (STONE_SCREEN_OPACITY), their blobs too (STONE_SCREEN_BLOB_OPACITY). The
// "Transparent" ones (kind 6) are the same but for their light in the dark
// (STONE_SCREEN_FADE_LIGHT, not STONE_SCREEN_LIGHT). Both glow by the light
// other blocks cast on them (ghostLight). The "Transparent" ones fade away where it is
// dark (stoneDarkOpacity). They do with night vision too, and glow
// by it as the others do only where there is light (stoneNightGlow).
if ((fluid == STONE_SHIMMER && MCME_PASS_HAS(STONE_SHIMMER)) || (fluid == GHOST_SHIMMER && MCME_PASS_HAS(GHOST_SHIMMER))) {
    float shimmer = stoneScreenShimmer(fluidHere, MCME_SECONDS);
    float light = fluid == GHOST_SHIMMER ? STONE_SCREEN_FADE_LIGHT : STONE_SCREEN_LIGHT;
    float nightGlow = fluid == GHOST_SHIMMER ? stoneNightGlow(ghostLight.y, fogLight.a) : fogLight.a;
    color.rgb = stoneScreenGlow(color.rgb, Sampler0, MCME_TEXCOORD, stoneScreenDu, stoneScreenDv, shimmer, light, ghostLight.x, fogLight.a, nightGlow);
    float blob = (1.0 - shimmer) / (1.0 - STONE_SCREEN_CLEAR);
    color.a = min(color.a * STONE_SCREEN_OPACITY, 1.0) * mix(1.0, min(STONE_SCREEN_CLEAR * STONE_SCREEN_BLOB_OPACITY, 1.0), blob);
    if (fluid == GHOST_SHIMMER) color.a *= stoneDarkOpacity(ghostLight.y);
}
// the fog blocks are kept down to 1% opacity, as Sodium keeps every translucent face: vanilla
// drops translucent terrain under 10% (its translucent_terrain pipeline's
// ALPHA_CUTOUT), which would cut this thin fog's soft edges away, face by
// face, into hard-edged blocks. So are the "Transparent" ghost blocks, for where they
// fade in the dark. Every other face keeps the pass's own.
#if defined(ALPHA_CUTOUT) && !defined(MCME_SODIUM)
float mcmeCutout = ALPHA_CUTOUT;
#undef ALPHA_CUTOUT
#define ALPHA_CUTOUT (fluid == FOG_BLOCK || (fluid == GHOST_SHIMMER && mcmeCutout < 0.3) ? 0.01 : mcmeCutout)
#endif
#endif
