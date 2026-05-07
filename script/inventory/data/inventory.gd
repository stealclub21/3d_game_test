extends Resource

class_name Inventory


signal inventory_updated
signal toggle_inventory

@export var slots: Array[Slot]
var is_open: bool = false


func insert(item: Item):
	var slot_data: Slot
	for i in range(slots.size()):
		slot_data = slots[i]
		if item == slots[i].item:
			item.slot = slots[i]
			slots[i].amount += 1
			break
		elif slots[i].item == null:
			item.slot = slots[i]
			slots[i].item = item
			slots[i].amount = 1
			break
	print(item.name)
	print(slot_data.amount)
	inventory_updated.emit()

func get_slot_in_focus():
	for i in range(0, slots.size()):
		var slot = slots[i]
		if slot.in_focus:
			return slot
