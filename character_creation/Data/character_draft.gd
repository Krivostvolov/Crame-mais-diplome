class_name CharacterDraft
extends RefCounted

signal changed

const MAX_STAT := PlayerRole.MAX_STAT
const STAT_IDS = Player.STAT_IDS

var _preview: Player

var _base_stats: Dictionary[StringName, int]
var _available_points: int

var _completed :=false

## Starts a draft with the role's base stats, money, and points
func _init(role: PlayerRole)-> void:
	assert(role != null, "CharacterDraft requires a role")
	
	_base_stats = role.get_base_stats()
	
	_available_points = role.starting_points
	
	_preview = Player.new(
		role,
		_base_stats,
		role.base_money
	)

## Returns the role selected for this draft
func get_role() ->PlayerRole:
	return _preview.role

## Returns the current stat value, including any points spent on it
func get_stat(stat_id: StringName)->int:
	return _preview.get_stat(stat_id)

## Returns the minimum value for this stat during character creation
func get_base_stat(stat_id: StringName)->int:
	return _base_stats[stat_id]

## Returns the number of unspent stat points
func get_available_points()->int:
	return _available_points

## Returns the amount of money shown in the preview
func get_remaining_money()->int:
	return _preview.money

## Returns true once the draft is locked
func is_complete()->bool:
	return _completed

## Checks the limits before spending or refunding stat points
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
	
	_preview.refresh_effects()
	
	changed.emit()
	return true

## Returns a copy of the active buffs so the UI can track changes
func get_buffs()->Array[StringName]:
	return _preview.buffs.duplicate()

## Returns a copy of the active debuffs so the UI can track changes
func get_debuffs()->Array[StringName]:
	return _preview.debuffs.duplicate()

## Locks the draft and returns a player copy, or null if already finished
func finish()->Player:
	if _completed:
		return null
		
	var player := _preview.copy()
	
	_completed = true
	changed.emit()
	
	return player
