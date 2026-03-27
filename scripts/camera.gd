@tool
extends Camera2D

@onready var effects := $Effects

signal state_changed

var state: CameraState = null

func _ready() -> void:
	effects.heightmap_viewport.world_2d = get_world_2d()
	effects.heightmap_viewport.camera = self
	connect("state_changed", effects.update_size)
	state = CameraState.new(self)

func _process(_delta: float) -> void:
	state.update()
	if Engine.is_editor_hint():
		global_position = state.position
		zoom = state.zoom

class CameraState:
	var parent: Camera2D
	var position: Vector2
	var zoom: Vector2
	var viewport_size: Vector2

	func _init(camera: Camera2D) -> void:
		parent = camera
		position = parent.global_position
		zoom = parent.zoom
		viewport_size = parent.get_viewport().get_visible_rect().size
		emit_update()

	func emit_update() -> void:
		parent.state_changed.emit(position, zoom, viewport_size)

	func update() -> void:
		var updated := false
		var cam_position := parent.global_position
		var cam_zoom := parent.zoom
		var view_size := parent.get_viewport().get_visible_rect().size

		if Engine.is_editor_hint():
			var vp = EditorInterface.get_editor_viewport_2d()
			var transform = vp.global_canvas_transform
			var editor_position = -(transform.get_origin() - Vector2(vp.size) / 2.0) / transform.get_scale()
			cam_position = editor_position
			cam_zoom = transform.get_scale()
			view_size = vp.size

		if viewport_size != view_size:
			viewport_size = view_size
			updated = true
		if position != cam_position:
			position = cam_position
			updated = true
		if zoom != cam_zoom:
			zoom = cam_zoom
			updated = true
		if updated:
			emit_update()
