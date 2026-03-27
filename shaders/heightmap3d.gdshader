shader_type spatial;
render_mode unshaded, skip_vertex_transform;

uniform sampler2D heightmap : source_color, filter_linear, repeat_disable;
uniform float height_scale : hint_range(0.0, 2000.0) = 120.0;
uniform mat4 flashlight_projection;

varying vec3 v_world_position;

void vertex() {
	VERTEX.y = height_scale * texture(heightmap, UV).r;
	v_world_position = VERTEX;
	VERTEX = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec4 clip_space = flashlight_projection * vec4(v_world_position, 1.0);
	float depth_01 = -(clip_space.z / clip_space.w) * 0.5 + 0.5;
	ALBEDO = vec3(depth_01);
}
