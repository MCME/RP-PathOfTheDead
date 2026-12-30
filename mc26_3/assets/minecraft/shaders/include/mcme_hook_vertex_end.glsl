// 26.3's copy of assets/minecraft/shaders/include/mcme_hook_vertex_end.glsl, translated by ResourcePackScripts' shader_base.py: don't edit it.
#ifndef MCME_MCME_HOOK_VERTEX_END_GLSL
#define MCME_MCME_HOOK_VERTEX_END_GLSL
// Hook: a pack's own code at the very end of the terrain vertex shader's
// main(), once gl_Position and the fog distance are set - e.g. to fog a face
// as one thing with MCME_FOG_DISTANCE(its centre).
//
// A pack overrides this file; this empty one is the shader base's. See
// mcme_hook_vertex_globals.glsl and docs/shader-base.md.

// RP-PathOfTheDead: the eye, for the fog (see mcme_hook_vertex_globals.glsl)
fogEye = fogEyeOf(MCME_PROJECTION * MCME_MODELVIEW);
// ...its light under the open sky: the lightmap at this block light and the
// full sky's
#ifdef MCME_SODIUM
fogLight = texture(u_LightTex, vec2(_vert_tex_light_coord.x, 15.5 / 16.0));
#else
fogLight = minecraft_sample_lightmap(Sampler2, ivec2(UV2.x, 248));
#endif
// ...and, in its alpha, which is otherwise always 1, how much night vision the
// player has, 0 to 1, for the ghost blocks (stone_screen.glsl). Told by the
// lightmap's darkest texel, no block or sky light: night vision makes it a
// bright grey (0.6 or more), where the overworld's own is at most 0.15, and the
// Nether's and the End's are tinted.
#ifdef MCME_SODIUM
vec3 darkest = texelFetch(u_LightTex, ivec2(0), 0).rgb;
#else
vec3 darkest = minecraft_sample_lightmap(Sampler2, ivec2(0)).rgb;
#endif
float darkestLeast = min(darkest.r, min(darkest.g, darkest.b));
float darkestMost = max(darkest.r, max(darkest.g, darkest.b));
fogLight.a = smoothstep(0.3, 0.5, darkestLeast) * smoothstep(0.92, 0.97, darkestLeast / max(darkestMost, 1.0e-3));
// the block and sky light's levels over 15: 16 a level (Sodium: 8 more)
#ifdef MCME_SODIUM
ghostLight = clamp((_vert_tex_light_coord * 256.0 - 8.0) / 240.0, 0.0, 1.0);
#else
ghostLight = clamp(vec2(UV2) / 240.0, 0.0, 1.0);
#endif
ghostLight.y = max(ghostLight.x, ghostLight.y);
// ...and a fog cloud's faces pushed back (see there)
float fogPush = fogCloudPush(Sampler0, texCoord2);
if (fogPush > 0.0) {
    gl_Position = MCME_PROJECTION * MCME_MODELVIEW * vec4(fogEye + (Pos - fogEye) * (1.0 + fogPush), 1.0);
}
#endif
