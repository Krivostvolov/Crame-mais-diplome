extends Control

const CelluleScene = preload("uid://dmpsthcqgyx3l")
const NB_CRENEAUX := 30
const SIESTE_PATH := "res://cards/Data/sieste.tres"
const JOURS := 7
const DEUXIEME_COURS := 5  # créneau où commence le deuxième cours du matin

# Couleurs de la grille (crème et or, comme le thème commun)
const NOMS_JOURS: Array[String] = ["Lundi", "Mardi", "Mercredi", "Jeudi", "Vendredi", "Samedi", "Dimanche"]

@onready var card_panel: PanelCartes = %Panel
signal replacer(ActionCard)

# Éléments de la scène EmploieDuTemps.tscn (visibles et modifiables dans l'éditeur)
@onready var _fond: ColorRect = $Fond
@onready var _heures: VBoxContainer = $Contenu/Tableau/Heures/Plage
@onready var _jours: HBoxContainer = $Contenu/Tableau/ZoneJours/Jours
@onready var _lignes: VBoxContainer = $Contenu/Tableau/ZoneJours/Lignes
@onready var _btn_prev: Button = $Contenu/Navigation/BtnPrev
@onready var _btn_next: Button = $Contenu/Navigation/BtnNext
@onready var _label_jour: Label = $Contenu/Navigation/LabelJour

var edt_data: EDTData = EDTData.new()
@export var semaine_active: int = 0
var jour_actif: int = 0

var _modele: Dictionary = {}
var _colonnes: Array[Panel] = []
var _entetes: Array[Label] = []
var _slot_h: float = 16.0
var _col_w: float = 100.0

func _ready() -> void:
	_modele = _copier_sans_cartes(edt_data.emploie_du_temps[0])
	for colonne_jour in _jours.get_children():
		_entetes.append(colonne_jour.get_node("Entete") as Label)
		_colonnes.append(colonne_jour.get_node("Colonne") as Panel)
	_btn_prev.pressed.connect(_on_prev)
	_btn_next.pressed.connect(_on_next)
	card_panel.placer.connect(ajouter_carte)
	card_panel.semaine_changee.connect(_on_semaine_changee)
	_colonnes[0].resized.connect(_mettre_en_page)
	_mettre_en_page.call_deferred()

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
	afficher_jour(jour_actif)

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
			cellule.clic_carte.connect(_on_clic_carte.bind(jour, c), CONNECT_DEFERRED)

func afficher_jour(jour: int) -> void:
	jour_actif = clampi(jour, 0, JOURS - 1)
	for j in JOURS:
		var alpha := 1.0 if j == jour_actif else 0.45
		_colonnes[j].modulate = Color(1, 1, 1, alpha)
		_entetes[j].modulate = Color(1, 1, 1, alpha)
	_label_jour.text = "%s · semaine %d" % [NOMS_JOURS[jour_actif], semaine_active + 1]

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

func ajouter_carte(action: ActionCard) -> void:
	var semaine: Dictionary = edt_data.emploie_du_temps[semaine_active]
	var cours_du_jour: Array = semaine.get(jour_actif, [])

	if not action.is_allowed_on_day(jour_actif):
		_refuser(action, "« %s » : seulement %s." % [action.title, action.format_days()])
		return

	var debut_libre := _trouver_creneau_libre(cours_du_jour, action.beginnig, action.end_limit, action.duration_hours)
	if debut_libre == -1:
		_refuser(action, "Pas de place pour « %s » (%s) ce jour-là." % [action.title, action.format_window()])
		return

	var nouvelle_entree := {
		"debut": debut_libre,
		"duree": action.duration_hours,
		"nom": action.title,
		"type": 1,
		"action": action
	}
	if not _garde_place_pour_obligatoires(nouvelle_entree):
		_refuser(action, "Garde de la place pour une carte obligatoire.")
		return

	cours_du_jour.append(nouvelle_entree)
	semaine[jour_actif] = cours_du_jour
	remplir_jour(jour_actif, cours_du_jour)
	afficher_jour(jour_actif)
	nouvelle_entree["appliques"] = card_panel.valider_placement(action)
	if action.name_effect == "nuit_blanche" || action.name_effect == "job_weekday":
		_planifier_sieste(action)

func _refuser(action: ActionCard, message: String) -> void:
	print(message)
	card_panel.afficher_message(message)
	replacer.emit(action)

## Évite de bloquer la partie : après "candidate", chaque obligatoire en attente
## doit encore pouvoir se placer sur au moins un jour autorisé
func _garde_place_pour_obligatoires(candidate: Dictionary) -> bool:
	var semaine: Dictionary = edt_data.emploie_du_temps[semaine_active]
	for obligatoire in card_panel.manager.get_pending_mandatory_cards():
		if obligatoire == candidate["action"]:
			continue
		var trouve := false
		for jour in JOURS:
			if not obligatoire.is_allowed_on_day(jour):
				continue
			var base: Array = semaine.get(jour, [])
			var cours: Array = base.duplicate()
			if jour == jour_actif:
				cours.append(candidate)
			if _trouver_creneau_libre(cours, obligatoire.beginnig, obligatoire.end_limit, obligatoire.duration_hours) != -1:
				trouve = true
				break
		if not trouve:
			return false
	return true

## Le lendemain commence par une Sieste qui prend la place des cours du matin
func _planifier_sieste(source: ActionCard) -> void:
	if jour_actif >= 6:
		print("Pas de lendemain dans la semaine : pas de sieste.")
		return
	var sieste: ActionCard = load(SIESTE_PATH)
	var semaine: Dictionary = edt_data.emploie_du_temps[semaine_active]
	var lendemain: int = jour_actif + 1
	var cours: Array = semaine.get(lendemain, [])
	# Apres une nuit blanche, une personne endurante tient jusqu'au deuxieme cours
	var limite: int = sieste.end_limit
	var duree: int = sieste.duration_hours
	var tient_le_coup: bool = source.name_effect == "nuit_blanche" and card_panel.player.buffs.has(&"resilient")
	if tient_le_coup:
		limite = DEUXIEME_COURS
		duree = DEUXIEME_COURS
	var sans_cours: Array = cours.filter(func(c): return not (c["type"] == 0 and c["debut"] < limite))
	var debut: int = _trouver_creneau_libre(sans_cours, sieste.beginnig, limite, duree)
	if debut == -1:
		card_panel.afficher_message("Pas de sieste : ta matinée de demain est déjà prise.")
		return
	var entree_sieste := {"debut": debut, "duree": duree, "nom": sieste.title, "type": 1, "action": sieste, "limite": limite}
	sans_cours.append(entree_sieste)
	semaine[lendemain] = sans_cours
	remplir_jour(lendemain, sans_cours)
	# On memorise les effets reellement appliques, pour pouvoir les annuler si la carte est retiree
	entree_sieste["appliques"] = card_panel.valider_placement(sieste)
	if tient_le_coup:
		card_panel.afficher_message("Nuit blanche : demain tu sèches le premier cours, mais tu tiens jusqu'au deuxième.")
	else:
		card_panel.afficher_message("Demain matin, tu sèches les cours (sieste).")

## Appelé quand le joueur valide la semaine (numero = 1 à 5, l'EDT compte à partir de 0)
func _on_semaine_changee(numero: int) -> void:
	semaine_active = numero - 1
	if not edt_data.emploie_du_temps.has(semaine_active):
		edt_data.emploie_du_temps[semaine_active] = _creer_semaine_vierge()
	_remplir_tous_les_jours()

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

func _on_prev() -> void:
	SoundFX.play_effect()
	afficher_jour(jour_actif - 1)

func _on_next() -> void:
	SoundFX.play_effect()
	afficher_jour(jour_actif + 1)

## Fond plein avec coins arrondis et liseré optionnel
func _style_plein(fond: Color, bordure: Color, rayon: int, epaisseur: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fond
	s.set_corner_radius_all(rayon)
	if epaisseur > 0:
		s.set_border_width_all(epaisseur)
		s.border_color = bordure
	return s

## Clic sur une carte posée dans la grille : on la retire (effets annulés, carte de nouveau disponible)
func _on_clic_carte(jour: int, entree: Dictionary) -> void:
	var action: ActionCard = entree["action"]
	SoundFX.play_effect()
	
	if action.id == &"sieste":
		card_panel.afficher_message("La sieste est automatique : elle ne peut pas être retirée.")
		return

	var semaine: Dictionary = edt_data.emploie_du_temps[semaine_active]

	var retire_sieste := false
	if action.name_effect == "nuit_blanche" or action.name_effect == "job_weekday":
		retire_sieste = _retirer_sieste_liee(semaine, jour, entree)

	# Retirer la carte d'origine
	var cours: Array = semaine.get(jour, [])
	var index := cours.find(entree)
	if index == -1:
		return
	cours.remove_at(index)
	remplir_jour(jour, cours)
	card_panel.retirer_carte(action, entree.get("appliques", {}))

	if retire_sieste:
		card_panel.afficher_message("« %s » retirée (avec la sieste du lendemain)." % action.title)
	else:
		card_panel.afficher_message("« %s » retirée." % action.title)


## Retire la carte "sieste" du lendemain et renvoie true si trouvée.
func _retirer_sieste_liee(semaine: Dictionary, jour: int, entree_origine: Dictionary) -> bool:
	var jour_sieste := jour + 1
	if jour_sieste > 6:  # 0=lundi … 6=dimanche (à adapter à ta convention)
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

## Remet les cours du matin que la sieste avait remplaces (copies depuis le modele de depart)
func _remettre_cours_du_matin(cours: Array, jour: int, limite: int) -> void:
	for c in _modele.get(jour, []):
		if c["debut"] < limite:
			cours.append(c.duplicate())
