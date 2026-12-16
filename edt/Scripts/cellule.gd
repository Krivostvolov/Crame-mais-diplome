extends Panel

const COULEUR_COURS := Color(0.65, 0.79, 0.93)
const COULEUR_PAUSE := Color(0.80, 0.84, 0.91)
const COULEUR_BORDURE := Color(0.72, 0.58, 0.15)
const COULEUR_TEXTE := Color(0.12, 0.16, 0.24)

var action_card: ActionCard

## Cellule d'un cours (ou de la pause du midi si le nom est vide)
func setup_cours(nom: String, taille: int) -> void:
	var texte := nom.strip_edges()
	if texte == "":
		_appliquer(_style(COULEUR_PAUSE, 0), "Pause", taille)
	else:
		_appliquer(_style(COULEUR_COURS, 1), texte, taille)

## Cellule d'une carte posée : titre + effets sur une ligne, même couleur que la carte
func setup_carte(card: ActionCard, taille: int) -> void:
	action_card = card
	var texte := card.title + "\n" + card.format_effects().replace("\n", " · ")
	_appliquer(_style(CardView.couleur_pour(card), 1), texte, taille)

func _appliquer(style: StyleBoxFlat, texte: String, taille: int) -> void:
	# Les cellules laissent passer la souris : c'est la colonne de la grille qui gère les clics
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_stylebox_override("panel", style)
	# Le label est cherché ici (et pas dans un @onready) : ça marche même si la cellule n'est pas encore prête
	var titre := get_node_or_null("Titre") as Label
	if titre == null:
		push_error("cellule.gd : nœud Titre introuvable (enfants : %s)" % [get_children()])
		return
	titre.text = texte
	titre.add_theme_color_override("font_color", COULEUR_TEXTE)
	titre.add_theme_font_size_override("font_size", taille)

func _style(couleur: Color, bordure: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = couleur
	s.set_corner_radius_all(4)
	if bordure > 0:
		s.set_border_width_all(bordure)
		s.border_color = COULEUR_BORDURE
	return s
