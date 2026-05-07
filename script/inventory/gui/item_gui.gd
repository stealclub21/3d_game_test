extends Control

class_name ItemGui

@onready var item_texture: Sprite2D = $item_texture
@onready var label: Label = $Label

var slot: Slot

func update():
	if slot.item:
		item_texture.texture = slot.item.texutre
		item_texture.visible = true
		if slot.amount > 1:
			label.text = str(slot.amount)
			label.visible = true
		else:
			label.visible = false
	else:
		item_texture.visible = false
		label.visible = false
