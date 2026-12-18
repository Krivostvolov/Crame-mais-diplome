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
	"mental_health": "res://design/icons/mental_health.svg",
	"intelligence": "res://design/icons/intelligence.svg",
	"motivation": "res://design/icons/motivation.svg",
	"discipline": "res://design/icons/discipline.svg",
	"endurance": "res://design/icons/endurance.svg",
}

## Ordre d'affichage des caractéristiques dans la barre du haut
const ORDRE_STATS: Array[String] = ["mental_health", "intelligence", "motivation", "discipline", "endurance"]

## Barre de 10 cases dessinées : sa largeur est fixe, quelle que soit la police de l'ordinateur
class BarreStat extends Control:
	const NB_CASES := 10
	const CASE_L := 7.0
	const CASE_H := 16.0
	const ESPACE := 2.0
	const COULEUR_PLEINE := Color(0.20, 0.24, 0.33)
	const COULEUR_VIDE := Color(0.55, 0.58, 0.65)

	var valeur: int = 0

	func _init() -> void:
		custom_minimum_size = Vector2(NB_CASES * (CASE_L + ESPACE) - ESPACE, CASE_H)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func regler(v: int) -> void:
		valeur = clampi(v, 0, NB_CASES)
		queue_redraw()

	func _draw() -> void:
		for i in NB_CASES:
			var rect := Rect2(i * (CASE_L + ESPACE), 0.0, CASE_L, CASE_H)
			if i < valeur:
				draw_rect(rect, COULEUR_PLEINE)
			else:
				draw_rect(rect.grow(-0.5), COULEUR_VIDE, false, 1.0)

var _barres: Dictionary = {}
var _buffs: Array = []
var _debuffs: Array = []

func _ready() -> void:
	_construire_barres()
	_lbl_ressources.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	# Un Label ignore la souris par défaut : il faut le lui demander
	_lbl_effets.mouse_filter = Control.MOUSE_FILTER_STOP
	_lbl_effets.mouse_entered.connect(_afficher_popup)
	_lbl_effets.mouse_exited.connect(_cacher_popup)

## Remplace le texte des stats par une icône et une barre dessinée par caractéristique
func _construire_barres() -> void:
	var ligne := HBoxContainer.new()
	ligne.add_theme_constant_override("separation", 12)
	ligne.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for nom in ORDRE_STATS:
		var groupe := HBoxContainer.new()
		groupe.add_theme_constant_override("separation", 4)
		var icone := TextureRect.new()
		icone.texture = load(ICONES_STATS[nom])
		icone.custom_minimum_size = Vector2(20, 20)
		icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icone.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		groupe.add_child(icone)
		var barre := BarreStat.new()
		barre.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		groupe.add_child(barre)
		ligne.add_child(groupe)
		_barres[nom] = barre
	var parent := _lbl_stats.get_parent()
	parent.add_child(ligne)
	parent.move_child(ligne, _lbl_stats.get_index())
	_lbl_stats.visible = false

func _maj_barres(joueur: Player) -> void:
	if _barres.is_empty():
		return
	for nom in ORDRE_STATS:
		_barres[nom].regler(int(joueur.get(nom)))

## Appelé par le signal joueur_modifie de PanelCartes
func afficher(joueur: Player) -> void:
	if joueur == null:
		return
	_buffs = _lire_liste(joueur, "buffs")
	_debuffs = _lire_liste(joueur, "debuffs")
	_lbl_ressources.text = "Ressources financières : %d €" % joueur.money
	_maj_barres(joueur)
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
