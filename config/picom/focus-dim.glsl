#version 330
// Smooth focus dimming for picom's glx backend (window-shader-fg in picom.conf).
// picom can animate opacity but not dim. So picom.conf gives unfocused windows
// opacity INACTIVE and fades opacity on focus changes, and this shader draws the
// range INACTIVE..1 as a solid window dimmed DIM..0 instead of see-through.
// Below INACTIVE (a window fading in as it opens) it is real transparency.
in vec2 texcoord;
uniform sampler2D tex;
uniform float opacity;
vec4 default_post_processing(vec4 c);

const float INACTIVE = 0.9; // must match inactive-opacity in picom.conf
const float DIM = 0.1;      // how dark unfocused windows get: 0 = not at all, 1 = black

vec4 window_shader() {
    if (opacity <= 0.0) return vec4(0.0);
    vec2 texsize = textureSize(tex, 0);
    vec4 c = texture2D(tex, texcoord / texsize, 0);
    float alpha = min(opacity / INACTIVE, 1.0);
    float d = DIM * clamp((1.0 - opacity) / (1.0 - INACTIVE), 0.0, 1.0);
    // default_post_processing multiplies by opacity (picom's inactive-dim is 0), so
    // pre-scale by alpha / opacity. Colors are premultiplied: scaling rgb darkens.
    float k = alpha / opacity;
    return default_post_processing(c * vec4(vec3(k * (1.0 - d)), k));
}
