extends CanvasLayer

@export var ligado = true
@export var pixel_size = 3.0
@export var grain = 0.06
@export var aberration = 0.002
@export var vignette = 0.5
@export var saturation = 0.75
@export var shake = 0.001

const SHADER = """
shader_type canvas_item;

uniform sampler2D tela_tex : hint_screen_texture, repeat_disable, filter_nearest;
uniform float pixel_size = 3.0;
uniform float grain = 0.06;
uniform float aberration = 0.002;
uniform float vignette = 0.5;
uniform float saturation = 0.75;
uniform float shake = 0.001;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 res = 1.0 / SCREEN_PIXEL_SIZE;
	vec2 grid = floor(res / pixel_size);

	vec2 uv = SCREEN_UV + vec2(sin(TIME * 7.0), cos(TIME * 5.0)) * shake;
	vec2 celula = floor(uv * grid);
	uv = (celula + 0.5) / grid;

	float r = textureLod(tela_tex, uv + vec2(aberration, 0.0), 0.0).r;
	float g = textureLod(tela_tex, uv, 0.0).g;
	float b = textureLod(tela_tex, uv - vec2(aberration, 0.0), 0.0).b;
	vec3 col = vec3(r, g, b);

	float gray = dot(col, vec3(0.299, 0.587, 0.114));
	col = mix(vec3(gray), col, saturation);

	col += (hash(celula + floor(TIME * 20.0)) - 0.5) * grain;

	float d = distance(SCREEN_UV, vec2(0.5));
	col *= 1.0 - smoothstep(0.35, 0.9, d) * vignette;

	COLOR = vec4(clamp(col, 0.0, 1.0), 1.0);
}
"""

var rect: ColorRect
var mat: ShaderMaterial

func _ready():
	var sh = Shader.new()
	sh.code = SHADER
	mat = ShaderMaterial.new()
	mat.shader = sh

	rect = ColorRect.new()
	rect.name = "TelaFiltro"
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.material = mat
	add_child(rect)
	move_child(rect, 0)
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rect.visible = ligado

func _process(_delta):
	rect.visible = ligado
	mat.set_shader_parameter("pixel_size", pixel_size)
	mat.set_shader_parameter("grain", grain)
	mat.set_shader_parameter("aberration", aberration)
	mat.set_shader_parameter("vignette", vignette)
	mat.set_shader_parameter("saturation", saturation)
	mat.set_shader_parameter("shake", shake)

func _input(event):
	if event is InputEventKey and event.pressed and event.keycode == KEY_F10:
		ligado = not ligado
