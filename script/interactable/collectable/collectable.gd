extends RigidBody3D


@export var item: Item
@onready var area_3d: Area3D = $Area3D



func collect(inventory: Inventory):
	inventory.insert(item)
	queue_free()


func _on_area_3d_body_entered(body: Node3D) -> void:
	if body.has_method("collect"):
		Global.current_object = self


func _on_area_3d_body_exited(body: Node3D) -> void:
	if body.has_method("collect"):
		Global.current_object = null

func collectable():
	pass

func holdable():
	pass
