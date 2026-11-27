extends Control

@onready var texto_rec = $TextoRec
@onready var texto_data = $TextoData

var tempo = 0.0

func _ready():
	for t in [texto_rec, texto_data]:
		t.add_theme_font_size_override("font_size", 28)
		t.add_theme_color_override("font_color", Color(1, 1, 1))
		t.add_theme_color_override("font_outline_color", Color(0, 0, 0))
		t.add_theme_constant_override("outline_size", 4)

func _process(delta):
	tempo += delta
	var bolinha = "●" if int(tempo * 1.5) % 2 == 0 else "  "
	texto_rec.text = bolinha + " REC"
	texto_rec.add_theme_color_override("font_color", Color(1, 0.15, 0.15))

	var agora = Time.get_datetime_dict_from_system()
	texto_data.text = "%02d/%02d/2009  %02d:%02d:%02d" % [agora.day, agora.month, agora.hour, agora.minute, agora.second]
