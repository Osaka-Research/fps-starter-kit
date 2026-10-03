extends Node3D

@onready var screen_body: StaticBody3D = $ScreenBody
@onready var screen_text: Label3D = $ScreenText
@onready var http_request: HTTPRequest = $HTTPRequest
@onready var panel: Control = $CanvasLayer/Panel
@onready var endpoint_input: LineEdit = $CanvasLayer/Panel/VBoxContainer/EndpointInput
@onready var token_input: LineEdit = $CanvasLayer/Panel/VBoxContainer/TokenInput
@onready var model_input: LineEdit = $CanvasLayer/Panel/VBoxContainer/ModelInput
@onready var prompt_input: TextEdit = $CanvasLayer/Panel/VBoxContainer/PromptInput
@onready var send_button: Button = $CanvasLayer/Panel/VBoxContainer/HBoxContainer/SendButton
@onready var close_button: Button = $CanvasLayer/Panel/VBoxContainer/HBoxContainer/CloseButton
@onready var status_label: Label = $CanvasLayer/Panel/VBoxContainer/StatusLabel

var busy := false

func _ready() -> void:
	panel.hide()
	screen_body.input_event.connect(_on_screen_input_event)
	send_button.pressed.connect(_on_send_pressed)
	close_button.pressed.connect(_on_close_pressed)
	http_request.request_completed.connect(_on_request_completed)

func _on_screen_input_event(_camera: Node, event: InputEvent, _position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_open_panel()

func _open_panel() -> void:
	panel.show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var player := Network.get_local_player()
	if player:
		player.mouse_captured = false

func _on_close_pressed() -> void:
	panel.hide()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	var player := Network.get_local_player()
	if player:
		player.mouse_captured = true

func _on_send_pressed() -> void:
	if busy:
		return

	var endpoint := endpoint_input.text.strip_edges()
	var token := token_input.text.strip_edges()
	var model := model_input.text.strip_edges()
	var prompt := prompt_input.text.strip_edges()

	if endpoint.is_empty() or token.is_empty() or prompt.is_empty():
		status_label.text = "Fill endpoint, token and prompt"
		return

	busy = true
	send_button.disabled = true
	status_label.text = "Asking AI..."
	screen_text.text = "Thinking..."

	var headers := [
		"Authorization: Bearer " + token,
		"Content-Type: application/json",
	]
	var body := JSON.stringify({
		"model": model if not model.is_empty() else "gpt-4o-mini",
		"messages": [{"role": "user", "content": prompt}],
	})

	var err := http_request.request(endpoint, headers, HTTPClient.METHOD_POST, body)
	if err != OK:
		_finish("Request failed to start (%d)" % err)

func _on_request_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS:
		_finish("Connection error (%d)" % result)
		return

	var text := body.get_string_from_utf8()

	if response_code < 200 or response_code >= 300:
		_finish("FAILED (HTTP %d)\n%s" % [response_code, text])
		return

	var parsed = JSON.parse_string(text)
	if parsed == null or not parsed.has("choices") or parsed["choices"].is_empty():
		_finish("Unexpected response:\n%s" % text)
		return

	var content: String = parsed["choices"][0]["message"]["content"]
	_finish(content)

func _finish(message: String) -> void:
	busy = false
	send_button.disabled = false
	status_label.text = "Done"
	screen_text.text = message
