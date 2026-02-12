extends Camera3D
var selected="blank"

func _input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var from = project_ray_origin(event.position)
		var to = from + project_ray_normal(event.position) * 1000

		var space_state = get_world_3d().direct_space_state
		var query = PhysicsRayQueryParameters3D.create(from, to)
		var result = space_state.intersect_ray(query)

		if result:
			var clicked_object = result.collider
			print("You clicked on:", clicked_object.name)
			selected=clicked_object.name
		else:
			print("Clicked on empty space at:", event.position)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
