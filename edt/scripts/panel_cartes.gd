class_name PanelCartes
extends Panel

@export var click_sound: AudioStream = preload("res://audio/sound_fx/ui_click.mp3")

signal placer(card: ActionCard)
signal semaine_changee(semaine: int)
signal joueur_modifie(joueur: Player)

const CARD_PATHS: Array[String] = [
	"res://cards/data/menage.tres",
	"res://cards/data/nuit_blanche.tres",
	"res://cards/data/prefecture.tres",
	"res://cards/data/reviser.tres",
	"res://cards/data/sport.tres",
	"res://cards/data/amis.tres",
	"res://cards/data/inscription.tres",
	"res://cards/data/logement.tres",
	"res://cards/data/job.tres",
	"res://cards/data/repas.tres",
	"res://cards/data/courses_semaine.tres",
	"res://cards/data/rediger_cv.tres",
	"res://cards/data/boire_cafe.tres",
	"res://cards/data/aider_parents.tres",
	"res://cards/data/musique.tres",
	"res://cards/data/appeler_parents.tres",
	"res://cards/data/fumer.tres",

]

var _cartes_cheres_actives: bool = true
const CARTES_CHERES: Array[String] = [
	"res://cards/data/repas.tres",
	"res://cards/data/amis.tres",
]

const FIN_SCENE := "res://end_screen/end_screen.tscn"
const PLAYER_PATH := "user://created_player.tres"
const LOYER: int = 60
const FATIGUE_SEMAINE: int = 1  # chaque nouvelle semaine : -1 santé mentale (stress, fatigue)
var _revisions_min: int = 2  # moins de révisions dans la semaine : -1 intelligence (on oublie)
const COURS_PAR_POINT: int = 1  # 1 cours manqués dans la semaine = -1 point d'intelligence
const STATS_EPUISE: Array[StringName] = [&"mental_health", &"intelligence", &"endurance", &"discipline", &"motivation"]

var card_view_scene: PackedScene = preload("res://cards/card_view.tscn")
var manager: CardManager
var player: Player
var _partie_finie: bool = false
var _carte_selectionnee: ActionCard = null  # carte en attente d'un clic sur la grille

var _cours_manques: int = 0           # cours manqués cette semaine (comptés par l'emploi du temps)
var _intel_perdue_semaine: int = 0    # points d'intelligence réellement perdus cette semaine à cause d'eux
var _cv_cree: bool = false
var _debut_addiction: bool = false
var _dialogue_abandon: ConfirmationDialog

# Ces trois éléments sont dans la scène interface_edt.tscn (noms uniques)
@onready var _cards: VBoxContainer = %Cartes
@onready var _label_message: Label = %LabelMessage
@onready var _bouton_semaine: Button = %BoutonSemaine

func _ready() -> void:
	player = _charger_joueur()
	_rafraichir_effets()
	_prendre_photo()
	# Une nouvelle partie repart toujours avec un job non obligatoire
	var carte_job: ActionCard = load("res://cards/data/job.tres")
	carte_job.is_mandatory = false
	var carte_cv_depart: ActionCard = load("res://cards/data/rediger_cv.tres")
	carte_cv_depart.is_mandatory = false
	carte_cv_depart.recurring = true
	var carte_fumer_depart: ActionCard = load("res://cards/data/fumer.tres")
	carte_fumer_depart.is_mandatory = false

	var profile: StringName = &""
	if player.role != null:
		profile = player.role.id

	_label_message.visible = false

	manager = CardManager.new(_load_cards())
	manager.start_game(profile)
	manager.availability_changed.connect(_populate)
	manager.availability_changed.connect(_maj_bouton_semaine)
	_bouton_semaine.pressed.connect(_on_valider_semaine)
	CardView.utiliser_style_du_theme(_bouton_semaine)
	_creer_bouton_abandon()
	_populate()
	_maj_bouton_semaine()
	_print_stats("Départ")
	joueur_modifie.emit.call_deferred(player)

## Bouton « Abandonner la partie » sous le bouton de semaine, avec une confirmation
func _creer_bouton_abandon() -> void:
	var bouton := Button.new()
	bouton.text = "Abandonner la partie"
	bouton.custom_minimum_size = Vector2(0, 32)
	CardView.utiliser_style_du_theme(bouton)
	bouton.pressed.connect(_on_abandon_demande)
	_bouton_semaine.get_parent().add_child(bouton)

	_dialogue_abandon = ConfirmationDialog.new()
	_dialogue_abandon.title = "Abandonner ?"
	_dialogue_abandon.dialog_text = "Tu es sûr de vouloir abandonner ? La partie s'arrête et tu passes directement à l'écran de fin."
	_dialogue_abandon.ok_button_text = "Abandonner"
	_dialogue_abandon.cancel_button_text = "Continuer à jouer"
	_dialogue_abandon.confirmed.connect(_on_abandon_confirme)
	add_child(_dialogue_abandon)

func _on_abandon_demande() -> void:
	if _partie_finie:
		return
	SoundFX.play_effect(click_sound)
	_dialogue_abandon.popup_centered()

func _on_abandon_confirme() -> void:
	if _partie_finie:
		return
	_partie_finie = true
	var resultat: Dictionary = GameResult.abandonner(player)
	print("FIN : %s | score = %d" % [resultat["fin"], resultat["score"]])
	get_tree().change_scene_to_file(FIN_SCENE)

## F11 : plein écran / fenêtre. Échap : quitte le plein écran
func _unhandled_input(event: InputEvent) -> void:
	var touche := event as InputEventKey
	if touche == null or not touche.pressed or touche.echo:
		return
	if touche.keycode == KEY_F11 or (touche.keycode == KEY_ESCAPE and _est_plein_ecran()):
		_basculer_plein_ecran()

func _est_plein_ecran() -> bool:
	var mode := DisplayServer.window_get_mode()
	return mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN

func _basculer_plein_ecran() -> void:
	if _est_plein_ecran():
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

## Charge le personnage créé. On travaille sur une copie, lue sur le disque,
## pour que "Rejouer" reparte toujours des stats de départ
func _charger_joueur() -> Player:
	if ResourceLoader.exists(PLAYER_PATH):
		var sauvegarde := ResourceLoader.load(PLAYER_PATH, "", ResourceLoader.CACHE_MODE_IGNORE) as Player
		if sauvegarde != null:
			return sauvegarde.copy()
	push_warning("Aucun personnage sauvegardé : joueur de test (rôle etudiant_etranger).")
	return _make_test_player()

## Les buffs et débuffs suivent les caractéristiques actuelles (mêmes seuils qu'à la création)
func _rafraichir_effets() -> void:
	player.refresh_effects()
	
	_revisions_min = 1 if player.has_buff(&"quick-witted") else 2
	
	_bouton_semaine.tooltip_text = ("Nombre minimum de révisions par semaine : %d"% _revisions_min)

## Met à jour le texte et l'état du bouton selon la semaine et les cartes obligatoires
func _maj_bouton_semaine() -> void:
	if manager == null:
		return
	var semaine: int = manager.get_current_week()
	if manager.is_last_week():
		if manager.can_advance_week():
			_bouton_semaine.text = "Passer les examens"
			_bouton_semaine.disabled = false
		else:
			_bouton_semaine.text = "Cartes obligatoires à placer"
			_bouton_semaine.disabled = true
		return
		
		
	if not manager.can_advance_week():
		_bouton_semaine.text = "Cartes obligatoires à placer"
		_bouton_semaine.disabled = true
		return
	_bouton_semaine.text = "Valider la semaine %d / %d" % [semaine, CardManager.MAX_WEEK]
	_bouton_semaine.disabled = false

## Appelé par l'EDT à chaque changement : nombre de cours manqués cette semaine.
## La perte d'intelligence est recalculée : manquer un cours la fait monter, le récupérer la fait redescendre.
func set_cours_manques(nb: int) -> void:
	if _partie_finie:
		return
	var avant: int = _cours_manques
	_cours_manques = nb
	_recalculer_caracteristiques()
	joueur_modifie.emit(player)
	if nb != avant:
		afficher_message("Cours manqués cette semaine : %d \n(-%d intelligence, 1 point tous les %d cours)." % [nb, _intel_perdue_semaine, COURS_PAR_POINT])

## Nouvelle semaine : on repart d'une grille complète
func nouvelle_semaine() -> void:
	_cours_manques = 0
	_intel_perdue_semaine = 0
	_cartes_posees.clear()

## Moins de REVISIONS_MIN révisions dans la semaine : on oublie une partie du cours
func _appliquer_oubli() -> String:
	if manager.get_placed_count(&"reviser") >= _revisions_min or player.intelligence <= 0:
		return ""
	
	var au_max := player.intelligence == 10

	player.intelligence -= 1
	joueur_modifie.emit(player)

	if au_max:
		return "Tu penses être trop intelligent pour réviser ? (-1 intelligence)."
	
	return "Pas assez de révisions : tu oublies une partie du cours (-1 intelligence)."

func _on_valider_semaine() -> void:
	if _partie_finie:
		return
	
	if not manager.can_advance_week():
		afficher_message("Place d'abord les cartes obligatoires.")
		return
	SoundFX.play_effect(click_sound)
	var oubli: String = _appliquer_oubli()
	if manager.is_last_week():
		_terminer_partie()
		return
	# Intelligence à zéro en fin de semaine : l'année est perdue
	if player.intelligence <= 0:
		_terminer_partie()
		return

	if _debut_addiction :
		var carte_fumer : ActionCard = load("res://cards/data/fumer.tres")
		carte_fumer.is_mandatory = true
		
	if not manager.advance_week():
		afficher_message("Place d'abord les cartes obligatoires.")
		return

	var semaine: int = manager.get_current_week()
	print("=== Semaine %d ===" % semaine)
	semaine_changee.emit(semaine)
	_print_stats("Début semaine %d" % semaine)

	player.money -= LOYER
	player.mental_health = maxi(player.mental_health - FATIGUE_SEMAINE, 0)
	var message: String = "\nLoyer payé (-%d €), fatigue de la semaine (-%d santé mentale)." % [LOYER, FATIGUE_SEMAINE]

	# Épuisé (santé mentale très basse) : toutes les caractéristiques baissent de 1 chaque semaine
	if player.debuffs.has(&"run-down"):
		for stat in STATS_EPUISE:
			player.set(stat, maxi(int(player.get(stat)) - 1, 0))
		message = "Épuisé : toutes tes caractéristiques baissent de 1. " + message

	var job: ActionCard = load("res://cards/data/job.tres")
	if player.money <= 0:
		if not _cv_cree:
			var card_cv: ActionCard = load("res://cards/data/rediger_cv.tres")
			card_cv.is_mandatory = true
		if not job.is_mandatory:
			job.is_mandatory = true
			message = "Plus d'argent : un job devient obligatoire, repas et sorties sont bloqués."
			_effet_precartie(true)
			player.mental_health -= 2
	else:
		if job.is_mandatory:
			job.is_mandatory = false
			_effet_precartie(false)
			message = "Tu as de nouveau de l'argent : le job n'est plus obligatoire."
			player.mental_health += 2
		
	player.mental_health = clampi(player.mental_health, 0, 10)
	_rafraichir_effets()
	_prendre_photo()
	joueur_modifie.emit(player)
	_maj_bouton_semaine()
	if not oubli == "":
		afficher_message(oubli + message)
	else :
		afficher_message(message)
	_verifier_game_over()

## ajoute ou supprime la capacite a poser les actions qui coutent de l'argent
func _effet_precartie(suppression: bool) -> void:
	_cartes_cheres_actives = not suppression
	manager.set_cartes_cheres_actives(_cartes_cheres_actives)
	_populate()
	_maj_bouton_semaine()

const STATS_JOUEUR: Array[StringName] = [
	&"mental_health", &"intelligence", &"endurance", &"discipline", &"motivation"
]

## « run-down » : -1 sur chaque caractéristique modifiée par la carte
const MALUS_RUN_DOWN: int = 1

# Les caractéristiques sont recalculées à chaque pose / retrait : on repart de la photo du début de
# semaine et on rejoue les cartes posées dans l'ordre. Retirer toutes les cartes remet donc exactement
# les valeurs du début de semaine, quel que soit l'ordre, et les valeurs restent entre 0 et 10.
var _photo_semaine: Dictionary = {}
var _cartes_posees: Array[ActionCard] = []

func _stats_joueur() -> Dictionary:
	var stats: Dictionary = {}
	for stat in STATS_JOUEUR:
		stats[stat] = player.get(stat)
	return stats

func _a_effet(effet: StringName) -> bool:
	return player.buffs.has(effet) or player.debuffs.has(effet)

## Compare les stats avant/après la pose, puis ajoute le supplément dû aux buffs/debuffs.
## Retourne {stat: supplément réellement appliqué} (utilisé pour l'annulation).
func _appliquer_effets_a_la_pose(avant: Dictionary) -> Dictionary:
	var supplements: Dictionary = {}
	
	for stat in STATS_JOUEUR:
		var actuel: int = player.get(stat)
		var delta: int = actuel - avant[stat]
		
		if delta == 0:
			continue
		var voulu: int = delta
		if _a_effet(&"run-down"):
			voulu -= MALUS_RUN_DOWN
		var cible : int = clampi(avant[stat] + voulu, 0, 10)
		if cible != actuel:
			supplements[stat] = cible - actuel
			player.set(stat, cible)
	return supplements
	
## Game over si la santé mentale est tombée à 0 (vérifié à la validation de la semaine)
func _verifier_game_over() -> void:
	if not _partie_finie and player.mental_health <= 0:
		_terminer_partie()

## Vrai dès que la partie est finie (la scène de fin est en cours de chargement)
func partie_terminee() -> bool:
	return _partie_finie

func _terminer_partie() -> void:
	_partie_finie = true
	var resultat: Dictionary = GameResult.evaluer(player)
	print("FIN : %s | score = %d" % [resultat["fin"], resultat["score"]])
	_print_stats("Final")
	get_tree().change_scene_to_file(FIN_SCENE)

## Joueur de test : valeurs lues telles quelles sur le rôle d'Oleksii
func _make_test_player() -> Player:
	var role: PlayerRole = load("res://character_creation/data/etudiant_etranger.tres")
	var stats: Dictionary[StringName, int] = {
		&"mental_health": role.base_mental_health,
		&"intelligence": role.base_intelligence,
		&"endurance": role.base_endurance,
		&"discipline": role.base_discipline,
		&"motivation": role.base_motivation
	}
	return Player.new(role, stats, role.base_money)

func _load_cards() -> Array[ActionCard]:
	var result: Array[ActionCard] = []
	var profile: StringName = &""
	if player != null and player.role != null:
		profile = player.role.id
	for path in CARD_PATHS:
		var card: ActionCard = load(path)
		if card.profile != &"" and card.profile != profile:
			continue
		result.append(card)
	return result

func _populate() -> void:
	for child in _cards.get_children():
		child.queue_free()

	# Sépare obligatoires / normales pour les mettre en haut (ordre préservé)
	var obligatoires: Array[ActionCard] = []
	var normales: Array[ActionCard] = []
	for card in manager.get_available_cards():
		if not _cartes_cheres_actives and card.resource_path in CARTES_CHERES:
			continue
		if card.is_mandatory:
			obligatoires.append(card)
		else:
			normales.append(card)
	obligatoires.append_array(normales)

	for card in obligatoires:
		var view: CardView = card_view_scene.instantiate()
		_cards.add_child(view)
		view.setup(card)
		_personnaliser_carte(view, card)
		view.card_clicked.connect(_on_card_clicked)
		_laisser_passer_la_molette(view)
	_appliquer_selection()

## Appelé par l'EDT : la carte choisie reste normale, les autres sont grisées (null = aucune sélection)
func marquer_selection(card: ActionCard) -> void:
	_carte_selectionnee = card
	_appliquer_selection()

func _appliquer_selection() -> void:
	for enfant in _cards.get_children():
		var view := enfant as CardView
		if view == null:
			continue
		var grisee := _carte_selectionnee != null and view.card != _carte_selectionnee
		view.modulate = Color(1, 1, 1, 0.45) if grisee else Color.WHITE

## Les cartes laissent passer la molette de la souris au ScrollContainer
func _laisser_passer_la_molette(view: CardView) -> void:
	view.mouse_filter = Control.MOUSE_FILTER_PASS
	var bouton: Button = view.find_child("Button", true, false) as Button
	if bouton != null:
		bouton.mouse_filter = Control.MOUSE_FILTER_PASS

func _on_card_clicked(view: CardView) -> void:
	SoundFX.play_effect(click_sound)
	placer.emit(view.card)

## Appelé par l'EDT une fois la carte réellement posée dans la grille
func valider_placement(card: ActionCard) -> Dictionary:
	if _partie_finie:
		return {}
	var appliques: Dictionary = {}
	if manager.place_card(card, player):
		appliques = manager.effets_derniere_carte
		_cartes_posees.append(card)
		_recalculer_caracteristiques()
		_print_stats("Après « %s »" % card.title)
		joueur_modifie.emit(player)
	if card.id == "rediger_cv":
		_cv_cree = true
		card.recurring = false
	if card.id == "fumer":
		_debut_addiction = true
	return appliques

## Retire une carte posée : ses effets sont annulés et elle redevient disponible
func retirer_carte(card: ActionCard, appliques: Dictionary) -> void:
	if _partie_finie:
		return
	if card.id == "rediger_cv":
		_cv_cree = false
		card.recurring = true
	if card.id == "fumer":
		_debut_addiction = false
	if appliques.is_empty():
		return  # carte posée sans effet (2e sieste de la semaine) : rien à retirer
	manager.unplace_card(card, player, {})  # les effets sont recalculés juste après
	var rang: int = _cartes_posees.rfind(card)
	if rang >= 0:
		_cartes_posees.remove_at(rang)
	_recalculer_caracteristiques()
	_print_stats("Retirée « %s »" % card.title)
	joueur_modifie.emit(player)

## Mémorise les caractéristiques et l'argent en début de semaine (avant toute carte posée)
func _prendre_photo() -> void:
	_photo_semaine = _stats_joueur()
	_photo_semaine[&"money"] = player.money

## Repart de la photo du début de semaine, retire l'intelligence perdue à cause des cours manqués,
## puis rejoue les cartes posées dans l'ordre (les révisions peuvent donc la regagner)
func _recalculer_caracteristiques() -> void:
	if _photo_semaine.is_empty():
		_prendre_photo()
	for stat in STATS_JOUEUR:
		player.set(stat, _photo_semaine[stat])
	player.money = _photo_semaine[&"money"]
	@warning_ignore("integer_division")
	var perte: int = mini(_cours_manques / COURS_PAR_POINT, player.intelligence)
	player.intelligence -= perte
	_intel_perdue_semaine = perte
	if _cours_manques > 0:
		player.discipline = maxi(player.discipline - 1, 0)
	for carte in _cartes_posees:
		var avant: Dictionary = _stats_joueur()
		carte.apply_to(player)
		_appliquer_effets_a_la_pose(avant)

func _print_stats(label: String) -> void:
	print("[%s] santé mentale=%d | intelligence=%d | endurance=%d | discipline=%d | motivation=%d | argent=%d" % [
		label, player.mental_health, player.intelligence,
		player.endurance, player.discipline, player.motivation, player.money
	])

## Affiche un message quelques secondes (2 au minimum, plus s'il est long)
var _message_generation: int = 0
func afficher_message(texte: String) -> void:
	# Après un game over, la scène de fin remplace celle-ci : le panneau n'est plus dans l'arbre
	if not is_inside_tree():
		return
	_label_message.visible = true
	_message_generation += 1
	var ma_generation := _message_generation
	_label_message.text = texte
	await get_tree().create_timer(maxf(2.0, texte.length() / 18.0)).timeout
	if is_instance_valid(_label_message) and _message_generation == ma_generation:
		_label_message.text = ""
		_label_message.visible = false

## Affiche sur la carte son horaire, sa durée, le nombre de placements restants (polices plus lisibles)
func _personnaliser_carte(view: CardView, card: ActionCard) -> void:
	var titre: Label = view.find_child("Title", true, false) as Label
	if card.max_per_week > 1:
			titre.text = "%s ×%d" % [card.title, manager.get_remaining(card)]
