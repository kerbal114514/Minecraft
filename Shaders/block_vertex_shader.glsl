#version 130
varying vec3 v_tex_coords;
varying float v_distance;
varying vec3 v_normal;
varying float v_brightness;
varying vec3 v_vertex_pos;
in vec3 a_pos;
in vec3 a_tex_coords;
in float a_compressed;
uniform vec3 u_position;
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
        gl_Position = gl_ModelViewProjectionMatrix * vec4(a_pos, 1.0);
    else
        gl_Position = vec4(2.0, 2.0, 2.0, 1.0);
    v_tex_coords = a_tex_coords;
    vec4 view_pos = gl_ModelViewMatrix * vec4(a_pos, 1.0);
    v_distance = length(view_pos.xyz);
    v_normal = normals[normal];
    v_brightness = float(compressed / 7) / 15;
    v_vertex_pos = a_pos;
}
