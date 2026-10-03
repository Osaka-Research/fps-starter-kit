extends Node

signal connection_failed
signal connected_ok
signal player_connected(id: int)
signal player_disconnected(id: int)

const DEFAULT_PORT := 9080

var socket_peer: WebSocketMultiplayerPeer
var active := false

func host_game(port: int) -> void:
	socket_peer = WebSocketMultiplayerPeer.new()
	var err := socket_peer.create_server(port)
	if err != OK:
		connection_failed.emit()
		return
	multiplayer.multiplayer_peer = socket_peer
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	active = true
	_spawn_player(1)
	connected_ok.emit()

# address may be a bare "host:port", a bare "host" (DEFAULT_PORT used),
# or a full ws(s)://... URL (e.g. from a Cloudflare/ngrok tunnel).
func join_game(address: String) -> void:
	var url := address.strip_edges()
	if not (url.begins_with("ws://") or url.begins_with("wss://")):
		if url.begins_with("https://"):
			url = "wss://" + url.substr(8)
		elif url.begins_with("http://"):
			url = "ws://" + url.substr(7)
		elif ":" in url:
			url = "ws://" + url
		else:
			url = "ws://%s:%d" % [url, DEFAULT_PORT]

	socket_peer = WebSocketMultiplayerPeer.new()
	var err := socket_peer.create_client(url)
	if err != OK:
		connection_failed.emit()
		return
	multiplayer.multiplayer_peer = socket_peer
	multiplayer.connected_to_server.connect(func(): active = true; connected_ok.emit())
	multiplayer.connection_failed.connect(func(): connection_failed.emit())
	multiplayer.server_disconnected.connect(func(): active = false)

func _on_peer_connected(id: int) -> void:
	if multiplayer.is_server():
		_spawn_player(id)
	player_connected.emit(id)

func _on_peer_disconnected(id: int) -> void:
	var players := get_tree().current_scene.get_node_or_null("Players")
	if players and players.has_node(str(id)):
		players.get_node(str(id)).queue_free()
	player_disconnected.emit(id)

func _spawn_player(id: int) -> void:
	var players := get_tree().current_scene.get_node("Players")
	if players.has_node(str(id)):
		return
	var player_scene := preload("res://objects/player.tscn")
	var player := player_scene.instantiate()
	player.name = str(id)
	player.set_multiplayer_authority(id)
	players.add_child(player, true)

func get_local_player() -> Node:
	var main := get_tree().current_scene
	if main == null:
		return null
	var players := main.get_node_or_null("Players")
	if players == null:
		return null
	for p in players.get_children():
		if p is CharacterBody3D and p.is_multiplayer_authority():
			return p
	return null

func is_online() -> bool:
	return active
