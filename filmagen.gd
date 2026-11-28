extends Node

@export var ligado = true
@export var linhas = 360.0
@export var desfoque = 1.5
@export var aberracao = 0.004
@export var ruido = 0.10
@export var scanline = 0.30
@export var saturacao = 1.15
@export var onda = 0.004
@export var faixa = 1.0
@export var brilho = 0.5
@export var vinheta = 0.4

# Hora que aparece no começo, em segundos (22:47:00)
@export var hora_inicio = 82020.0

const SHADER = """
shader_type canvas_item;

uniform sampler2D tela_tex : hint_screen_texture, repeat_disable, filter_linear;
uniform float linhas = 360.0;
uniform float desfoque = 1.5;
uniform float aberracao = 0.004;
uniform float ruido = 0.10;
uniform float scanline = 0.30;
uniform float saturacao = 1.15;
uniform float onda = 0.004;
uniform float faixa = 1.0;
uniform float brilho = 0.5;
uniform float vinheta = 0.4;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 res = 1.0 / SCREEN_PIXEL_SIZE;
	vec2 uv = SCREEN_UV;

	float y_linha = floor(uv.y * linhas);
	float yq = (y_linha + 0.5) / linhas;
	float tick = floor(TIME * 24.0);

	// tremida de cada linha e ondulação (mais forte na borda esquerda)
	float jitter = (hash(vec2(y_linha, tick)) - 0.5) * 0.002;
	float borda = smoothstep(0.12, 0.0, uv.x);
	float onda_borda = sin(uv.y * 45.0 + TIME * 7.0) * onda * 3.0 * borda;
	float onda_geral = sin(uv.y * 9.0 + TIME * 1.3) * onda * 0.3;

	// faixa de estática que sobe pela tela
		float pos = fract(1.0 - TIME * 0.04);
	float d = abs(uv.y - pos);
	d = min(d, 1.0 - d);
		float na_faixa = smoothstep(0.015, 0.0, d) * faixa;
	float desloc = (hash(vec2(y_linha, floor(TIME * 30.0))) - 0.5) * 0.06 * na_faixa;

	vec2 p = vec2(uv.x + jitter + onda_borda + onda_geral + desloc, yq);

	// desfoque horizontal + cores vazando
	vec2 passo = vec2(SCREEN_PIXEL_SIZE.x * desfoque, 0.0);
	vec3 col = vec3(0.0);
	for (int i = -1; i <= 1; i++) {
		vec2 o = passo * float(i);
		col.r += textureLod(tela_tex, p + o + vec2(aberracao, 0.0), 0.0).r;
		col.g += textureLod(tela_tex, p + o, 0.0).g;
		col.b += textureLod(tela_tex, p + o - vec2(aberracao, 0.0), 0.0).b;
	}
	col /= 3.0;

	// fantasma (eco) das áreas claras
	vec3 eco = textureLod(tela_tex, p - vec2(0.012, 0.0), 0.0).rgb;
	col += eco * 0.15;

	// brilho nas luzes fortes
	vec3 br = vec3(0.0);
	br += textureLod(tela_tex, p + vec2(0.012, 0.0), 0.0).rgb;
	br += textureLod(tela_tex, p - vec2(0.012, 0.0), 0.0).rgb;
	br += textureLod(tela_tex, p + vec2(0.0, 0.015), 0.0).rgb;
	br += textureLod(tela_tex, p - vec2(0.0, 0.015), 0.0).rgb;
	br /= 4.0;
	col += max(br - vec3(0.5), vec3(0.0)) * brilho;

	float gray = dot(col, vec3(0.299, 0.587, 0.114));
	col = mix(vec3(gray), col, saturacao);
	col *= vec3(1.0, 0.96, 1.05);

	// linhas de TV
	float sl = mod(y_linha, 2.0);
	col *= 1.0 - scanline * sl * 0.5;

	// chuvisco e estática
	float n = hash(vec2(floor(uv.x * res.x * 0.5), y_linha + tick * 7.0));
	col += (n - 0.5) * (ruido + na_faixa * 0.5);
	col = mix(col, vec3(n) * vec3(0.8, 0.6, 1.0), na_faixa * 0.45);

	// falhas aleatórias de linha
	float gl = step(0.996, hash(vec2(y_linha, floor(TIME * 6.0))));
	col += gl * vec3(0.25, 0.2, 0.3);

	float v = distance(uv, vec2(0.5));
	col *= 1.0 - smoothstep(0.4, 0.95, v) * vinheta;

	COLOR = vec4(clamp(col, 0.0, 1.0), 1.0);
}
"""

var rect: ColorRect
var mat: ShaderMaterial
var texto_rec: Label
var texto_data: Label
var tempo = 0.0

func _ready():
	var camada_filtro = CanvasLayer.new()
	camada_filtro.layer = 1
	add_child(camada_filtro)

	var sh = Shader.new()
	sh.code = SHADER
	mat = ShaderMaterial.new()
	mat.shader = sh

	rect = ColorRect.new()
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.material = mat
	camada_filtro.add_child(rect)
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var camada_ui = CanvasLayer.new()
	camada_ui.layer = 2
	add_child(camada_ui)

	var ui = Control.new()
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	camada_ui.add_child(ui)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	texto_rec = _criar_label(ui)
	texto_data = _criar_label(ui)
	texto_rec.position = Vector2(40, 30)

func _criar_label(pai: Control) -> Label:
	var l = Label.new()
	l.add_theme_font_size_override("font_size", 28)
	l.add_theme_color_override("font_color", Color(1, 1, 1))
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	l.add_theme_constant_override("outline_size", 4)
	pai.add_child(l)
	return l

func _process(delta):
	tempo += delta
	rect.visible = ligado
	mat.set_shader_parameter("linhas", linhas)
	mat.set_shader_parameter("desfoque", desfoque)
	mat.set_shader_parameter("aberracao", aberracao)
	mat.set_shader_parameter("ruido", ruido)
	mat.set_shader_parameter("scanline", scanline)
	mat.set_shader_parameter("saturacao", saturacao)
	mat.set_shader_parameter("onda", onda)
	mat.set_shader_parameter("faixa", faixa)
	mat.set_shader_parameter("brilho", brilho)
	mat.set_shader_parameter("vinheta", vinheta)

	var bolinha = "●" if int(tempo * 1.5) % 2 == 0 else "  "
	texto_rec.text = bolinha + " REC"
	texto_rec.add_theme_color_override("font_color", Color(1, 0.15, 0.15))

	var total = fmod(hora_inicio + tempo, 86400.0)
	var h = int(total / 3600.0)
	var m = int(fmod(total, 3600.0) / 60.0)
	var s = int(fmod(total, 60.0))
	texto_data.text = "15/12/2004  %02d:%02d:%02d" % [h, m, s]
	texto_data.position = Vector2(40, get_viewport().get_visible_rect().size.y - 70)

func _input(event):
	if event is InputEventKey and event.pressed and event.keycode == KEY_F10:
		ligado = not ligado
