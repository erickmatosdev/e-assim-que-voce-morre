extends CharacterBody3D

enum Estado { VAGAR, PERSEGUIR }

@export var velocidade_andar = 1.2
@export var velocidade_correr = 2.8
@export var distancia_visao = 14.0
@export var angulo_visao = 110.0
@export var distancia_audicao = 3.5
@export var tempo_perdido = 5.0
@export var distancia_ataque = 1.3

var estado = Estado.VAGAR
var alvo: Node3D
var pegou = false
var ultima_pos = Vector3.ZERO
var tempo_sem_ver = 0.0
var dir_vagar = Vector3.ZERO
var tempo_vagar = 0.0
var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready():
	alvo = get_tree().root.find_child("jogador", true, false)

func _ve_jogador() -> bool:
	if alvo == null:
		return false
	var dif = alvo.global_position - global_position
	dif.y = 0.0
	var dist = dif.length()
	if dist <= distancia_audicao:
		return true
	if dist > distancia_visao:
		return false
	var frente = -global_transform.basis.z
	frente.y = 0.0
	var angulo = rad_to_deg(frente.normalized().angle_to(dif.normalized()))
	if angulo > angulo_visao / 2.0:
		return false
	var consulta = PhysicsRayQueryParameters3D.create(global_position, alvo.global_position)
	consulta.exclude = [get_rid()]
	var r = get_world_3d().direct_space_state.intersect_ray(consulta)
	return r.is_empty() or r.collider == alvo

func _mover_para(pos: Vector3, vel: float):
	var dif = pos - global_position
	dif.y = 0.0
	if dif.length() < 0.2:
		return
	var dir = dif.normalized()
	velocity.x = dir.x * vel
	velocity.z = dir.z * vel
	look_at(global_position + dir, Vector3.UP)

func _physics_process(delta):
	if not is_on_floor():
		velocity.y -= gravity * delta
	velocity.x = 0.0
	velocity.z = 0.0

	if alvo and not pegou:
		var viu = _ve_jogador()
		var dist = alvo.global_position.distance_to(global_position)

		if viu:
			estado = Estado.PERSEGUIR
			ultima_pos = alvo.global_position
			tempo_sem_ver = 0.0
			if dist < distancia_ataque:
				_pegar()
		elif estado == Estado.PERSEGUIR:
			tempo_sem_ver += delta
			if tempo_sem_ver > tempo_perdido:
				estado = Estado.VAGAR

		if estado == Estado.PERSEGUIR:
			_mover_para(ultima_pos, velocidade_correr)
		else:
			tempo_vagar -= delta
			if tempo_vagar <= 0.0:
				tempo_vagar = randf_range(3.0, 6.0)
				if randf() < 0.3:
					dir_vagar = Vector3.ZERO
				else:
					var a = randf() * TAU
					dir_vagar = Vector3(cos(a), 0.0, sin(a))
			if dir_vagar != Vector3.ZERO:
				_mover_para(global_position + dir_vagar, velocidade_andar)

	move_and_slide()

func _pegar():
	pegou = true
	process_mode = Node.PROCESS_MODE_ALWAYS
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	var camada = CanvasLayer.new()
	camada.layer = 100
	var fundo = ColorRect.new()
	fundo.color = Color.BLACK
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	camada.add_child(fundo)

	var texto = Label.new()
	texto.text = "SINAL PERDIDO\n\nAperte R para recomeçar"
	texto.add_theme_font_size_override("font_size", 40)
	texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texto.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	texto.set_anchors_preset(Control.PRESET_FULL_RECT)
	camada.add_child(texto)

	get_tree().current_scene.add_child(camada)
	get_tree().paused = true

func _input(event):
	if pegou and event is InputEventKey and event.pressed and event.keycode == KEY_R:
		get_tree().paused = false
		get_tree().reload_current_scene()
