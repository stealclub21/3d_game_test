extends CharacterBody3D

class_name Player

@export var SPEED = 5.0
@export var JUMP_VELOCITY = 6
@export var gravity_multiplier: float = 2.5
@export var fall_multiplier: float = 1.5
@export var THROW_FORCE = 7

@export var inventory: Inventory

@onready var hand: Node3D = $head/Camera3D/hand
@onready var spot_light_3d: SpotLight3D = $head/SpotLight3D

var grabbed_object: RigidBody3D
var on_ladder: bool = false
var grabbing: bool = false
var grab_speed = 10.0
var hand_last_pos: Vector3
var hand_velocity: Vector3
var focus_counter: int = 0

func _ready() -> void:
	spot_light_3d.visible = false

func flashlight_toggle():
	if Input.is_action_just_pressed("R"):
		if spot_light_3d.visible:
			spot_light_3d.visible = false
		else:
			spot_light_3d.visible = true

func _process(delta: float) -> void:
	update_hand_velocity(delta)
	player_keybinds(delta)


func _physics_process(delta: float) -> void:
	if Global.menu_toggled:
		return
	player_movement(delta)


func _unhandled_input(event: InputEvent) -> void:
	set_focus_with_mouse_wheel(event)
	set_focus_with_keybinds(event)


func player_keybinds(delta):
	toggle_inventory()
	list_inventory()
	flashlight_toggle()
	collect()
	grab_object()
	drop_inventory_item_in_focus()
	if grabbing:
		throw_object()
		hold_object(delta)


func handle_gravity(delta):
	if not is_on_floor():
		var current_gravity = get_gravity() * gravity_multiplier
		
		if velocity.y < 0:
			current_gravity *= fall_multiplier
			
		velocity += current_gravity * delta


func player_movement(delta):
	var input_dir := Input.get_vector("A", "D", "W", "S")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	if on_ladder and not is_on_floor():
		handle_ladder_movement(input_dir)
	else:
		handle_normal_movement(delta, direction)
	move_and_slide()


func handle_normal_movement(delta, direction: Vector3) -> void:
	handle_gravity(delta)
	if Input.is_action_just_pressed("SPACE") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)


func handle_ladder_movement(input_dir: Vector2) -> void:
	velocity.x = 0
	velocity.z = 0
	
	if Input.is_action_just_pressed("SPACE"):
		on_ladder = false
		return
		
	velocity.y = -input_dir.y * SPEED


func toggle_inventory():
	if Input.is_action_just_pressed("B"):
		inventory.toggle_inventory.emit()


func collect():
	if Input.is_action_just_pressed("E") and Global.current_object and Global.current_object.has_method("collectable"):
		Global.current_object.collect(inventory)


func reset_focus_on_slot():
	for i in range(inventory.slots.size()):
		inventory.slots[i].in_focus = false


func _focus_slot(index: int):
	reset_focus_on_slot()
	inventory.slots[index].in_focus = true
	inventory.inventory_updated.emit()


func set_focus_with_keybinds(event):
	if event is InputEventKey and event.pressed:
		for i in range(inventory.slots.size()):
			if Input.is_action_just_pressed("%d" % (i + 1)):
				focus_counter = i
				_focus_slot(focus_counter)
				return


func set_focus_with_mouse_wheel(event):
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			focus_counter = clamp(focus_counter - 1, 0, inventory.slots.size() - 1)
			_focus_slot(focus_counter)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			focus_counter = clamp(focus_counter + 1, 0, inventory.slots.size() - 1)
			_focus_slot(focus_counter)


func drop_inventory_item_in_focus():
	if Input.is_action_just_pressed("Q"):
		var slot = inventory.get_slot_in_focus()
		if slot:
			if slot.amount > 0:
				slot.amount -= 1
				inventory.inventory_updated.emit()
			if slot.amount <= 0:
				slot.item = null
				inventory.inventory_updated.emit()


func grab_object():
	if Input.is_action_just_pressed("RIGHT_CLICK") and Global.current_object and not grabbing:
		grabbing = true
		grabbed_object = Global.current_object
		grabbed_object.collision_layer = 2
		grabbed_object.linear_velocity = Vector3(0.1, 3, 0.1)



func hold_object(delta):
	if grabbing and grabbed_object:
		
		grabbed_object.global_position = grabbed_object.global_position.move_toward(
			hand.global_position,
			grab_speed * delta
		)
		
		grabbed_object.global_rotation = grabbed_object.global_rotation.slerp(
			hand.global_rotation,
			grab_speed * delta
		)


func throw_object():
	if Input.is_action_just_released("RIGHT_CLICK") and grabbing and grabbed_object:
		grabbed_object.linear_velocity = hand_velocity.normalized() * THROW_FORCE
		grabbed_object.collision_layer = 1
		grabbed_object = null
		grabbing = false


func update_hand_velocity(delta):
	if grabbed_object:
		hand_velocity = (hand.global_position - hand_last_pos) / delta
	hand_last_pos = hand.global_position


#debug function
func list_inventory():
	if Input.is_action_just_pressed("I"):
		var inventory_data: Array
		for i in range(inventory.slots.size()):
			var slot = inventory.slots[i]
			if slot.item:
				var item_data: String = str(slot.item.name, " - ", slot.amount)
				inventory_data.append(item_data)
		print(inventory_data)
