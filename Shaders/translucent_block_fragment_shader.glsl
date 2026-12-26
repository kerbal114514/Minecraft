#version 330 core
in vec3 v_tex_coords;
in float v_distance;
in vec3 v_normal;
in float v_brightness;
in vec3 v_vertex_pos;
layout(location = 0) out vec4 FragColorAccum;
layout(location = 1) out vec4 FragColorRevealage;
uniform sampler2DArray u_texture_array;
uniform float u_render_distance;
uniform vec3 u_position;
uniform vec3 u_light_direction;
uniform float u_player_sky_light;    // [0, 1]
uniform int u_in_liquid;    // 0表示空气，1表示水
vec4 get_sky_color(float factor) {
    if (u_in_liquid == 1) return vec4(0.0, 0.0, u_player_sky_light * 0.5, 0.0);
    vec4 skyColor = vec4(0.48, 0.72, 0.93, 0.0);
    vec4 horizonColor = vec4(0.7, 0.9, 1.0, 0.0);
    vec4 final_color;
    if (factor > 0.2)
        final_color = skyColor;
    else if (factor < -0.2)
        final_color = horizonColor;
    else
        final_color = mix(horizonColor, skyColor, sin(factor * 5 * 3.1415926535 / 2) / 2 + 0.5);
    return vec4(final_color.rgb * u_player_sky_light, final_color.a);
}
void main() {
    float render_distance = u_render_distance;
    if (u_in_liquid == 1) render_distance = 32.0;
    if (v_distance > render_distance) discard;
    vec4 color = texture(u_texture_array, v_tex_coords);
    if (u_in_liquid == 1) color.rgb = mix(color.rgb, vec3(0.0, 0.0, 1.0), 0.3);
    float brightness = max(dot(u_light_direction, v_normal), 0.8);
    color.rgb *= brightness * v_brightness;
    if (render_distance - v_distance < 8.0) {
        float height = (90 - degrees(acos(dot(normalize(v_vertex_pos - u_position), vec3(0, 1, 0))))) / 90.0;
        float factor = clamp(height - 0.1, -1.0, 1.0);
        color = mix(get_sky_color(factor), color, (render_distance - v_distance) / 8.0);
    }
    color = clamp(color, vec4(0.0, 0.0, 0.0, 0.0), vec4(1.0, 1.0, 1.0, 1.0));
    float w = brightness * v_brightness * 100.0;
    FragColorAccum = vec4(color.rgb * color.a * w, color.a * w);
    FragColorRevealage = vec4(color.a, 0.0, 0.0, color.a);
}
