extends MeshInstance3D



func _on_area_3d_body_entered(body: Node3D) -> void:
	if body is Player:
		body.on_ladder = true


func _on_area_3d_body_exited(body: Node3D) -> void:
	if body is Player:
		body.on_ladder = false
