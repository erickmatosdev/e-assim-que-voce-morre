extends Control

var texto_rec: Label
var texto_data: Label
var tempo_jogo = 0.0      # Controla o tempo do relógio
var tempo_real = 0.0      # Controla o piscar normal do REC (tempo real)

# Ponto de partida: 15/12/2004 às 01:20:00
var ano_inicial = 2004
var mes_inicial = 12
var dia_inicial = 15
var hora_inicial = 0
var minuto_inicial = 0
var segundo_inicial = 0

# Ajuste a velocidade aqui: 
# 1.0 = Tempo real (1 segundo = 1 segundo)
# 10.0 = 1 segundo real vale 10 segundos no jogo (mais suave)
# 60.0 = 1 segundo real vale 1 minuto no jogo
@export var velocidade_tempo: float = 10.0

func _ready():
	texto_rec = _criar_label()
	texto_data = _criar_label()
	
	texto_rec.position = Vector2(40, 30)
	texto_data.position = Vector2(40, get_viewport_rect().size.y - 70)
	
	texto_rec.add_theme_color_override("font_color", Color(1, 0.15, 0.15))

func _criar_label() -> Label:
	var l = Label.new()
	l.add_theme_font_size_override("font_size", 28)
	l.add_theme_color_override("font_color", Color(1, 1, 1))
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	l.add_theme_constant_override("outline_size", 4)
	add_child(l)
	return l

func _process(delta):
	# O tempo real avança normalmente (para o REC piscar de forma suave)
	tempo_real += delta
	
	# O tempo do jogo avança com a velocidade que você configurou
	tempo_jogo += delta * velocidade_tempo
	
	# Efeito de piscar a bolinha do REC usando o tempo real (pisca a cada 1 segundo mais ou menos)
	var bolinha = "●" if int(tempo_real * 1.5) % 2 == 0 else "  "
	texto_rec.text = bolinha + " REC"

	# Cálculos do relógio baseados no tempo do jogo
	var segundos_totais_iniciais = (hora_inicial * 3600) + (minuto_inicial * 60) + segundo_inicial
	var total_segundos_atual = segundos_totais_iniciais + int(tempo_jogo)
	
	var segundos_por_dia = 86400
	var dias_passados = total_segundos_atual / segundos_por_dia
	var segundos_restantes_no_dia = total_segundos_atual % segundos_por_dia
	
	var hora = segundos_restantes_no_dia / 3600
	var minuto = (segundos_restantes_no_dia % 3600) / 60
	var segundo = segundos_restantes_no_dia % 60
	
	var dia_atual = dia_inicial + dias_passados
	
	texto_data.text = "%02d/%02d/%d  %02d:%02d:%02d" % [dia_atual, mes_inicial, ano_inicial, hora, minuto, segundo]
