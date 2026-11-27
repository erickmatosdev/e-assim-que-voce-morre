extends Control

var texto_rec: Label
var texto_data: Label
var tempo = 0.0

func _ready():
	texto_rec = _criar_label()
	texto_data = _criar_label()
	
	# Posicionamento inicial
	texto_rec.position = Vector2(40, 30)
	texto_data.position = Vector2(40, get_viewport_rect().size.y - 70)
	
	# Definimos a cor vermelha do REC apenas uma vez aqui (evita repetição no _process)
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
	tempo += delta
	
	# Efeito de piscar a bolinha do REC
	var bolinha = "●" if int(tempo * 1.5) % 2 == 0 else "  "
	texto_rec.text = bolinha + " REC"

	# Atualiza a data e hora do sistema
	var agora = Time.get_datetime_dict_from_system()
	
	# Nota: O ano "2009" está fixo. Se quiser o ano atual real, troque "2009" por "%d" e adicione `agora.year` no array.
	texto_data.text = "%02d/%02d/2009  %02d:%02d:%02d" % [agora.day, agora.month, agora.hour, agora.minute, agora.second]
