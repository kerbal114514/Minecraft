#version 330 core
layout(location = 0) in vec3 a_pos;
layout(location = 1) in vec3 a_tex_coords;
layout(location = 2) in float a_compressed;
out vec3 v_tex_coords;
out float v_distance;
out vec3 v_normal;
out float v_brightness;
out vec3 v_vertex_pos;
uniform vec3 u_position;
uniform mat4 u_mvp;
const vec3 normals[7] = vec3[](
    vec3(0.0, 0.0, 0.0),
    vec3(1.0, 0.0, 0.0),
    vec3(-1.0, 0.0, 0.0),
    vec3(0.0, 1.0, 0.0),
    vec3(0.0, -1.0, 0.0),
    vec3(0.0, 0.0, 1.0),
    vec3(0.0, 0.0, -1.0)
);
const bool transparent[11] = bool[](false, false, false, false, false, false, false, true, false, true, false);
void main() {
    int compressed = int(floor(a_compressed + 0.5));
    int normal = compressed % 7;
    int texture_idx = int(floor(a_tex_coords.z + 0.5f));
    if (normal >= 1 && (transparent[texture_idx] || dot(normals[normal], u_position - a_pos) >= 0))
        gl_Position = u_mvp * vec4(a_pos, 1.0);
    else
        gl_Position = vec4(2.0, 2.0, 2.0, 1.0);
    v_tex_coords = a_tex_coords;
    v_distance = length(a_pos - u_position);
    v_normal = normals[normal];
    v_brightness = float(compressed / 7) / 15;
    v_vertex_pos = a_pos;
}
