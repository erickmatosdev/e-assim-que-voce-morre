extends DirectionalLight3D

@export var modo_teste = true

@export var minutos_por_dia = 40.0
@export var hora_inicial = 8.0

@export var minutos_por_dia_teste = 4.0
@export var hora_inicial_teste = 16.0

@export var duracao_transicao = 4.0

@export var neblina_dia = 0.008
@export var neblina_noite = 0.03

var hora = 8.0
var env: Environment
var mat_ceu: ShaderMaterial
var era_dia = true

func _ready():
	shadow_enabled = true
	directional_shadow_max_distance = 80.0

	var lista = get_tree().root.find_children("*", "WorldEnvironment", true, false)
	if lista.size() > 0:
		env = lista[0].environment
	if env:
		env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
		env.fog_enabled = true
		env.fog_sky_affect = 0.25
		env.glow_enabled = true
		env.glow_intensity = 0.6
		if env.sky and env.sky.sky_material is ShaderMaterial:
			mat_ceu = env.sky.sky_material as ShaderMaterial

	hora = hora_inicial_teste if modo_teste else hora_inicial
	era_dia = _eh_dia()

func _eh_dia() -> bool:
	return hora >= 6.0 and hora < 18.0

func _luz_do_dia() -> float:
	var m = duracao_transicao / 2.0
	if hora < 12.0:
		return smoothstep(6.0 - m, 6.0 + m, hora)
	return 1.0 - smoothstep(18.0 - m, 18.0 + m, hora)

func _process(delta):
	var minutos = minutos_por_dia_teste if modo_teste else minutos_por_dia
	var vel = 24.0 / (minutos * 60.0)
	if Input.is_key_pressed(KEY_T):
		vel *= 20.0
	hora += delta * vel
	if hora >= 24.0:
		hora -= 24.0

	var agora_dia = _eh_dia()
	if agora_dia != era_dia:
		era_dia = agora_dia
		print("AMANHECEU" if agora_dia else "ANOITECEU")

	rotation_degrees.x = -90.0 + (hora - 12.0) * 15.0

	var d = _luz_do_dia()
	var crepusculo = 1.0 - abs(d * 2.0 - 1.0)

	light_energy = lerp(0.0, 1.0, d)
	light_color = Color(1.0, 0.4, 0.2).lerp(Color(1.0, 0.97, 0.9), smoothstep(0.0, 0.8, d))

	if mat_ceu:
		mat_ceu.set_shader_parameter("dia", d)

	if env:
		env.ambient_light_energy = lerp(0.3, 1.0, d)
		env.ambient_light_color = Color(0.1, 0.12, 0.25).lerp(Color(0.8, 0.8, 0.85), d)
		env.fog_light_color = Color(0.03, 0.04, 0.08).lerp(Color(0.7, 0.78, 0.88), d).lerp(Color(0.9, 0.5, 0.35), crepusculo * 0.5)
		env.fog_density = lerp(neblina_noite, neblina_dia, d) + crepusculo * 0.008