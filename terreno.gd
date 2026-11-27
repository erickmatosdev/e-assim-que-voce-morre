@tool
extends Node3D

@export var tamanho = 200.0
@export var celulas = 100
@export var altura = 6.0
@export var escala_ruido = 0.012
@export var raio_plano = 25.0
@export var seed_mapa = 7
@export var gerar: bool = false:
	set(v):
		gerar = false
		if v and is_inside_tree():
			_construir()

var ruido: FastNoiseLite

func _ready():
	_construir()

# Outros scripts (casas, spawns) usam isto pra achar a altura do chão
func altura_em(x: float, z: float) -> float:
	var h = (ruido.get_noise_2d(x, z) * 0.5 + 0.5) * altura
	var d = Vector2(x, z).length()
	return h * smoothstep(raio_plano, raio_plano + 40.0, d)

func _construir():
	var antigo = get_node_or_null("MalhaTerreno")
	if antigo:
		remove_child(antigo)
		antigo.queue_free()

	ruido = FastNoiseLite.new()
	ruido.seed = seed_mapa
	ruido.frequency = escala_ruido

	var rng = RandomNumberGenerator.new()
	rng.seed = seed_mapa

	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var passo = tamanho / celulas
	var metade = tamanho / 2.0

	for i in range(celulas):
		for j in range(celulas):
			var x0 = -metade + i * passo
			var z0 = -metade + j * passo
			var x1 = x0 + passo
			var z1 = z0 + passo
			var p00 = Vector3(x0, altura_em(x0, z0), z0)
			var p10 = Vector3(x1, altura_em(x1, z0), z0)
			var p01 = Vector3(x0, altura_em(x0, z1), z1)
			var p11 = Vector3(x1, altura_em(x1, z1), z1)
			_tri(st, p00, p10, p01, rng)
			_tri(st, p10, p11, p01, rng)

	var mat = StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.roughness = 1.0
	st.set_material(mat)
	st.generate_normals()

	var mi = MeshInstance3D.new()
	mi.name = "MalhaTerreno"
	mi.mesh = st.commit()
	add_child(mi)
	mi.create_trimesh_collision()

func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, rng: RandomNumberGenerator):
	var h = (a.y + b.y + c.y) / 3.0
	var t = clamp(h / altura, 0.0, 1.0)
	var cor: Color
	if t < 0.5:
		cor = Color(0.20, 0.32, 0.15).lerp(Color(0.35, 0.27, 0.18), t * 2.0)
	else:
		cor = Color(0.35, 0.27, 0.18).lerp(Color(0.42, 0.42, 0.44), (t - 0.5) * 2.0)
	var v = rng.randf_range(-0.03, 0.03)
	cor = Color(cor.r + v, cor.g + v, cor.b + v)
	st.set_smooth_group(-1)
	for p in [a, b, c]:
		st.set_color(cor)
		st.add_vertex(p)
