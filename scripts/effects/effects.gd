@tool
extends TextureRect

@onready var heightmap_viewport := $HeightmapViewport

@export var shadow_map_coverage: float = 1.4

func update_size(camera_position: Vector2, zoom: Vector2, viewport_size: Vector2) -> void:
	var new_size := viewport_size / zoom
	position = -new_size / 2.0
	custom_minimum_size = new_size

	var shader_material := material as ShaderMaterial
	if shader_material == null:
		return
	shader_material.set_shader_parameter("camera_position", camera_position)
	shader_material.set_shader_parameter("zoom", zoom)
	shader_material.set_shader_parameter("viewport_size", viewport_size)

	# Keep heightmap larger than screen to avoid edge clipping while testing.
	heightmap_viewport.size = viewport_size * shadow_map_coverage

func process_flashlight() -> void:
	var main_camera_2d := get_parent() as Camera2D
	if main_camera_2d == null:
		return

	var flashlight: Flashlight = null
	for node in get_tree().get_nodes_in_group("point_lights"):
		if node is Flashlight and (node as Flashlight).child_camera != null:
			flashlight = node as Flashlight
			break
	if flashlight == null:
		return

	var flashlight_depth: Texture2D = flashlight.get_texture()
	if flashlight_depth == null:
		return

	var light_offset := flashlight.global_position - main_camera_2d.global_position
	var flashlight_camera_transform := Transform3D(
		Basis.from_euler(
			Vector3(
				deg_to_rad(flashlight.camera_3d_pitch),
				deg_to_rad(180.0 - rad_to_deg(flashlight.global_rotation)),
				0.0
			),
			EulerOrder.EULER_ORDER_YXZ
		),
		Vector3(light_offset.x, flashlight.camera_3d_y, light_offset.y)
	)
	var flashlight_camera_projection: Projection = flashlight.child_camera.get_camera_projection()
	var flashlight_world_to_clip_projection: Projection = flashlight_camera_projection * Projection(flashlight_camera_transform.inverse())

	var shader_material := material as ShaderMaterial
	if shader_material == null:
		return
	shader_material.set_shader_parameter("flashlight_depth", flashlight_depth)
	shader_material.set_shader_parameter("flashlight_projection", flashlight_world_to_clip_projection)

func _process(_delta: float) -> void:
	process_flashlight()
