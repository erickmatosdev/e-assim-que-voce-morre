extends CharacterBody3D

const SPEED = 4.0
const MOUSE_SENS = 0.003
var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")

@onready var camera = $Camera3D

func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_tecla("frente", KEY_W)
	_tecla("frente", KEY_UP)
	_tecla("tras", KEY_S)
	_tecla("tras", KEY_DOWN)
	_tecla("esquerda", KEY_A)
	_tecla("esquerda", KEY_LEFT)
	_tecla("direita", KEY_D)
	_tecla("direita", KEY_RIGHT)

func _tecla(nome, tecla):
	if not InputMap.has_action(nome):
		InputMap.add_action(nome)
	var ev = InputEventKey.new()
	ev.physical_keycode = tecla
	InputMap.action_add_event(nome, ev)

func _input(event):
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * MOUSE_SENS)
		camera.rotate_x(-event.relative.y * MOUSE_SENS)
		camera.rotation.x = clamp(camera.rotation.x, -1.4, 1.4)
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _physics_process(delta):
	if not is_on_floor():
		velocity.y -= gravity * delta
	var dir_in = Input.get_vector("esquerda", "direita", "frente", "tras")
	var dir = (transform.basis * Vector3(dir_in.x, 0, dir_in.y)).normalized()
	velocity.x = dir.x * SPEED
	velocity.z = dir.z * SPEED
	move_and_slide()
