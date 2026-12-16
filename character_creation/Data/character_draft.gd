class_name CharacterDraft
extends RefCounted

signal changed

const MAX_STAT := PlayerRole.MAX_STAT
const STAT_IDS = Player.STAT_IDS

var _preview: Player

var _base_stats: Dictionary[StringName, int]
var _available_points: int

var _completed :=false

func _init(role: PlayerRole)-> void:
	assert(role != null, "CharacterDraft requires a role")
	
	_base_stats = role.get_base_stats()
	
	_available_points = role.starting_points
	
	_preview = Player.new(
		role,
		_base_stats,
		role.base_money
	)

func get_role() ->PlayerRole:
	return _preview.role

func get_stat(stat_id: StringName)->int:
	return _preview.get_stat(stat_id)
	
func get_base_stat(stat_id: StringName)->int:
	return _base_stats[stat_id]
	
func get_available_points()->int:
	return _available_points
	
func get_remaining_money()->int:
	return _preview.money
	
func is_complete()->bool:
	return _completed

func change_stat(stat_id: StringName, amount: int)->bool:
	if _completed or amount == 0 or not _base_stats.has(stat_id):
		return false
		
	var new_val := get_stat(stat_id) + amount
	
	if new_val < get_base_stat(stat_id) or new_val > MAX_STAT:
		return false
		
	if amount > _available_points:
		return false
		
	if not _preview.change_stat(stat_id, amount):
		return false
		
	_available_points -= amount
	
	changed.emit()
	return true

func get_buffs()->Array[StringName]:
	return _preview.buffs.duplicate()
	
func get_debuffs()->Array[StringName]:
	return _preview.debuffs.duplicate()

	
func finish()->Player:
	if _completed:
		return null
		
	var player := _preview.copy()
	
	_completed = true
	changed.emit()
	
	return player
