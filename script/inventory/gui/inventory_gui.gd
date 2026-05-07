extends Control


@onready var slots_gui: Array = $MarginContainer/GridContainer.get_children()
@onready var inventory: Inventory = preload("res://resource/inventroy/inventory.tres")
@onready var item_gui = preload("res://scene/inventory/item_gui.tscn")


func _ready() -> void:
	inventory.inventory_updated.connect(update)
	inventory.toggle_inventory.connect(toggle_visibility)
	inventory.slots[0].in_focus = true
	update()
	toggle_visibility()


func update():
	for i in range(min(inventory.slots.size(), slots_gui.size())):
		var slot: Slot = inventory.slots[i]
		if slot.in_focus:
			slots_gui[i].frame_highlight.visible = true
		elif not slot.in_focus:
			slots_gui[i].frame_highlight.visible = false
			
		if not slot.item and slots_gui[i].item_gui:
			slots_gui[i].item_gui.update()
			continue
		elif not slot.item: continue
		
		var temp_item_gui: ItemGui = slots_gui[i].item_gui
		if not temp_item_gui:
			temp_item_gui = item_gui.instantiate()
			temp_item_gui.slot = slot
			slots_gui[i].insert(temp_item_gui)
		
		temp_item_gui.update()



func toggle_visibility():
	if inventory.is_open:
		close()
	else:
		open()


func close():
	inventory.is_open = false
	visible = false


func open():
	inventory.is_open = true
	visible = true
