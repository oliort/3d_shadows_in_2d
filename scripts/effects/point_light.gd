@tool
extends Node2D
class_name Flashlight

@export var heightmap_viewport: SubViewport
@export var camera: Camera2D

@export var shadow_map_coverage: float = 1.4
@export var terrain_height: float = 500.0
@export var camera_3d_y: float = 0.5
@export var camera_3d_pitch: float = 0.0

@onready var viewport := $FlashlightViewport
@onready var child_camera: Camera3D = $FlashlightViewport/Node3D/Camera
@onready var mesh_instance := $FlashlightViewport/Node3D/WorldMesh

func get_texture() -> ViewportTexture:
	if viewport == null:
		return null
	return viewport.get_texture()

func _ready() -> void:
	add_to_group("point_lights")

func _process(_delta: float) -> void:
	if camera == null:
		return

	var camera_relative_position := global_position - camera.global_position
	child_camera.global_position = Vector3(camera_relative_position.x, camera_3d_y, camera_relative_position.y)
	child_camera.global_rotation_degrees = Vector3(camera_3d_pitch, 180.0 - global_rotation_degrees, 0.0)

	if mesh_instance == null or heightmap_viewport == null:
		return

	var terrain_material := mesh_instance.material_override as ShaderMaterial
	if terrain_material == null:
		return

	var flashlight_camera_transform := Transform3D(
		Basis.from_euler(
			Vector3(
				deg_to_rad(camera_3d_pitch),
				deg_to_rad(180.0 - rad_to_deg(global_rotation)),
				0.0
			),
			EulerOrder.EULER_ORDER_YXZ
		),
		Vector3(camera_relative_position.x, camera_3d_y, camera_relative_position.y)
	)
	var flashlight_camera_projection: Projection = child_camera.get_camera_projection()
	var flashlight_world_to_clip_projection: Projection = flashlight_camera_projection * Projection(flashlight_camera_transform.inverse())

	terrain_material.set_shader_parameter("flashlight_projection", flashlight_world_to_clip_projection)
	terrain_material.set_shader_parameter("height_scale", terrain_height)
	terrain_material.set_shader_parameter("heightmap", heightmap_viewport.get_texture())

	var camera_view_size := camera.get_viewport_rect().size / camera.zoom
	var world_size := camera_view_size * shadow_map_coverage
	var plane_mesh := mesh_instance.mesh as PlaneMesh
	if plane_mesh != null:
		plane_mesh.size = world_size
