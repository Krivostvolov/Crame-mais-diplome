extends Control

const CelluleScene = preload("uid://dmpsthcqgyx3l")
const NB_CRENEAUX := 26
const SIESTE_PATH := "res://cards/Data/sieste.tres"
const JOURS := 5
const DEUXIEME_COURS := 5  # créneau où commence le deuxième cours du matin
const NB_CARTES_MAX := 6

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

var edt_data: EDTData = load("res://edt/Scripts/EDTData.tres")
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
	# Une nouvelle partie repart sans les cartes de la précédente (la ressource EDTData est partagée)
	for semaine in edt_data.emploie_du_temps.keys():
		edt_data.emploie_du_temps[semaine] = _copier_sans_cartes(edt_data.emploie_du_temps[semaine])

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
	for jour in JOURS:
		remplir_jour(jour, _cours_du_jour(jour))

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
# Accès aux données
# ---------------------------------------------------------------------------

func _cours_du_jour(jour: int) -> Array:
	var semaine: Dictionary = edt_data.emploie_du_temps[semaine_active]
	return semaine.get(jour, [])

## Entrée (carte de préférence, sinon cours) qui occupe le créneau "slot" du jour, ou {}
func _entree_a(jour: int, slot: int) -> Dictionary:
	var cours: Array = _cours_du_jour(jour)
	for type_voulu in [1, 0]:
		for c in cours:
			if c["type"] == type_voulu and slot >= c["debut"] and slot < c["debut"] + c["duree"]:
				return c
	return {}

func _chevauche(a: Dictionary, b: Dictionary) -> bool:
	return a["debut"] < b["debut"] + b["duree"] and b["debut"] < a["debut"] + a["duree"]

## Vrai si une entrée de la liste chevauche "c"
func _place_prise(entrees: Array, c: Dictionary) -> bool:
	for e in entrees:
		if _chevauche(e, c):
			return true
	return false

## Nombre de cartes posées cette semaine (la sieste automatique ne compte pas)
func _nb_cartes_posees() -> int:
	var n := 0
	for jour in JOURS:
		for e in _cours_du_jour(jour):
			if e["type"] == 1 and e["action"].id != &"sieste":
				n += 1
	return n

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
		card_panel.afficher_message("Un cours ne se supprime pas, mais tu peux poser une carte par-dessus (le cours sera manqué).")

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
## Règles : 6 cartes max par semaine ; une même carte une seule fois par jour ; une autre carte bloque ;
## une carte peut recouvrir un cours (il compte alors comme manqué) ou une pause ;
## une nuit blanche exige que la sieste du lendemain ait de la place.
func _planifier(action: ActionCard, jour: int, slot: int) -> Dictionary:
	var duree: int = action.duration_hours
	var fin_max: int = mini(action.end_limit, NB_CRENEAUX)
	var debut: int = clampi(slot, 0, maxi(NB_CRENEAUX - duree, 0))
	var refus := {"ok": false, "debut": debut, "message": ""}

	if _nb_cartes_posees() >= NB_CARTES_MAX:
		refus["message"] = "Tu ne peux placer que %d cartes par semaine." % NB_CARTES_MAX
		return refus

	# Les cartes obligatoires encore à placer gardent leur place parmi les 6 cartes de la semaine
	if not action.is_mandatory:
		var places_gardees: int = 0
		for obligatoire in card_panel.manager.get_pending_mandatory_cards():
			places_gardees += card_panel.manager.get_remaining(obligatoire)
		if _nb_cartes_posees() + places_gardees >= NB_CARTES_MAX:
			refus["message"] = "Garde de la place : il te reste %d carte(s) obligatoire(s) à placer cette semaine." % places_gardees
			return refus
	
	var manque := _ce_qui_manque(action)
	if manque != "":
		refus["message"] = "Pas assez %s pour « %s »." % [manque, action.title]
		return refus
	var stat_de_trop := _ce_qui_est_de_trop(action)
	if stat_de_trop != "":
		refus["message"] = "Tu as déjà trop de %s pour « %s »." % [stat_de_trop.to_lower(), action.title]
		return refus

	# Le clic doit tomber dans la plage horaire autorisée de la carte
	if slot < action.beginnig or slot >= fin_max or fin_max - action.beginnig < duree:
		refus["message"] = "« %s » ne peut pas se placer ici (%s)." % [action.title, action.format_window()]
		return refus

	# Une nuit blanche a besoin d'un lendemain dans la semaine, et d'une place pour la sieste
	if action.name_effect == "sieste":
		if jour >= JOURS - 1:
			refus["message"] = "Pas de nuit blanche le vendredi : la sieste du lendemain n'entrerait pas dans la semaine."
			return refus
		if not _calculer_sieste(jour)["ok"]:
			refus["message"] = "Impossible : une carte occupe déjà le matin de demain, la sieste n'aurait pas de place."
			return refus

	# Une même carte une seule fois par jour
	for c in _cours_du_jour(jour):
		if c["type"] == 1 and c["action"] == action:
			refus["message"] = "« %s » est déjà posée ce jour-là : une seule fois par jour." % action.title
			return refus

	# Si la carte dépasse de la plage, on la recale pour qu'elle tienne
	debut = clampi(slot, action.beginnig, fin_max - duree)
	refus["debut"] = debut

	var zone := {"debut": debut, "duree": duree}
	var remplaces: Array = []
	for c in _cours_du_jour(jour):
		if not _chevauche(c, zone):
			continue
		if c["type"] == 1:
			refus["message"] = "« %s » occupe déjà cette place : retire-la d'abord." % c["nom"]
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

## Renvoie ce qui manque pour poser la carte ("" si tout va bien)
func _ce_qui_manque(action: ActionCard) -> String:
	# Une carte obligatoire doit toujours pouvoir se poser, sinon la semaine ne peut plus être validée
	if action.is_mandatory:
		return ""
	var joueur: Player = card_panel.player
	for id in Player.STAT_IDS:
		if joueur.get_stat(id) + action.get("effect_" + id) < 0:
			return "de " + action.STAT_LABELS[id]
	return ""

## Renvoie la caractéristique qui bloque la carte ("" si tout va bien).
## La carte est refusée seulement si TOUTES les caractéristiques qu'elle augmente sont déjà au maximum :
## sinon elle sert encore à quelque chose (ex. Réviser : l'intelligence monte même si la discipline est à 10).
func _ce_qui_est_de_trop(action: ActionCard) -> String:
	# Une carte obligatoire doit toujours pouvoir se poser, sinon la semaine ne peut plus être validée
	if action.is_mandatory:
		return ""
	var joueur: Player = card_panel.player
	var premiere: String = ""
	for id in Player.STAT_IDS:
		var effet: int = action.get("effect_" + id)
		if effet <= 0:
			continue
		if joueur.get_stat(id) + effet <= ActionCard.STAT_MAX:
			return ""
		if premiere == "":
			premiere = action.STAT_LABELS[id]
	return premiere

func _poser_carte(action: ActionCard, jour: int, slot: int) -> void:
	var plan: Dictionary = _planifier(action, jour, slot)
	if not plan["ok"]:
		_refuser(action, plan["message"])  # la carte reste en main : on peut réessayer ailleurs
		return

	SoundFX.play_effect()
	var entree: Dictionary = plan["entree"]
	var cours_du_jour: Array = _cours_du_jour(jour)
	for c in entree["remplaces"]:
		cours_du_jour.erase(c)
	cours_du_jour.append(entree)
	edt_data.emploie_du_temps[semaine_active][jour] = cours_du_jour
	remplir_jour(jour, cours_du_jour)

	entree["appliques"] = card_panel.valider_placement(action)
	if card_panel.partie_terminee():
		return  # game over : la scène de fin prend le relais
	_deselectionner()
	_recalculer_cours_manques()  # les cours recouverts par une démarche comptent comme manqués
	if card_panel.partie_terminee():
		return
	if action.name_effect == "sieste":
		_planifier_sieste(jour)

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
	for obligatoire in card_panel.manager.get_pending_mandatory_cards():
		if obligatoire == candidate["action"]:
			continue
		var trouve := false
		for jour in JOURS:
			var cartes: Array = _cours_du_jour(jour).filter(func(c): return c["type"] == 1)
			if jour == jour_candidat:
				cartes.append(candidate)
			if _trouver_creneau_libre(cartes, obligatoire.beginnig, obligatoire.end_limit, obligatoire.duration_hours) != -1:
				trouve = true
				break
		if not trouve:
			return false
	return true

# ---------------------------------------------------------------------------
# Sieste (conséquence d'une nuit blanche)
# ---------------------------------------------------------------------------

## Calcule la sieste imposée le lendemain d'une nuit blanche posée ce jour-là.
## Le lendemain commence par une sieste qui prend la place des cours du matin :
## une personne endurante tient jusqu'au deuxième cours, une personne fragile sèche toute la journée.
## Renvoie {ok, debut, duree, message, sieste, lendemain, gardes, retires}.
## "gardes" = entrées qui restent, "retires" = cours supprimés par la sieste.
func _calculer_sieste(jour: int) -> Dictionary:
	var lendemain: int = jour + 1
	if lendemain >= JOURS:
		return {}

	var sieste: ActionCard = load(SIESTE_PATH)
	# Après une nuit blanche, une personne endurante tient jusqu'au deuxième cours
	var tient_le_coup: bool = card_panel.player.buffs.has(&"resilient")
	var limite: int = DEUXIEME_COURS if tient_le_coup else sieste.end_limit
	var duree: int = DEUXIEME_COURS if tient_le_coup else sieste.duration_hours

	# Cours du matin supprimés par la sieste, et ce qui reste (cartes + cours après la limite)
	var du_lendemain: Array = _cours_du_jour(lendemain)
	var est_cours_du_matin := func(c): return c["type"] == 0 and c["debut"] < limite
	var retires: Array = du_lendemain.filter(est_cours_du_matin)
	var sans_cours: Array = du_lendemain.filter(func(c): return not est_cours_du_matin.call(c))
	var debut: int = _trouver_creneau_libre(sans_cours, sieste.beginnig, limite, duree)
	

	return {
		"ok": debut != -1,
		"debut": debut,
		"duree": duree,
		"limite": limite,
		"tient_le_coup": tient_le_coup,
		"sans_cours": sans_cours,
		"retires": retires,
		"sieste": sieste,
		"lendemain": lendemain,
	}

## Pose la sieste du lendemain : elle prend la place des cours du matin
## (la place a déjà été vérifiée dans _planifier)
func _planifier_sieste(jour: int) -> void:
	var plan: Dictionary = _calculer_sieste(jour)
	if plan.is_empty() or not plan["ok"]:
		return

	var sieste: ActionCard = plan["sieste"]
	var lendemain: int = plan["lendemain"]
	var cours: Array = plan["sans_cours"]

	var entree_sieste := {
		"debut": plan["debut"], "duree": plan["duree"], "nom": sieste.title,
		"type": 1, "action": sieste, "remplaces": plan["retires"]
	}
	
	cours.append(entree_sieste)
	edt_data.emploie_du_temps[semaine_active][lendemain] = cours
	remplir_jour(lendemain, cours)

	# On mémorise les effets réellement appliqués, pour pouvoir les annuler si la carte est retirée
	entree_sieste["appliques"] = card_panel.valider_placement(sieste)

	if plan["tient_le_coup"]:
		card_panel.afficher_message("Nuit blanche : demain tu sèches le premier cours, mais tu tiens jusqu'au deuxième.")
	else:
		card_panel.afficher_message("Demain matin, tu sèches les cours (sieste).")
# ---------------------------------------------------------------------------
# Semaines
# ---------------------------------------------------------------------------

## Appelé quand le joueur valide la semaine (numero = 1 à 5, l'EDT compte à partir de 0)
func _on_semaine_changee(numero: int) -> void:
	semaine_active = numero - 1
	if not edt_data.emploie_du_temps.has(semaine_active):
		edt_data.emploie_du_temps[semaine_active] = _copier_sans_cartes(_modele)
	_remplir_tous_les_jours()
	_deselectionner()
	card_panel.nouvelle_semaine()  # le compteur de cours manqués repart de zéro

## Copie d'un emploi du temps en ne gardant que les cours (sans les cartes)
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
## La sieste n'est pas comptée ici : les cours qu'elle fait sécher ne coûtent pas d'intelligence.
func _recalculer_cours_manques() -> void:
	var total: int = 0
	for jour in JOURS:
		for e in _cours_du_jour(jour):
			if e["type"] != 1 or e["action"].id == &"sieste":
				continue
			for c in e.get("remplaces", []):
				if String(c["nom"]).strip_edges() != "":
					total += 1
	card_panel.set_cours_manques(total)

# ---------------------------------------------------------------------------
# Retirer une carte posée
# ---------------------------------------------------------------------------

## Clic sur une carte posée : on la retire (effets annulés, carte de nouveau disponible)
## et les cours qu'elle recouvrait reviennent si leur place est libre
func _retirer_carte_posee(jour: int, entree: Dictionary) -> void:
	var action: ActionCard = entree["action"]
	SoundFX.play_effect()

	if action.id == &"sieste":
		card_panel.afficher_message("La sieste est automatique : elle ne peut pas être retirée.")
		return

	var cours: Array = _cours_du_jour(jour)
	if not cours.has(entree):
		return

	# Une nuit blanche emporte sa sieste du lendemain
	var retire_sieste := action.name_effect == "sieste" and _retirer_sieste_liee(jour)

	cours.erase(entree)
	_restaurer_cours_remplaces(cours, entree)
	remplir_jour(jour, cours)
	card_panel.retirer_carte(action, entree.get("appliques", {}))
	_recalculer_cours_manques()

	if retire_sieste:
		card_panel.afficher_message("« %s » retirée (avec la sieste du lendemain)." % action.title)
	else:
		card_panel.afficher_message("« %s » retirée." % action.title)

## Remet les cours que l'entrée avait recouverts (sauf si autre chose occupe maintenant leur place)
func _restaurer_cours_remplaces(cours: Array, entree: Dictionary) -> void:
	for c in entree.get("remplaces", []):
		if not _place_prise(cours, c):
			cours.append(c)

## Retire la sieste du lendemain (et remet les cours séchés). Renvoie true si trouvée.
func _retirer_sieste_liee(jour: int) -> bool:
	var lendemain: int = jour + 1
	if lendemain >= JOURS:
		return false
	var cours: Array = _cours_du_jour(lendemain)
	for e in cours:
		if e["type"] == 1 and e["action"].id == &"sieste":
			cours.erase(e)
			_restaurer_cours_remplaces(cours, e)
			remplir_jour(lendemain, cours)
			card_panel.retirer_carte(e["action"], e.get("appliques", {}))
			return true
	return false
