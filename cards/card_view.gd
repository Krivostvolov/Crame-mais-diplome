class_name CardView
extends PanelContainer

signal card_clicked(view: CardView)

@onready var _title: Label = %Title
@onready var _description: Label = %Description
@onready var _effects: Label = %Effects
@onready var _button: Button = %Button

var card: ActionCard

const STAT_COULEURS: Dictionary[StringName, Color] = {
	&"mental_health": Color("809bce"),
	&"intelligence": Color("ccd5ae"),
	&"motivation": Color("cdc1ff"),
	&"money": Color("d9b26a"),
}
const COULEUR_OBLIGATOIRE := Color("f4acb7")
const COULEUR_DEFAUT := Color("d1cfe2")

## Couleur d'une carte : rose si obligatoire, sinon selon la stat qu'elle fait le plus gagner
static func couleur_pour(c: ActionCard) -> Color:
	if c.is_mandatory:
		return COULEUR_OBLIGATOIRE
	var effets := c.get_effects()
	var stat_id: StringName = &""
	var meilleur: int = 0
	for id in effets:
		var v: int = effets[id]
		if v > meilleur:
			meilleur = v
			stat_id = id
	return STAT_COULEURS.get(stat_id, COULEUR_DEFAUT)

## Le bouton prend le style du thème commun (fond blanc, contour doré)
## au lieu de celui écrit dans la scène (bleu, "flat")
static func utiliser_style_du_theme(bouton: Button) -> void:
	bouton.flat = false
	for nom in ["normal", "hover", "pressed", "disabled"]:
		bouton.remove_theme_stylebox_override(nom)
	for nom in ["font_color", "font_hover_color", "font_pressed_color", "font_disabled_color"]:
		bouton.remove_theme_color_override(nom)

func setup(c: ActionCard) -> void:
	card = c
	_title.text = card.title
	_description.text = card.description
	_effects.text = card.format_effects()
	_button.text = "Placer"
	tooltip_text = c.description

	var style := StyleBoxFlat.new()
	style.bg_color = couleur_pour(card)
	add_theme_stylebox_override("panel", style)
	utiliser_style_du_theme(_button)
	if _title != null:
		_title.add_theme_font_size_override("font_size", 13)
	if _description != null:
		_description.add_theme_font_size_override("font_size", 10)
		_description.text = card.format_placement()
	if _description != null:
		_description.add_theme_font_size_override("font_size", 10)

func _ready() -> void:
	_button.pressed.connect(_on_bouton_pressed)

func _on_bouton_pressed():
	SoundFX.play_effect()
	card_clicked.emit(self)
