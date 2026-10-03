extends CanvasLayer

@onready var joystick_area: Control = $JoystickArea
@onready var joystick_visual: Control = $JoystickArea/JoystickVisual
@onready var joystick_knob: Control = $JoystickArea/JoystickVisual/Knob
@onready var look_area: Control = $LookArea
@onready var shoot_button: Control = $ShootButton
@onready var jump_button: Control = $JumpButton
@onready var weapon_button: Control = $WeaponButton

func _get_player() -> Node:
	return Network.get_local_player()

var joystick_touch_index := -1
var joystick_center := Vector2.ZERO
var joystick_radius := 100.0
var joystick_output := Vector2.ZERO
var knob_rest_position := Vector2.ZERO

var look_touch_index := -1
var shoot_touch_index := -1
var jump_touch_index := -1
var weapon_touch_index := -1

func _ready() -> void:
	knob_rest_position = (joystick_visual.size - joystick_knob.size) / 2.0
	joystick_knob.position = knob_rest_position
	joystick_visual.visible = false

	joystick_area.gui_input.connect(_on_joystick_area_input)
	look_area.gui_input.connect(_on_look_area_input)
	shoot_button.gui_input.connect(_on_shoot_input)
	jump_button.gui_input.connect(_on_jump_input)
	weapon_button.gui_input.connect(_on_weapon_input)

	# Only relevant on touch platforms; on desktop stay hidden so it never blocks mouse look.
	visible = DisplayServer.is_touchscreen_available()

func _process(_delta: float) -> void:
	_apply_axis("move_right", clampf(joystick_output.x, 0.0, 1.0))
	_apply_axis("move_left", clampf(-joystick_output.x, 0.0, 1.0))
	_apply_axis("move_back", clampf(joystick_output.y, 0.0, 1.0))
	_apply_axis("move_forward", clampf(-joystick_output.y, 0.0, 1.0))

func _apply_axis(action: String, strength: float) -> void:
	if strength > 0.0:
		Input.action_press(action, strength)
	else:
		Input.action_release(action)

func _on_joystick_area_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and joystick_touch_index == -1:
			joystick_touch_index = event.index
			_spawn_joystick(event.position)
		elif not event.pressed and event.index == joystick_touch_index:
			_release_joystick()
	elif event is InputEventScreenDrag and event.index == joystick_touch_index:
		_drag_joystick(event.position)

func _spawn_joystick(local_pos: Vector2) -> void:
	joystick_center = local_pos
	joystick_visual.position = local_pos - joystick_visual.size / 2.0
	joystick_knob.position = knob_rest_position
	joystick_visual.visible = true
	joystick_output = Vector2.ZERO

func _drag_joystick(local_pos: Vector2) -> void:
	var offset: Vector2 = (local_pos - joystick_center).limit_length(joystick_radius)
	joystick_knob.position = knob_rest_position + offset
	joystick_output = offset / joystick_radius

func _release_joystick() -> void:
	joystick_touch_index = -1
	joystick_output = Vector2.ZERO
	joystick_visual.visible = false

func _on_look_area_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and look_touch_index == -1:
			look_touch_index = event.index
		elif not event.pressed and event.index == look_touch_index:
			look_touch_index = -1
	elif event is InputEventScreenDrag and event.index == look_touch_index:
		var player := _get_player()
		if player:
			player.handle_rotation(event.relative.x, event.relative.y, false)

# Fire/Jump/Swap are handled as raw per-finger touch (not Button press/release) so they
# keep working while the joystick and look-drag are held down by other fingers at the same time.

func _on_shoot_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and shoot_touch_index == -1:
			shoot_touch_index = event.index
			Input.action_press("shoot")
		elif not event.pressed and event.index == shoot_touch_index:
			shoot_touch_index = -1
			Input.action_release("shoot")

func _on_jump_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and jump_touch_index == -1:
			jump_touch_index = event.index
			var player := _get_player()
			if player:
				player.try_jump()
		elif not event.pressed and event.index == jump_touch_index:
			jump_touch_index = -1

func _on_weapon_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and weapon_touch_index == -1:
			weapon_touch_index = event.index
			var player := _get_player()
			if player:
				player.try_switch_weapon()
		elif not event.pressed and event.index == weapon_touch_index:
			weapon_touch_index = -1
