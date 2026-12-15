extends Control

signal character_created

const STAT_ROW_SCENE: PackedScene = preload("res://character_creation/UI/stat_row.tscn")

const STAT_TITLES: Dictionary[StringName, String] = {
	&"mental_health" : "Santé mentale",
	&"intelligence" : "Intelligence",
	&"endurance" : "Endurance",
	&"discipline" : "Discipline",
	&"motivation" : "Motivation"
}

const EFFECT_TEXT: Dictionary[StringName, String] = {
	&"disciplined" : "Discipline : pertes de santé mentale -50 %",
	&"undisciplined" : "Faible discipline : pertes de santé mentale +50 %",
	&"motivated" : "Motivation : gains d'intelligence +50 %",
	&"unmotivated" : "Faible motivation : gains d'intelligence -50 %",
	&"resilient" : "Endurance : tu peux aller au deuxième cours après une nuit blanche",
	&"delicate" : "Faible endurance",
	&"run-down" : "Toutes tes caractéristiques sont réduites de 1"
}

@export var roles: Array[PlayerRole] = []


var draft : CharacterDraft
var player : Player
var stat_row : Array[StatRow] = []
var _notif_tween : Tween
var _prev_buff : Array[StringName] = []
var _prev_deBuff : Array[StringName] = []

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

func _ready()->void:
	_set_details_visible(false)
	confirm_button.disabled = true
	
	role_selector.clear()
	role_selector.add_item("Choisir une classe")
	role_selector.set_item_disabled(0, true)
	
	if roles.is_empty() or roles.has(null):
		push_error("Fill the Roles array in the Inspector.")
		confirm_button.disabled = true
		return
	
	for role in roles:
		role_selector.add_item(role.display_name)
	role_selector.select(0)
		
	for stat_id in CharacterDraft.STAT_IDS:
		var row: StatRow = STAT_ROW_SCENE.instantiate()
		
		stat_container.add_child(row)
		row.setup(stat_id, STAT_TITLES[stat_id])
		row.change_requested.connect(_on_change_requested)

		stat_row.append(row)
	
	role_selector.item_selected.connect(_on_role_selected)
	confirm_button.pressed.connect(_on_confirm_pressed)
		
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
		
func _on_role_selected(index : int)->void:
	if index <= 0 or index > roles.size():
		return
	
	if draft != null:
		if draft.is_complete():
			return
	
		draft.changed.disconnect(_refresh_ui)
	SoundFX.play_effect()
	draft = CharacterDraft.new(roles[index - 1])
	draft.changed.connect(_refresh_ui)
	
	_reset_notif()
	
	_prev_buff = draft.get_buffs().duplicate()
	_prev_deBuff = draft.get_debuffs().duplicate()
	
	_refresh_ui()
	_set_details_visible(true)
	
func _on_change_requested(stat_id : StringName, amount : int)->void:
	if draft == null:
		return
	draft.change_stat(stat_id, amount)
	
func _on_confirm_pressed()->void:
	if draft == null:
		return
	
	if player == null:
		player=draft.finish();
		
	if player == null:
		return
		
	var div_err := DirAccess.make_dir_recursive_absolute("user://")
	
	if div_err != OK:
		push_error("Unable to create folder: %s" % error_string(div_err))
		confirm_button.disabled = false
		return
		
	var save_err := ResourceSaver.save(player.copy(), "user://created_player.tres")
	if save_err != OK:
		push_error("Unable to save player: %s" % error_string(save_err))
		confirm_button.disabled = false;
		return
	
	SoundFX.play_effect()
	confirm_button.disabled = true
	character_created.emit()
	get_tree().change_scene_to_file("res://edt/Scenes/InterfaceEDT.tscn")
			
func _reset_notif()->void:
	if _notif_tween != null:
		if _notif_tween.is_valid():
			_notif_tween.kill()
		_notif_tween = null
	
	notif_window.hide()
	notif_window.modulate.a=1.0
	notif.clear()
	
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
	
func _update_notifs()->void:
	var buffs := draft.get_buffs()
	var debuffs := draft.get_debuffs()
	
	for eff_id in buffs:
		if not _prev_buff.has(eff_id):
			_add_notif("Nouveau buff : %s" %EFFECT_TEXT.get(eff_id, str(eff_id)), &"NotificationGood")
			
	for eff_id in _prev_buff:
		if not buffs.has(eff_id):
			_add_notif("Buff perdu : %s" %EFFECT_TEXT.get(eff_id, str(eff_id)), &"NotificationBad")
			
	for eff_id in debuffs:
		if not _prev_deBuff.has(eff_id):
			_add_notif("Nouveau debuff : %s" %EFFECT_TEXT.get(eff_id, str(eff_id)), &"NotificationBad")
			
	for eff_id in _prev_deBuff:
		if not debuffs.has(eff_id):
			_add_notif("Debuff supprimé : %s" %EFFECT_TEXT.get(eff_id, str(eff_id)), &"NotificationGood")
			
	_prev_buff = buffs.duplicate()
	_prev_deBuff = debuffs.duplicate()
	
func _refresh_ui()->void:
	var role: PlayerRole = draft.get_role()
	
	description_label.text = role.description
	
	role_label.text = "Classe choisie : %s"%role.display_name
	portrait.texture = (role.portrait if role.portrait != null else default_portrait)
	
	if draft.is_complete():
		points_label.text = "Personnage créé"
	else:
		points_label.show_points(
			draft.get_available_points(),
			role.starting_points
		)
	money_label.text = "Argent : %d €" %draft.get_remaining_money()
		
	role_selector.disabled = draft.is_complete()
	confirm_button.disabled = draft.is_complete()
	
	for row in stat_row:
		row.update_view(
			draft.get_stat(row.stat_id),
			draft.get_base_stat(row.stat_id),
			CharacterDraft.MAX_STAT,
			draft.get_available_points(),
			not draft.is_complete()
		)
	var lines : PackedStringArray = []
	
	for effect_id in draft.get_buffs():
		lines.append(
			"Buff : " + EFFECT_TEXT.get(effect_id, str(effect_id))
		)
		
	for effect_id in draft.get_debuffs():
		lines.append(
			"Debuff : " + EFFECT_TEXT.get(effect_id, str(effect_id))
		)
		
	if lines.is_empty():
		effects_label.text = "Aucun effet actif"
	else:
		effects_label.text = "\n".join(lines)
		
	_update_notifs()
