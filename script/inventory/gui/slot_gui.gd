extends Button

class_name SlotGui

@onready var slot_bg: Sprite2D = $slot_bg
@onready var center_container: CenterContainer = $CenterContainer
@onready var frame_highlight: TextureRect = $frame_highlight

var item_gui: ItemGui

func insert(ig: ItemGui):
	item_gui = ig
	center_container.add_child(item_gui)
