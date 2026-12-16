extends Panel

@onready var _lbl_ressources: Label = %LblRessources
@onready var _lbl_stats: Label = %LblStats
@onready var _lbl_effets: Label = %LblEffets
@onready var _popup: PanelContainer = %Popup
@onready var _popup_label: Label = %PopupLabel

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
	_lbl_stats.text = "❤️ %s  🧠 %s  🔥 %s  🎯 %s  💪 %s" % [
		_etoiles(joueur.mental_health),
		_etoiles(joueur.intelligence),
		_etoiles(joueur.motivation),
		_etoiles(joueur.discipline),
		_etoiles(joueur.endurance),
	]
	_lbl_effets.text = "✨ %s   💀 %s" % [_effets(_buffs), _effets(_debuffs)]
	if _popup.visible:
		_afficher_popup()   # rafraîchit le contenu si on survole pendant la mise à jour

## Lit une liste d'effets sur le joueur sans planter si la propriété n'existe pas
func _lire_liste(joueur: Player, nom: String) -> Array:
	if nom in joueur:
		var v = joueur.get(nom)
		if v is Array:
			return v
	return []

func _afficher_popup() -> void:
	_popup_label.text = _texte_popup()
	_popup.reset_size()
	var pos := _lbl_effets.global_position + Vector2(0, _lbl_effets.size.y + 4)
	var ecran := get_viewport_rect().size
	pos.x = clampf(pos.x, 4.0, maxf(4.0, ecran.x - _popup.size.x - 4.0))
	pos.y = clampf(pos.y, 4.0, maxf(4.0, ecran.y - _popup.size.y - 4.0))
	_popup.global_position = pos
	_popup.visible = true

func _cacher_popup() -> void:
	_popup.visible = false

## Stat sur 10 -> 5 étoiles
func _etoiles(v: float) -> String:
	var points := clampi(roundi(v), 0, 10)
	var pleines := points / 2
	var demi := points % 2 == 1
	var vides := 5 - pleines - (1 if demi else 0)
	var s := "★".repeat(pleines)
	if demi:
		s += "⯪"
	s += "☆".repeat(vides)
	return s

func _effets(liste: Array) -> String:
	if liste.is_empty():
		return "Aucun"
	var noms: PackedStringArray = []
	for e in liste:
		noms.append(_nom_effet(e))
	return ", ".join(noms)

func _nom_effet(id: StringName) -> String:
	return str(id).replace("_", " ").capitalize()

## Contenu du panneau : une ligne par buff / debuff avec sa description
func _texte_popup() -> String:
	var lignes: PackedStringArray = []
	lignes.append("✨ Buffs")
	lignes.append_array(_lignes_effets(_buffs))
	lignes.append("💀 Debuffs")
	lignes.append_array(_lignes_effets(_debuffs))
	return "\n".join(lignes)

func _lignes_effets(liste: Array) -> PackedStringArray:
	var lignes: PackedStringArray = []
	if liste.is_empty():
		lignes.append("  Aucun")
		return lignes
	for e in liste:
		var desc: String = DESCRIPTIONS_EFFETS.get(e, " ")
		lignes.append("  • %s : %s" % [_nom_effet(e), desc])
	return lignes
