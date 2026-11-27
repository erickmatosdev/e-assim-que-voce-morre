extends Node3D

@export var modo_teste = true
@export var minutos_por_dia = 40.0
@export var hora_inicial = 8.0
@export var minutos_por_dia_teste = 4.0
@export var hora_inicial_teste = 16.0
@export var duracao_transicao = 4.0
@export var neblina_dia = 0.003
@export var neblina_noite = 0.015

const SHADER_CEU = """
shader_type sky;

uniform float dia : hint_range(0.0, 1.0) = 1.0;
uniform vec3 topo_dia = vec3(0.25, 0.45, 0.8);
uniform vec3 horizonte_dia = vec3(0.72, 0.82, 0.92);
uniform vec3 topo_noite = vec3(0.01, 0.015, 0.05);
uniform vec3 horizonte_noite = vec3(0.04, 0.05, 0.1);
uniform vec3 cor_por_do_sol = vec3(0.9, 0.4, 0.2);
uniform float cobertura = 0.5;
uniform float velocidade = 0.01;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
			mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		v += a * noise(p);
		p *= 2.0;
		a *= 0.5;
	}
	return v;
}

void sky() {
	float h = clamp(EYEDIR.y, 0.0, 1.0);
	float crepusculo = 1.0 - abs(dia * 2.0 - 1.0);
	vec3 topo = mix(topo_noite, topo_dia, dia);
	vec3 hor = mix(horizonte_noite, horizonte_dia, dia);
	hor = mix(hor, cor_por_do_sol, crepusculo * 0.7);
	vec3 cor = mix(hor, topo, pow(h, 0.5));

	if (EYEDIR.y > 0.02) {
		vec2 uv = EYEDIR.xz / (EYEDIR.y + 0.15);
		uv += vec2(TIME * velocidade, TIME * velocidade * 0.4);
		float n = fbm(uv * 1.2);
		float nuvem = smoothstep(1.0 - cobertura, 1.0 - cobertura + 0.25, n);
		nuvem *= smoothstep(0.02, 0.2, EYEDIR.y);
		vec3 cor_nuvem = mix(vec3(0.03, 0.035, 0.05), vec3(0.9), dia);
		cor_nuvem = mix(cor_nuvem, cor_por_do_sol, crepusculo * 0.5);
		cor = mix(cor, cor_nuvem, nuvem * 0.9);

		vec2 s = EYEDIR.xz / (EYEDIR.y + 0.3) * 80.0;
		float estrela = step(0.9965, hash(floor(s)));
		cor += vec3(estrela) * (1.0 - dia) * (1.0 - nuvem) * 0.8;
	}
	COLOR = clamp(cor, 0.0, 1.0);
}
"""

var hora = 8.0
var sol: DirectionalLight3D
var env: Environment
var mat_ceu: ShaderMaterial
var era_dia = true

func _ready():
	sol = DirectionalLight3D.new()
	sol.shadow_enabled = true
	sol.directional_shadow_max_distance = 80.0
	add_child(sol)

	var shader = Shader.new()
	shader.code = SHADER_CEU
	mat_ceu = ShaderMaterial.new()
	mat_ceu.shader = shader
	var ceu = Sky.new()
	ceu.sky_material = mat_ceu

	env = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = ceu
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_sky_affect = 0.0

	var we = WorldEnvironment.new()
	we.environment = env
	add_child(we)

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

	var d = _luz_do_dia()
	var crepusculo = 1.0 - abs(d * 2.0 - 1.0)

	sol.rotation_degrees.x = -90.0 + (hora - 12.0) * 15.0
	sol.light_energy = d
	sol.light_color = Color(1.0, 0.4, 0.2).lerp(Color(1.0, 0.97, 0.9), smoothstep(0.0, 0.8, d))

	mat_ceu.set_shader_parameter("dia", d)

	env.ambient_light_energy = lerp(0.3, 0.8, d)
	env.ambient_light_color = Color(0.1, 0.12, 0.25).lerp(Color(0.8, 0.8, 0.85), d)
	env.fog_light_color = Color(0.03, 0.04, 0.08).lerp(Color(0.6, 0.68, 0.78), d).lerp(Color(0.8, 0.45, 0.3), crepusculo * 0.5)
	env.fog_density = lerp(neblina_noite, neblina_dia, d)
