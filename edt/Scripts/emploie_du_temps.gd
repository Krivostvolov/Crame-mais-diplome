extends Control

const CelluleScene = preload("uid://dmpsthcqgyx3l")
const NB_CRENEAUX := 30
const SIESTE_PATH := "res://cards/Data/sieste.tres"
const JOURS := 5
const DEUXIEME_COURS := 5  # créneau où commence le deuxième cours du matin

# Couleurs de l'aperçu sous la souris
const APERCU_OK_FOND := Color(0.30, 0.75, 0.40, 0.35)
const APERCU_OK_BORDURE := Color(0.20, 0.60, 0.30, 0.95)
const APERCU_KO_FOND := Color(0.85, 0.25, 0.25, 0.30)
const APERCU_KO_BORDURE := Color(0.75, 0.20, 0.20, 0.95)

@onready var card_panel: PanelCartes = %Panel
signal replacer(ActionCard)

# Éléments de la scène EmploieDuTemps.tscn (visibles et modifiables dans l'éditeur)
@onready var _zone_jours: Control = $Contenu/Tableau/ZoneJours
@onready var _jours: HBoxContainer = $Contenu/Tableau/ZoneJours/Jours
@onready var _label_aide: Label = $Contenu/Aide/LabelAide

var edt_data: EDTData = EDTData.new()
@export var semaine_active: int = 0

## Carte choisie dans le panneau, en attente d'un clic sur une case (null = aucune)
var _carte_en_main: ActionCard = null

var _modele: Dictionary = {}
var _colonnes: Array[Panel] = []
var _slot_h: float = 16.0
var _col_w: float = 100.0

var _apercu: Panel
var _style_apercu_ok: StyleBoxFlat
var _style_apercu_ko: StyleBoxFlat

func _ready() -> void:
	_modele = _copier_sans_cartes(edt_data.emploie_du_temps[0])

	var colonnes_jour := _jours.get_children()
	for jour in colonnes_jour.size():
		var colonne := colonnes_jour[jour].get_node("Colonne") as Panel
		_colonnes.append(colonne)
		# Les colonnes captent la souris : tous les clics sur la grille passent par elles
		colonne.mouse_filter = Control.MOUSE_FILTER_STOP
		colonne.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		colonne.gui_input.connect(_on_colonne_input.bind(jour))
		colonne.mouse_exited.connect(_cacher_apercu)

	_style_apercu_ok = _style_plein(APERCU_OK_FOND, APERCU_OK_BORDURE, 4, 2)
	_style_apercu_ko = _style_plein(APERCU_KO_FOND, APERCU_KO_BORDURE, 4, 2)
	_apercu = Panel.new()
	_apercu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_apercu.visible = false
	_zone_jours.add_child(_apercu)  # ajouté en dernier : dessiné par-dessus les colonnes

	card_panel.placer.connect(_on_carte_choisie)
	card_panel.semaine_changee.connect(_on_semaine_changee)
	_colonnes[0].resized.connect(_mettre_en_page)
	_maj_aide()
	_mettre_en_page.call_deferred()

## Échap : abandonne la carte choisie
func _unhandled_input(event: InputEvent) -> void:
	var touche := event as InputEventKey
	if touche == null or not touche.pressed or touche.echo:
		return
	if touche.keycode == KEY_ESCAPE and _carte_en_main != null:
		_deselectionner()
		get_viewport().set_input_as_handled()

## Les colonnes sont placées par la scène : on en déduit la taille d'un créneau pour poser les cellules
func _mettre_en_page() -> void:
	var colonne := _colonnes[0]
	if colonne.size.y < 60.0:
		return
	_slot_h = colonne.size.y / NB_CRENEAUX
	_col_w = colonne.size.x
	_remplir_tous_les_jours()

func _remplir_tous_les_jours() -> void:
	var semaine: Dictionary = edt_data.emploie_du_temps[semaine_active]
	for jour in JOURS:
		remplir_jour(jour, semaine.get(jour, []))

## Place chaque cours / carte à la hauteur exacte de son créneau
func remplir_jour(jour: int, cours_du_jour: Array) -> void:
	var colonne: Panel = _colonnes[jour]
	for enfant in colonne.get_children():
		colonne.remove_child(enfant)
		enfant.queue_free()

	var taille: int = int(clampf(_slot_h * 0.62, 9.0, 14.0))
	for c in cours_du_jour:
		var cellule = CelluleScene.instantiate()
		colonne.add_child(cellule)
		cellule.position = Vector2(1.0, c["debut"] * _slot_h + 1.0)
		cellule.size = Vector2(_col_w - 2.0, c["duree"] * _slot_h - 2.0)
		if c["type"] == 0:
			cellule.setup_cours(c["nom"], taille)
		else:
			cellule.setup_carte(c["action"], taille)

# ---------------------------------------------------------------------------
# Sélection d'une carte (1er clic) puis clic sur une case (2e clic)
# ---------------------------------------------------------------------------

## 1er clic : le joueur a cliqué sur une carte du panneau. Un 2e clic sur la même carte l'abandonne
func _on_carte_choisie(action: ActionCard) -> void:
	if _carte_en_main == action:
		_deselectionner()
		return
	_carte_en_main = action
	card_panel.marquer_selection(action)
	_cacher_apercu()
	_maj_aide()

func _deselectionner() -> void:
	_carte_en_main = null
	card_panel.marquer_selection(null)
	_cacher_apercu()
	_maj_aide()

func _maj_aide() -> void:
	if _carte_en_main != null:
		_label_aide.text = "Place « %s » : clique sur la case de départ (%s) · clic droit ou Échap pour annuler" % [
			_carte_en_main.title, _carte_en_main.format_window()]
	else:
		_label_aide.text = "Semaine %d · Choisis une carte, puis un créneau libre · Clique sur une carte posée pour la retirer" % [
			semaine_active + 1]

## Toute la souris sur la grille arrive ici (les cellules laissent passer les clics)
func _on_colonne_input(event: InputEvent, jour: int) -> void:
	var souris := event as InputEventMouse
	if souris == null:
		return
	var slot := clampi(int(souris.position.y / _slot_h), 0, NB_CRENEAUX - 1)

	var bouton := event as InputEventMouseButton
	if bouton == null:
		_maj_apercu(jour, slot)
		return
	if not bouton.pressed:
		return
	if bouton.button_index == MOUSE_BUTTON_LEFT:
		_on_clic_case(jour, slot)
		_cacher_apercu()
	elif bouton.button_index == MOUSE_BUTTON_RIGHT:
		_deselectionner()

func _on_clic_case(jour: int, slot: int) -> void:
	# Une carte est en main : on essaie de la poser ici
	if _carte_en_main != null:
		_poser_carte(_carte_en_main, jour, slot)
		return

	# Sinon : un clic sur une carte posée la retire. Les cours, eux, ne se suppriment pas.
	var entree := _entree_a(jour, slot)
	if entree.is_empty():
		return
	if entree["type"] == 1:
		_retirer_carte_posee(jour, entree)
	elif String(entree["nom"]).strip_edges() != "":
		card_panel.afficher_message("Un cours ne se supprime pas. Seules les démarches obligatoires peuvent prendre sa place.")

## Entrée (carte de préférence, sinon cours) qui occupe le créneau "slot" du jour, ou {}
func _entree_a(jour: int, slot: int) -> Dictionary:
	var cours: Array = _cours_du_jour(jour)
	for type_voulu in [1, 0]:
		for c in cours:
			if c["type"] == type_voulu and slot >= c["debut"] and slot < c["debut"] + c["duree"]:
				return c
	return {}

func _cours_du_jour(jour: int) -> Array:
	var semaine: Dictionary = edt_data.emploie_du_temps[semaine_active]
	return semaine.get(jour, [])

## Vrai si une entrée de la liste chevauche le cours "c"
func _place_prise(entrees: Array, c: Dictionary) -> bool:
	for e in entrees:
		if _chevauche(e, c):
			return true
	return false

# ---------------------------------------------------------------------------
# Aperçu sous la souris
# ---------------------------------------------------------------------------

func _maj_apercu(jour: int, slot: int) -> void:
	var debut: int
	var duree: int
	var valide: bool

	if _carte_en_main != null:
		var plan: Dictionary = _planifier(_carte_en_main, jour, slot)
		debut = plan["debut"]
		duree = _carte_en_main.duration_hours
		valide = plan["ok"]
	else:
		# Sans carte en main : on surligne en rouge la carte qu'un clic retirerait
		var entree := _entree_a(jour, slot)
		if entree.is_empty() or entree["type"] != 1:
			_cacher_apercu()
			return
		debut = entree["debut"]
		duree = entree["duree"]
		valide = false

	_apercu.add_theme_stylebox_override("panel", _style_apercu_ok if valide else _style_apercu_ko)
	_apercu.global_position = _colonnes[jour].global_position + Vector2(1.0, debut * _slot_h + 1.0)
	_apercu.size = Vector2(_col_w - 2.0, duree * _slot_h - 2.0)
	_apercu.show()

func _cacher_apercu() -> void:
	if _apercu != null:
		_apercu.hide()

# ---------------------------------------------------------------------------
# Poser une carte
# ---------------------------------------------------------------------------

## Calcule où la carte atterrit si on clique sur "slot" du jour. Renvoie {ok, debut, message, entree}.
## Règles : une même carte une seule fois par jour ; une autre carte bloque ;
## un cours ne peut être remplacé que par une carte obligatoire (démarche) ; une pause peut être remplacée.
func _planifier(action: ActionCard, jour: int, slot: int) -> Dictionary:
	var duree: int = action.duration_hours
	var fin_max: int = mini(action.end_limit, NB_CRENEAUX)
	var debut: int = clampi(slot, 0, maxi(NB_CRENEAUX - duree, 0))
	var refus := {"ok": false, "debut": debut, "message": ""}

	# Le clic doit tomber dans la plage horaire autorisée de la carte
	if slot < action.beginnig or slot >= fin_max or fin_max - action.beginnig < duree:
		refus["message"] = "« %s » ne peut pas se placer ici (%s)." % [action.title, action.format_window()]
		return refus

	# Une nuit blanche a besoin d'un lendemain dans la semaine (la sieste)
	if action.name_effect == "nuit_blanche" and jour >= JOURS - 1:
		refus["message"] = "Pas de nuit blanche le vendredi : la sieste du lendemain n'entrerait pas dans la semaine."
		return refus

	# Une même carte une seule fois par jour
	for c in _cours_du_jour(jour):
		if c["type"] == 1 and c["action"] == action:
			refus["message"] = "« %s » est déjà posée ce jour-là : une seule fois par jour." % action.title
			return refus

	# Si la carte dépasse de la plage, on la recale pour qu'elle tienne
	debut = clampi(slot, action.beginnig, fin_max - duree)
	refus["debut"] = debut

	var remplaces: Array = []
	for c in _cours_du_jour(jour):
		if c["debut"] < debut + duree and c["debut"] + c["duree"] > debut:
			if c["type"] == 1:
				refus["message"] = "« %s » occupe déjà cette place : retire-la d'abord." % c["nom"]
				return refus
			if String(c["nom"]).strip_edges() != "" and not action.is_mandatory:
				refus["message"] = "Pas pendant un cours : choisis un créneau libre (pause, début de journée, soirée)."
				return refus
			remplaces.append(c)

	var entree := {
		"debut": debut,
		"duree": duree,
		"nom": action.title,
		"type": 1,
		"action": action,
		"remplaces": remplaces
	}
	if not _garde_place_pour_obligatoires(entree, jour):
		refus["message"] = "Garde de la place pour une carte obligatoire."
		return refus

	return {"ok": true, "debut": debut, "message": "", "entree": entree}

func _poser_carte(action: ActionCard, jour: int, slot: int) -> void:
	var plan: Dictionary = _planifier(action, jour, slot)
	if not plan["ok"]:
		_refuser(action, plan["message"])  # la carte reste en main : on peut réessayer ailleurs
		return

	SoundFX.play_effect()
	var entree: Dictionary = plan["entree"]
	var semaine: Dictionary = edt_data.emploie_du_temps[semaine_active]
	var cours_du_jour: Array = semaine.get(jour, [])
	for c in entree["remplaces"]:
		cours_du_jour.erase(c)
	cours_du_jour.append(entree)
	semaine[jour] = cours_du_jour
	remplir_jour(jour, cours_du_jour)

	entree["appliques"] = card_panel.valider_placement(action)
	if card_panel.partie_terminee():
		return  # game over : la scène de fin prend le relais
	_deselectionner()
	_recalculer_cours_manques()  # les cours recouverts par une démarche comptent comme manqués
	if card_panel.partie_terminee():
		return
	if action.name_effect == "nuit_blanche":
		_planifier_sieste(action, jour)

func _refuser(action: ActionCard, message: String) -> void:
	print(message)
	card_panel.afficher_message(message)
	replacer.emit(action)

## Premier créneau libre pouvant accueillir "duree" créneaux, entre "debut" et "fin" (exclu)
func _trouver_creneau_libre(cours: Array, debut: int, fin: int, duree: int) -> int:
	var occupe := PackedByteArray()
	occupe.resize(NB_CRENEAUX)
	for c in cours:
		for i in range(c["debut"], c["debut"] + c["duree"]):
			if i >= 0 and i < NB_CRENEAUX:
				occupe[i] = 1
	var consecutif := 0
	for i in range(maxi(debut, 0), mini(fin, NB_CRENEAUX)):
		if occupe[i] == 0:
			consecutif += 1
			if consecutif >= duree:
				return i - duree + 1
		else:
			consecutif = 0
	return -1

## Évite de bloquer la partie : après "candidate" (posée sur "jour_candidat"), chaque obligatoire
## en attente doit encore pouvoir se placer sur au moins un jour. Seules les autres cartes comptent
## comme obstacles : une démarche obligatoire peut toujours être posée par-dessus un cours.
func _garde_place_pour_obligatoires(candidate: Dictionary, jour_candidat: int) -> bool:
	var semaine: Dictionary = edt_data.emploie_du_temps[semaine_active]
	for obligatoire in card_panel.manager.get_pending_mandatory_cards():
		if obligatoire == candidate["action"]:
			continue
		var trouve := false
		for jour in JOURS:
			var base: Array = semaine.get(jour, [])
			var cartes: Array = base.filter(func(c): return c["type"] == 1)
			if jour == jour_candidat:
				cartes.append(candidate)
			if _trouver_creneau_libre(cartes, obligatoire.beginnig, obligatoire.end_limit, obligatoire.duration_hours) != -1:
				trouve = true
				break
		if not trouve:
			return false
	return true

## Le lendemain commence par une Sieste qui prend la place des cours du matin.
## Après une nuit blanche : une personne endurante tient jusqu'au deuxième cours,
## une personne fragile sèche toute la journée.
func _planifier_sieste(source: ActionCard, jour: int) -> void:
	var lendemain: int = jour + 1
	if lendemain >= JOURS:
		print("Pas de lendemain dans la semaine : pas de sieste.")
		return
	var sieste: ActionCard = load(SIESTE_PATH)
	var semaine: Dictionary = edt_data.emploie_du_temps[semaine_active]
	var cours: Array = semaine.get(lendemain, [])

	var limite: int = sieste.end_limit
	var duree: int = sieste.duration_hours
	var message: String = "Demain matin, tu sèches les cours (sieste)."
	if source.name_effect == "nuit_blanche" and card_panel.player.buffs.has(&"resilient"):
		limite = DEUXIEME_COURS
		duree = DEUXIEME_COURS
		message = "Nuit blanche : demain tu sèches le premier cours, mais tu tiens jusqu'au deuxième."
	elif source.name_effect == "nuit_blanche" and card_panel.player.debuffs.has(&"delicate"):
		limite = NB_CRENEAUX
		message = "Nuit blanche : tu es trop fragile, tu sèches toute la journée de demain."

	var sans_cours: Array = cours.filter(func(c): return not (c["type"] == 0 and c["debut"] < limite))
	var debut: int = _trouver_creneau_libre(sans_cours, sieste.beginnig, limite, duree)
	if debut == -1:
		card_panel.afficher_message("Pas de sieste : ta matinée de demain est déjà prise.")
		return
	var entree_sieste := {"debut": debut, "duree": duree, "nom": sieste.title, "type": 1, "action": sieste, "limite": limite}
	sans_cours.append(entree_sieste)
	semaine[lendemain] = sans_cours
	remplir_jour(lendemain, sans_cours)
	# On mémorise les effets réellement appliqués, pour pouvoir les annuler si la carte est retirée
	entree_sieste["appliques"] = card_panel.valider_placement(sieste)
	if card_panel.partie_terminee():
		return
	card_panel.afficher_message(message)

# ---------------------------------------------------------------------------
# Semaines
# ---------------------------------------------------------------------------

## Appelé quand le joueur valide la semaine (numero = 1 à 5, l'EDT compte à partir de 0)
func _on_semaine_changee(numero: int) -> void:
	semaine_active = numero - 1
	if not edt_data.emploie_du_temps.has(semaine_active):
		edt_data.emploie_du_temps[semaine_active] = _creer_semaine_vierge()
	_remplir_tous_les_jours()
	_deselectionner()
	card_panel.nouvelle_semaine()  # le compteur de cours manqués repart de zéro

## Nouvelle semaine = copie du modèle de départ (cours de la semaine 0), sans les cartes
func _creer_semaine_vierge() -> Dictionary:
	return _copier_sans_cartes(_modele)

func _copier_sans_cartes(source: Dictionary) -> Dictionary:
	var copie: Dictionary = {}
	for jour in source:
		var cours: Array = []
		for c in source[jour]:
			if c["type"] == 0:
				cours.append(c.duplicate())
		copie[jour] = cours
	return copie

## Fond plein avec coins arrondis et liseré optionnel
func _style_plein(fond: Color, bordure: Color, rayon: int, epaisseur: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fond
	s.set_corner_radius_all(rayon)
	if epaisseur > 0:
		s.set_border_width_all(epaisseur)
		s.border_color = bordure
	return s

# ---------------------------------------------------------------------------
# Cours manqués (cours recouverts par une démarche obligatoire)
# ---------------------------------------------------------------------------

## Compte les cours manqués de la semaine et laisse le panneau en déduire la perte d'intelligence.
## Le total est recalculé à chaque fois : tout reste réversible.
func _recalculer_cours_manques() -> void:
	var total: int = 0
	var semaine: Dictionary = edt_data.emploie_du_temps[semaine_active]
	for jour in JOURS:
		for e in semaine.get(jour, []):
			if e["type"] == 1:
				for c in e.get("remplaces", []):
					if String(c["nom"]).strip_edges() != "":
						total += 1
	card_panel.set_cours_manques(total)

## Clic sur une carte posée : on la retire (effets annulés, carte de nouveau disponible)
## et les cours qu'elle recouvrait reviennent si leur place est libre
func _retirer_carte_posee(jour: int, entree: Dictionary) -> void:
	var action: ActionCard = entree["action"]
	SoundFX.play_effect()

	if action.id == &"sieste":
		card_panel.afficher_message("La sieste est automatique : elle ne peut pas être retirée.")
		return

	var semaine: Dictionary = edt_data.emploie_du_temps[semaine_active]

	var retire_sieste := false
	if action.name_effect == "nuit_blanche":
		retire_sieste = _retirer_sieste_liee(semaine, jour)

	# Retirer la carte d'origine
	var cours: Array = semaine.get(jour, [])
	var index := cours.find(entree)
	if index == -1:
		return
	cours.remove_at(index)
	_restaurer_cours_remplaces(cours, entree)
	remplir_jour(jour, cours)
	card_panel.retirer_carte(action, entree.get("appliques", {}))
	_recalculer_cours_manques()

	if retire_sieste:
		card_panel.afficher_message("« %s » retirée (avec la sieste du lendemain)." % action.title)
	else:
		card_panel.afficher_message("« %s » retirée." % action.title)

func _chevauche(a: Dictionary, b: Dictionary) -> bool:
	return a["debut"] < b["debut"] + b["duree"] and b["debut"] < a["debut"] + a["duree"]

## Remet les cours que la carte avait recouverts (sauf si autre chose occupe maintenant leur place)
func _restaurer_cours_remplaces(cours: Array, entree: Dictionary) -> void:
	for c in entree.get("remplaces", []):
		if not _place_prise(cours, c):
			cours.append(c)

## Retire la carte "sieste" du lendemain et renvoie true si trouvée.
func _retirer_sieste_liee(semaine: Dictionary, jour: int) -> bool:
	var jour_sieste := jour + 1
	if jour_sieste >= JOURS:
		return false
	var cours_lendemain: Array = semaine.get(jour_sieste, [])
	for i in range(cours_lendemain.size() - 1, -1, -1):  # parcours arrière
		var e: Dictionary = cours_lendemain[i]
		var a: ActionCard = e.get("action")
		if a and a.id == &"sieste":
			cours_lendemain.remove_at(i)
			_remettre_cours_du_matin(cours_lendemain, jour_sieste, int(e.get("limite", a.end_limit)))
			remplir_jour(jour_sieste, cours_lendemain)
			card_panel.retirer_carte(a, e.get("appliques", {}))
			return true
	return false

## Remet les cours que la sieste avait remplacés (copies du modèle de départ),
## sauf ceux dont la place est maintenant prise
func _remettre_cours_du_matin(cours: Array, jour: int, limite: int) -> void:
	for c in _modele.get(jour, []):
		if c["debut"] >= limite:
			continue
		var copie: Dictionary = c.duplicate()
		if not _place_prise(cours, copie):
			cours.append(copie)
