extends CanvasLayer

@onready var panel: Control = $Panel
@onready var single_button: Button = $Panel/VBoxContainer/SingleButton
@onready var splitscreen_button: Button = $Panel/VBoxContainer/SplitscreenButton
@onready var address_input: LineEdit = $Panel/VBoxContainer/AddressInput
@onready var host_button: Button = $Panel/VBoxContainer/HostButton
@onready var join_button: Button = $Panel/VBoxContainer/JoinButton
@onready var status_label: Label = $Panel/VBoxContainer/StatusLabel

const DEFAULT_PORT := 9080

func _ready() -> void:
	single_button.pressed.connect(_on_single_pressed)
	splitscreen_button.pressed.connect(_on_splitscreen_pressed)
	host_button.pressed.connect(_on_host_pressed)
	join_button.pressed.connect(_on_join_pressed)

	Network.connected_ok.connect(_on_online_ready)
	Network.connection_failed.connect(_on_online_failed)

func _on_single_pressed() -> void:
	var main := get_parent()
	var player := _spawn_local(main, 1)
	_wire_local_player(main, player)
	queue_free()

func _on_splitscreen_pressed() -> void:
	var main := get_parent()

	_disable_single_player_extras(main)

	var player1 := _spawn_local(main, 1)
	var player2 := _spawn_local(main, 2)
	player2.control_scheme = 2

	var split := main.get_node("SplitScreenUI")
	var top_viewport: SubViewport = split.get_node("TopViewportContainer/TopViewport")
	var bottom_viewport: SubViewport = split.get_node("BottomViewportContainer/BottomViewport")

	var shared_world := main.get_viewport().world_3d
	top_viewport.world_3d = shared_world
	bottom_viewport.world_3d = shared_world

	var cam1: Camera3D = player1.get_node("Head/Camera")
	var cam2: Camera3D = player2.get_node("Head/Camera")
	cam1.reparent(top_viewport)
	cam2.reparent(bottom_viewport)
	cam1.current = true
	cam2.current = true

	split.visible = true

	_wire_local_player(main, player1)
	queue_free()

func _on_host_pressed() -> void:
	status_label.text = "Starting server..."
	Network.host_game(DEFAULT_PORT)

func _on_join_pressed() -> void:
	var address := address_input.text.strip_edges()
	if address.is_empty():
		status_label.text = "Enter host address first"
		return
	status_label.text = "Connecting..."
	Network.join_game(address)

func _on_online_ready() -> void:
	var main := get_parent()
	_disable_single_player_extras(main)
	status_label.text = "Connected"
	# The local player is spawned by Network (host: immediately, client: replicated by
	# the MultiplayerSpawner once the connection completes), so poll briefly for it.
	var player: Node = null
	for i in 50:
		player = Network.get_local_player()
		if player:
			break
		await get_tree().create_timer(0.1).timeout
	if player:
		_wire_local_player(main, player)
	queue_free()

func _on_online_failed() -> void:
	status_label.text = "Connection failed"

func _spawn_local(main: Node, id: int) -> Node:
	var players := main.get_node("Players")
	var player_scene := preload("res://objects/player.tscn")
	var player := player_scene.instantiate()
	player.name = str(id)
	players.add_child(player)
	return player

func _wire_local_player(main: Node, player: Node) -> void:
	if player == null:
		return
	var hud := main.get_node_or_null("HUD")
	if hud:
		player.crosshair = hud.get_node("Crosshair")
		player.health_updated.connect(hud._on_health_updated)

func _disable_single_player_extras(main: Node) -> void:
	# The API-key tester / AI prompt screen / touch controls are single-player desk toys;
	# keep them out of the way for split-screen and online sessions.
	for path in ["ApiKeyTester", "AiScreen", "TouchControls"]:
		var node := main.get_node_or_null(path)
		if node:
			node.queue_free()
