extends Panel

@onready var _lbl_ressources: Label = find_child("LblRessources", true, false)
@onready var _lbl_stats: RichTextLabel = find_child("LblStats", true, false)
@onready var _lbl_effets: Label = find_child("LblEffets", true, false)
@onready var _popup: PanelContainer = find_child("Popup", true, false)
@onready var _popup_label: Label = find_child("PopupLabel", true, false)

## Descriptions affichées au survol. Clé = id de l'effet (StringName), à compléter.
const DESCRIPTIONS_EFFETS: Dictionary = {
	&"disciplined" : "Discipline : chaque perte de santé mentale est réduite de 1",
	&"undisciplined" : "Faible discipline : chaque perte de santé mentale est augmentée de 1",
	&"motivated" : "Motivation : chaque gain d'intelligence augmente de 1",
	&"unmotivated" : "Faible motivation : chaque gain d'intelligence diminue de 1",
	&"resilient" : "Endurance : tu peux aller au deuxième cours après une nuit blanche",
	&"delicate" : "Faible endurance : après une nuit blanche, tu sèches toute la journée du lendemain",
	&"run-down" : "Toutes tes caractéristiques baissent de 1 chaque semaine"
}

const ICONES_STATS := {
	"mental_health": "res://Design/icons/mental_health.svg",
	"intelligence": "res://Design/icons/intelligence.svg",
	"motivation": "res://Design/icons/motivation.svg",
	"discipline": "res://Design/icons/discipline.svg",
	"endurance": "res://Design/icons/endurance.svg",
}

var _buffs: Array = []
var _debuffs: Array = []

func _ready() -> void:
	# Un Label ignore la souris par défaut : il faut le lui demander
	_lbl_effets.mouse_filter = Control.MOUSE_FILTER_STOP
	_lbl_effets.mouse_entered.connect(_afficher_popup)
	_lbl_effets.mouse_exited.connect(_cacher_popup)

## Appelé par le signal joueur_modifie de PanelCartes
func afficher(joueur: Player) -> void:
	if joueur == null:
		return
	joueur.refresh_buffs()
	joueur.refresh_debuffs()
	_buffs = _lire_liste(joueur, "buffs")
	_debuffs = _lire_liste(joueur, "debuffs")
	_lbl_ressources.text = "Ressources financières : %d" % joueur.money
	_lbl_stats.text = _ligne_stats(joueur)
	_lbl_effets.text = _texte_effets()
	if _popup.visible:
		_afficher_popup()   # rafraîchit le contenu si on survole pendant la mise à jour

## Ligne d'effets : n'affiche que les sections non vides
func _texte_effets() -> String:
	var morceaux: PackedStringArray = []
	if not _buffs.is_empty():
		morceaux.append("▲ %s" % _effets(_buffs))
	if not _debuffs.is_empty():
		morceaux.append("▼ %s" % _effets(_debuffs))
	if morceaux.is_empty():
		return "Aucun effet"
	return "   ".join(morceaux)

## Lit une liste d'effets sur le joueur sans planter si la propriété n'existe pas
func _lire_liste(joueur: Player, nom: String) -> Array:
	if nom in joueur:
		var v = joueur.get(nom)
		if v is Array:
			return v
	return []

func _afficher_popup() -> void:
	var texte := _texte_popup()
	if texte.is_empty():
		_popup.visible = false
		return
	_popup_label.text = texte
	_popup.reset_size()
	var pos := _lbl_effets.global_position + Vector2(0, _lbl_effets.size.y + 4)
	var ecran := get_viewport_rect().size
	pos.x = clampf(pos.x, 4.0, maxf(4.0, ecran.x - _popup.size.x - 4.0))
	pos.y = clampf(pos.y, 4.0, maxf(4.0, ecran.y - _popup.size.y - 4.0))
	_popup.global_position = pos
	_popup.visible = true

func _cacher_popup() -> void:
	_popup.visible = false

func _icone(nom: String, valeur: float) -> String:
	return "[img width=14 height=14]%s[/img] %s" % [ICONES_STATS[nom], _etoiles(valeur)]

func _ligne_stats(joueur: Player) -> String:
	return "  ".join([
		_icone("mental_health", joueur.mental_health),
		_icone("intelligence", joueur.intelligence),
		_icone("motivation", joueur.motivation),
		_icone("discipline", joueur.discipline),
		_icone("endurance", joueur.endurance),
	])

## Stat sur 10 -> 5 étoiles
func _etoiles(v: float) -> String:
	var points := clampi(roundi(v), 0, 10)
	var pleines := points / 2
	var demi := points % 2 == 1
	var vides := 5 - pleines - (1 if demi else 0)
	var s := "★".repeat(pleines)
	if demi:
		s += "[color=#8fa0c8]★[/color]"  # demi-etoile : etoile pleine plus claire (la police de l IUT n a pas le caractere demi-etoile)
	s += "[color=#9aa0a6]" + "☆".repeat(vides) + "[/color]"  # etoiles vides en gris
	return s

func _effets(liste: Array) -> String:
	if liste.is_empty():
		return ""
	var noms: PackedStringArray = []
	for e in liste:
		noms.append(_nom_effet(e))
	return ", ".join(noms)

func _nom_effet(id: StringName) -> String:
	return str(id).replace("_", " ").capitalize()

## Contenu du panneau : une ligne par buff / debuff avec sa description
func _texte_popup() -> String:
	var lignes: PackedStringArray = []
	if not _buffs.is_empty():
		lignes.append("BUFFS : ")
		lignes.append_array(_lignes_effets(_buffs))
	if not _debuffs.is_empty():
		lignes.append("DEBUFFS : ")
		lignes.append_array(_lignes_effets(_debuffs))
	return "\n".join(lignes)

func _lignes_effets(liste: Array) -> PackedStringArray:
	var lignes: PackedStringArray = []
	for e in liste:
		var desc: String = DESCRIPTIONS_EFFETS.get(e, " ")
		lignes.append("  • %s : %s" % [_nom_effet(e), desc])
	return lignes
