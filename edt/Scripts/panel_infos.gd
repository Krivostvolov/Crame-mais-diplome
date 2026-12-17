extends Panel

@onready var _lbl_ressources: Label = find_child("LblRessources", true, false)
@onready var _lbl_stats: RichTextLabel = find_child("LblStats", true, false)
@onready var _lbl_effets: Label = find_child("LblEffets", true, false)
@onready var _popup: PanelContainer = find_child("Popup", true, false)
@onready var _popup_label: Label = find_child("PopupLabel", true, false)

## Noms affichés dans la barre du haut. Clé = id de l'effet (StringName).
const NOMS_EFFETS: Dictionary = {
	&"disciplined" : "Discipliné",
	&"undisciplined" : "Indiscipliné",
	&"motivated" : "Motivé",
	&"unmotivated" : "Démotivé",
	&"resilient" : "Endurant",
	&"delicate" : "Fragile",
	&"run-down" : "Épuisé",
	&"quick-witted" : "Vif d'esprit"
}

## Descriptions affichées au survol. Clé = id de l'effet (StringName).
const DESCRIPTIONS_EFFETS: Dictionary = {
	&"disciplined" : "Les pertes de santé mentale des cartes sont réduites",
	&"undisciplined" : "Les pertes de santé mentale des cartes sont augmentées",
	&"motivated" : "Les gains d'intelligence des cartes sont augmentés",
	&"unmotivated" : "Les gains d'intelligence des cartes sont réduits",
	&"resilient" : "Après une nuit blanche, tu ne sèches que le premier cours du lendemain",
	&"delicate" : "Aucune atténuation après une nuit blanche : tu sèches tous les cours du lendemain matin",
	&"run-down" : "Chaque semaine, toutes tes caractéristiques baissent de 1, et chaque carte posée te coûte 1 point de plus",
	&"quick-witted" : "Une seule séance de révision par semaine te suffit (au lieu de deux)"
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
	_buffs = _lire_liste(joueur, "buffs")
	_debuffs = _lire_liste(joueur, "debuffs")
	_lbl_ressources.text = "Ressources financières : %d €" % joueur.money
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
	return "[img width=20 height=20]%s[/img] %s" % [ICONES_STATS[nom], _etoiles(valeur)]

func _ligne_stats(joueur: Player) -> String:
	return "  ".join([
		_icone("mental_health", joueur.mental_health),
		_icone("intelligence", joueur.intelligence),
		_icone("motivation", joueur.motivation),
		_icone("discipline", joueur.discipline),
		_icone("endurance", joueur.endurance),
	])

## Stat sur 10 -> 10 cases (pleines, puis vides)
func _etoiles(v: float) -> String:
	var points := clampi(roundi(v), 0, 10)
	var pleines := points
	var vides := 10 - pleines
	var s := "▮".repeat(pleines)
	s += "▯".repeat(vides)
	return s

func _effets(liste: Array) -> String:
	if liste.is_empty():
		return ""
	var noms: PackedStringArray = []
	for e in liste:
		noms.append(_nom_effet(e))
	return ", ".join(noms)

func _nom_effet(id: StringName) -> String:
	return NOMS_EFFETS.get(id, str(id).replace("_", " ").capitalize())

## Contenu du panneau : une ligne par buff / debuff avec sa description
func _texte_popup() -> String:
	var lignes: PackedStringArray = []
	if not _buffs.is_empty():
		lignes.append("BUFFS : ")
		lignes.append_array(_lignes_effets(_buffs))
	if not _debuffs.is_empty():
		lignes.append("DÉBUFFS : ")
		lignes.append_array(_lignes_effets(_debuffs))
	return "\n".join(lignes)

func _lignes_effets(liste: Array) -> PackedStringArray:
	var lignes: PackedStringArray = []
	for e in liste:
		var desc: String = DESCRIPTIONS_EFFETS.get(e, " ")
		lignes.append("  • %s : %s" % [_nom_effet(e), desc])
	return lignes
