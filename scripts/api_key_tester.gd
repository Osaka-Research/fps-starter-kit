extends Node3D

@onready var http_request: HTTPRequest = $HTTPRequest
@onready var indicator: MeshInstance3D = $IndicatorMesh
@onready var result_label: Label3D = $ResultLabel3D
@onready var url_input: LineEdit = $CanvasLayer/UI/VBoxContainer/UrlInput
@onready var key_input: LineEdit = $CanvasLayer/UI/VBoxContainer/KeyInput
@onready var test_button: Button = $CanvasLayer/UI/VBoxContainer/TestButton
@onready var status_label: Label = $CanvasLayer/UI/VBoxContainer/StatusLabel
@onready var fullscreen_button: Button = $CanvasLayer/UI/VBoxContainer/FullscreenButton

var testing := false

func _ready() -> void:
	test_button.pressed.connect(_on_test_pressed)
	fullscreen_button.pressed.connect(_on_fullscreen_pressed)
	http_request.request_completed.connect(_on_request_completed)
	_set_indicator_color(Color(0.5, 0.5, 0.5))

func _on_fullscreen_pressed() -> void:
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

func _process(delta: float) -> void:
	if testing:
		indicator.rotate_y(delta * 4.0)

func _on_test_pressed() -> void:
	var url := url_input.text.strip_edges()
	var key := key_input.text.strip_edges()

	if url.is_empty() or key.is_empty():
		_show_result(false, "Enter both URL and API key")
		return

	testing = true
	test_button.disabled = true
	status_label.text = "Testing..."
	result_label.text = "Testing..."
	_set_indicator_color(Color(0.9, 0.8, 0.1))

	var headers := ["Authorization: Bearer " + key]
	var err := http_request.request(url, headers, HTTPClient.METHOD_GET)
	if err != OK:
		_show_result(false, "Request failed to start (%d)" % err)

func _on_request_completed(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS:
		_show_result(false, "Connection error (%d)" % result)
		return

	if response_code >= 200 and response_code < 300:
		_show_result(true, "SUCCESS (HTTP %d)" % response_code)
	else:
		_show_result(false, "FAILED (HTTP %d)" % response_code)

func _show_result(success: bool, message: String) -> void:
	testing = false
	test_button.disabled = false
	indicator.rotation = Vector3.ZERO
	status_label.text = message
	result_label.text = "SUCCESS" if success else "FAILED"
	_set_indicator_color(Color(0.1, 0.9, 0.2) if success else Color(0.9, 0.1, 0.1))

func _set_indicator_color(color: Color) -> void:
	var mat: StandardMaterial3D = indicator.get_surface_override_material(0)
	if mat == null:
		mat = StandardMaterial3D.new()
		indicator.set_surface_override_material(0, mat)
	mat.albedo_color = color
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = 1.5
