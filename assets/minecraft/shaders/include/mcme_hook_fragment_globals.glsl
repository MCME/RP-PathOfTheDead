// RP-PathOfTheDead's own terrain features, hooked into the shader base's
// terrain fragment shaders - vanilla's and Sodium's (ResourcePackScripts/
// shaderBase, docs/shader-base.md). The base's fluid.glsl, which the fog
// block builds on, is imported.

// the fog blocks and clouds, traced from the eye (mcme_hook_vertex_globals.glsl)
flat in vec3 fogEye;
in vec4 fogLight;
// ...and the light levels, for the ghost blocks' glow and fading
in vec2 ghostLight;
#moj_import <minecraft:fog_block_config.glsl>
#moj_import <minecraft:fog_block.glsl>
// the ghost blocks' shimmer: clearer patches churning through them, built on
// the fog's noise - the fading ones' the others', widened
#moj_import <minecraft:stone_shimmer.glsl>
#moj_import <minecraft:ghost_shimmer.glsl>
// ...and the test ghost bricks', kept the same size on the screen
#moj_import <minecraft:stone_screen.glsl>
// ...and the fading ghost blocks' rising strips, on the same system
#moj_import <minecraft:ghost_screen.glsl>
