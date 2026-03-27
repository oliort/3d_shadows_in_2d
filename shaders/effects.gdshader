shader_type canvas_item;
render_mode unshaded;

uniform sampler2D flashlight_depth : filter_nearest;
uniform mat4 flashlight_projection;

uniform vec2 camera_position;
uniform vec2 zoom;
uniform vec2 viewport_size;

vec2 get_global_from_UV(vec2 uv) {
	return camera_position + (uv - 0.5) * viewport_size / zoom;
}

void fragment() {
	vec2 position = get_global_from_UV(SCREEN_UV);
	vec2 vector_from_camera = position - camera_position;
	vec4 clip_space = flashlight_projection * vec4(vector_from_camera.x, 0.0, vector_from_camera.y, 1.0);

	if (clip_space.w <= 1e-5) {
		COLOR.a = 0.0;
	}

	vec2 depth_map_norm_uv = clip_space.xy / clip_space.w;
	vec2 flashlight_depth_texture_uv = depth_map_norm_uv * 0.5 + 0.5;
	flashlight_depth_texture_uv.y = 1.0 - flashlight_depth_texture_uv.y;

	if (any(lessThan(flashlight_depth_texture_uv, vec2(0.0))) ||
		any(greaterThan(flashlight_depth_texture_uv, vec2(1.0)))) {
		COLOR.a = 0.0;
	}

	float occluder_distance = texture(flashlight_depth, flashlight_depth_texture_uv).r;
	float ground_point_distance_from_flashlight = -(clip_space.z / clip_space.w) * 0.5 + 0.5;
	float distance_error = clamp(abs(occluder_distance - ground_point_distance_from_flashlight), 0.0, 1.0);
	COLOR.rgb = vec3(distance_error);
}

