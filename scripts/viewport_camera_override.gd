@tool
class_name CameraViewport
extends SubViewport

@export var camera: Camera2D:
	set(new_camera):
		if Engine.is_editor_hint():
			if camera and camera.draw.is_connected(update_view_from_camera):
				camera.draw.disconnect(update_view_from_camera)
			if new_camera:
				new_camera.draw.connect(update_view_from_camera)
			update_view_from_camera()
		camera = new_camera

@onready var child_camera := $Camera

func _ready() -> void:
	if Engine.is_editor_hint():
		size_changed.connect(update_view_from_camera)
		update_view_from_camera()

func _process(delta: float) -> void:
	if not camera or Engine.is_editor_hint():
		return
	child_camera.global_position = camera.global_position
	child_camera.zoom = camera.zoom

func update_view_from_camera() -> void:
	if not Engine.is_editor_hint() or not is_inside_tree():
		return
	if camera:
		var transform := camera.get_global_transform()
		transform.origin += camera.offset
		transform = transform.affine_inverse()
		transform = transform.scaled(camera.zoom)
		if camera.anchor_mode == Camera2D.ANCHOR_MODE_DRAG_CENTER:
			transform.origin += floor(size / 2.0)
		set_global_canvas_transform(transform)
	else:
		# Fallback to default behavior
		set_global_canvas_transform(Transform2D())
