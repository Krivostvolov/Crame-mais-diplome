extends Control

signal character_created

const PLAYER_PATH := "user://created_player.tres"
const STAT_ROW_SCENE: PackedScene = preload("res://character_creation/UI/stat_row.tscn")

const STAT_TITLES: Dictionary[StringName, String] = {
	&"mental_health" : "Santé mentale",
	&"intelligence" : "Intelligence",
	&"endurance" : "Endurance",
	&"discipline" : "Discipline",
	&"motivation" : "Motivation"
}

const EFFECT_TEXT: Dictionary[StringName, String] = {
	&"disciplined" : "Tes pertes de santé mentale sont réduites",
	&"undisciplined" : "Tes pertes de santé mentale sont augmentées",
	&"motivated" : "Tes gains d'intelligence sont augmentés",
	&"unmotivated" : "Tes gains d'intelligence sont réduits",
	&"resilient" : "Après une nuit blanche, tu ne sèches que le premier cours du lendemain",
	&"delicate" : "Aucune atténuation après une nuit blanche : tu sèches tous les cours du lendemain matin",
	&"run-down" : "Chaque semaine, toutes tes caractéristiques baissent de 1, et chaque carte posée te coûte 1 point de plus",
	&"quick-witted" : "Une seule séance de révision par semaine te suffit (au lieu de deux)"
}

@export var roles: Array[PlayerRole] = []

@export var next_scene: PackedScene

var draft : CharacterDraft
var player : Player
var stat_rows : Array[StatRow] = []
var _notif_tween : Tween
var _prev_buffs : Array[StringName] = []
var _prev_debuffs : Array[StringName] = []

@onready var role_selector: OptionButton = $Margin/Content/RoleSelector
@onready var points_label : PointsCounter = $Margin/Content/Summary/Points
@onready var money_label : Label = $Margin/Content/Summary/Money
@onready var portrait : TextureRect = $Margin/Content/Header/Portrait
@onready var description_label : Label=$Margin/Content/Header/LeftSpace/Description
@onready var default_portrait : Texture2D = portrait.texture
@onready var notif_window : PanelContainer = $Margin/Content/Header/RightSpace/NotifWindow
@onready var notif : RichTextLabel = $Margin/Content/Header/RightSpace/NotifWindow/Notification
@onready var role_label : Label = $Margin/Content/Role
@onready var effects_label : Label = $Margin/Content/Effects
@onready var confirm_button : Button = $Margin/Content/Confirm

@onready var stat_container : VBoxContainer = \
	$Margin/Content/StatsScroll/Stats

## Vérifie les rôles disponibles et prépare l'écran de création du personnage
func _ready()->void:
	_set_details_visible(false)
	confirm_button.disabled = true
	
	if roles.is_empty() or roles.has(null):
		push_error("Fill the Roles array in the Inspector")
		return
	
	_setup_role_selector()
	_create_stat_rows()
	
	confirm_button.pressed.connect(_on_confirm_pressed)
	
## Réserve l'indice zéro pour « aucun choix » et ajoute les rôles disponibles
func _setup_role_selector()->void:
	role_selector.clear()
	role_selector.add_item("Cliquez pour choisir une classe")
	role_selector.set_item_disabled(0, true)
	
	for role in roles:
		role_selector.add_item(role.display_name)
		
	role_selector.select(0)
	role_selector.item_selected.connect(_on_role_selected)
	
## Crée une ligne de curseur par caractéristique et connecte ses demandes de changement
func _create_stat_rows()->void:
	for stat_id in CharacterDraft.STAT_IDS:
		var row: StatRow = STAT_ROW_SCENE.instantiate()
		
		stat_container.add_child(row)
		
		row.setup(stat_id, STAT_TITLES[stat_id])
		row.change_requested.connect(_on_change_requested)
		
		stat_rows.append(row)
	
## Affiche ou masque les détails du personnage, et efface les notifications quand ils sont masqués
func _set_details_visible(show_details : bool)-> void:
	role_label.visible = show_details
	$Margin/Content/Summary.visible = show_details
	$Margin/Content/StatsScroll.visible = show_details
	effects_label.visible = show_details
	confirm_button.visible = show_details
	portrait.visible = show_details
	description_label.visible = show_details
	if not show_details:
		_reset_notif()

## Démarre un nouveau brouillon sans annoncer ses effets initiaux
func _on_role_selected(index : int)->void:
	if index <= 0 or index > roles.size():
		return
	
	if draft != null:
		if draft.is_complete():
			return
	
		draft.changed.disconnect(_refresh_ui)
	
	var role := roles[index -1]
	
	draft = CharacterDraft.new(role)
	draft.changed.connect(_refresh_ui)
	
	SoundFX.play_effect()
	_reset_notif()
	
	description_label.text = role.description
	role_label.text = "Classe choisie : %s"%role.display_name
	
	portrait.texture = (role.portrait if role.portrait != null else default_portrait)
	
	_refresh_ui(false)
	_set_details_visible(true)

## Demande au brouillon de valider et d'appliquer le changement de caractéristique demandé
func _on_change_requested(stat_id : StringName, amount : int)->void:
	if draft == null:
		return
	draft.change_stat(stat_id, amount)

## Finalise le joueur une seule fois, même si l'enregistrement demande plusieurs essais
func _on_confirm_pressed()->void:
	if draft == null or confirm_button.disabled:
		return
	
	if player == null:
		player=draft.finish();
		
	if player == null:
		return
		
	var err := _save_player()
		
	if err != OK:
		confirm_button.disabled = false
		points_label.text = "Échec de la sauvegarde. Réessaie"
		push_error("Unable to save player : %s"%error_string(err))
		return
	
	confirm_button.disabled = true
	points_label.text = "Personnage créé"
	
	SoundFX.play_effect()
	character_created.emit()
	
	_open_next_scene()

## Crée le dossier de sortie si besoin et enregistre le joueur comme ressource
func _save_player()->Error:
	var err := DirAccess.make_dir_recursive_absolute(PLAYER_PATH.get_base_dir())
	
	if err != OK:
		return err
		
	return ResourceSaver.save(player, PLAYER_PATH)

## Ouvre la scène suivante si une scène est assignée
func _open_next_scene()->void:
	if next_scene == null:
		return
		
	var err := get_tree().change_scene_to_packed(next_scene)
	
	if err != OK:
		push_error("Unable to open scene : %s"%error_string(err))

## Arrête l'animation en cours et efface la fenêtre de notification
func _reset_notif()->void:
	if _notif_tween != null:
		if _notif_tween.is_valid():
			_notif_tween.kill()
		_notif_tween = null
	
	notif_window.hide()
	notif_window.modulate.a=1.0
	notif.clear()

## Remplace le message actuel, le fait clignoter deux fois, puis le fait disparaître en fondu
func _add_notif(message : String, color: StringName = &"")->void:
	_reset_notif()
	
	notif.remove_theme_color_override("default_color")
	notif.theme_type_variation = color
	notif.text = message
	
	notif_window.show()
	_notif_tween = create_tween()
	
	for i in range(2):
		_notif_tween.tween_property(notif_window, "modulate:a", 0.35, 0.15)
		_notif_tween.tween_property(notif_window, "modulate:a", 1.0, 0.15)
		
	_notif_tween.tween_interval(5.4)
	_notif_tween.tween_property(notif_window, "modulate:a", 0.0, 1.0)
	_notif_tween.tween_callback(notif_window.hide)

## Signale un changement, en donnant la priorité aux nouveaux effets sur ceux perdus
func _update_notifs(buffs: Array[StringName], debuffs: Array[StringName])->void:
	for id in buffs:
		if id not in _prev_buffs:
			_add_notif(
				"Nouveau buff : "+_effect_text(id),
				&"NotificationGood"
			)
			return
		
	for id in debuffs:
		if id not in _prev_debuffs:
			_add_notif(
				"Nouveau débuff : " + _effect_text(id),
				&"NotificationBad"
			)
			return
			
	for id in _prev_buffs:
		if id not in buffs:
			_add_notif(
				"Buff perdu : " +_effect_text(id),
				&"NotificationBad"
			)
			return
			
	for id in _prev_debuffs:
		if id not in debuffs:
			_add_notif(
				"Débuff supprimé : "+_effect_text(id),
				&"NotificationGood"
			)
			return

## Met à jour les contrôles et le résumé selon le brouillon actuel
func _refresh_ui(show_notifs:bool = true)->void:
	var points := draft.get_available_points()
	var editable := not draft.is_complete()
	
	role_selector.disabled = not editable
	confirm_button.disabled = not editable
	
	points_label.show_points(points, draft.get_role().starting_points)
	
	money_label.text = "Argent : %d€"%draft.get_remaining_money()
	
	_refresh_stats(points, editable)
	_refresh_effects(show_notifs)

## Met à jour chaque curseur avec sa valeur, ses limites et les points restants
func _refresh_stats(points:int, editable: bool)->void:
	for row in stat_rows:
		row.update_view(
			draft.get_stat(row.stat_id),
			draft.get_base_stat(row.stat_id),
			CharacterDraft.MAX_STAT,
			points,
			editable
		)

## Renvoie la description de l'effet, ou son identifiant s'il n'a pas de description
func _effect_text(id: StringName)->String:
	return EFFECT_TEXT.get(id, str(id))

## Affiche les effets actifs et les mémorise pour la prochaine comparaison
func _refresh_effects(show_notif: bool)->void:
	var buffs := draft.get_buffs()
	var debuffs := draft.get_debuffs()
	
	var lines := PackedStringArray()
	
	for id in buffs:
		lines.append("Buff : " + _effect_text(id))
		
	for id in debuffs:
		lines.append("Débuff : "+_effect_text(id))
		
	effects_label.text = (
		"Aucun effet actif" if lines.is_empty()else"\n".join(lines)
	)
	
	if show_notif:
		_update_notifs(buffs, debuffs)
		
	_prev_buffs = buffs
	_prev_debuffs = debuffs
