class_name CharacterDraft
extends RefCounted

signal changed

const MAX_STAT := PlayerRole.MAX_STAT
const STAT_IDS = Player.STAT_IDS

var _preview: Player

var _base_stats: Dictionary[StringName, int]
var _available_points: int

var _completed :=false

## Démarre un brouillon avec les valeurs de base, l'argent et les points du rôle
func _init(role: PlayerRole)-> void:
	assert(role != null, "CharacterDraft requires a role")
	
	_base_stats = role.get_base_stats()
	
	_available_points = role.starting_points
	
	_preview = Player.new(
		role,
		_base_stats,
		role.base_money
	)

## Renvoie le rôle choisi pour ce brouillon
func get_role() ->PlayerRole:
	return _preview.role

## Renvoie la valeur actuelle de la caractéristique, points dépensés compris
func get_stat(stat_id: StringName)->int:
	return _preview.get_stat(stat_id)

## Renvoie la valeur minimale de la caractéristique pendant la création
func get_base_stat(stat_id: StringName)->int:
	return _base_stats[stat_id]

## Renvoie le nombre de points de caractéristique non dépensés
func get_available_points()->int:
	return _available_points

## Renvoie l'argent affiché dans l'aperçu
func get_remaining_money()->int:
	return _preview.money

## Renvoie vrai une fois le brouillon verrouillé
func is_complete()->bool:
	return _completed

## Vérifie les limites avant de dépenser ou de rembourser des points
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

## Renvoie une copie des bonus actifs pour que l'interface suive les changements
func get_buffs()->Array[StringName]:
	return _preview.buffs.duplicate()

## Renvoie une copie des malus actifs pour que l'interface suive les changements
func get_debuffs()->Array[StringName]:
	return _preview.debuffs.duplicate()

## Verrouille le brouillon et renvoie une copie du joueur, ou null s'il est déjà terminé
func finish()->Player:
	if _completed:
		return null
		
	var player := _preview.copy()
	
	_completed = true
	changed.emit()
	
	return player
