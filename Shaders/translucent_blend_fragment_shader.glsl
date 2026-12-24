#version 330 core
in vec2 v_pos;
out vec4 color;
uniform sampler2D opaque;
uniform sampler2D accum;
uniform sampler2D revealage;
void main() {
    vec3 opaque_color = texture(opaque, v_pos).rgb;
    vec4 accum_color = texture(accum, v_pos);
    float revealage_color = texture(revealage, v_pos).r;
    if (accum_color.a < 0.001) {
        color = vec4(opaque_color, 1.0);
    } else {
        color = vec4(accum_color.rgb / accum_color.a * (1 - revealage_color) + opaque_color * revealage_color, 1.0);
    }
}
