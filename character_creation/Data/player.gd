class_name Player
extends Resource

const STAT_IDS: Array[StringName] = [
	&"mental_health",
	&"intelligence",
	&"endurance",
	&"discipline",
	&"motivation"
]

@export var role: PlayerRole

@export var mental_health : int :
	set(value):
		mental_health = value
		refresh_effects()
		
@export var intelligence : int :
	set(value):
		intelligence = value
		refresh_effects()
		
@export var endurance : int :
	set(value):
		endurance = value
		refresh_effects()
		
@export var discipline : int:
	set(value):
		discipline = value
		refresh_effects()
		
@export var motivation : int:
	set(value):
		motivation = value
		refresh_effects()
		
@export var money : int

@export var buffs : Array[StringName] = []
@export var debuffs : Array[StringName] = []

var _initializing := true

func _init(
	selected_role : PlayerRole = null,
	stats : Dictionary[StringName, int] = {},
	starting_money : int = 0,
	active_buffs : Array[StringName] = [],
	active_debuffs : Array[StringName] = []
) -> void:
	role = selected_role
	mental_health = stats.get(&"mental_health",0)
	intelligence = stats.get(&"intelligence", 0)
	endurance = stats.get(&"endurance", 0)
	discipline = stats.get(&"discipline", 0)
	motivation = stats.get(&"motivation",0)
	money = starting_money
	
	buffs = active_buffs.duplicate()
	debuffs = active_debuffs.duplicate()
	
	_initializing = false
	
	if not stats.is_empty():
		refresh_effects()

## Adds an effect once or removes it when its condition fails
func _set_effect(effects: Array[StringName], id: StringName, active: bool)->void:
	if active:
		if not effects.has(id):
			effects.append(id)
	else:
		effects.erase(id)

## Updates buffs and debuffs based on the current stat values
func refresh_effects()->void:
	if _initializing:
		return
		
	# Buffs
	_set_effect(buffs, &"disciplined", discipline > 7)
	_set_effect(buffs, &"motivated", motivation > 7)
	_set_effect(buffs, &"resilient", endurance > 7)
	_set_effect(buffs, &"quick-witted", intelligence > 8)
	
	# Debuffs
	_set_effect(debuffs, &"undisciplined", discipline < 4)
	_set_effect(debuffs, &"unmotivated", motivation < 4)
	_set_effect(debuffs, &"delicate", endurance < 4)
	_set_effect(debuffs, &"run-down", mental_health < 3)
	
	
## Returns the stat value, or reports an unknown ID and returns zero
func get_stat(stat_id: StringName)->int:
	if not STAT_IDS.has(stat_id):
		push_error("Unknown stat : %s"%stat_id)
		return 0
	return get(stat_id)

## Changes a known stat and lets its setter update effects
func change_stat(stat_id: StringName, amount: int)->bool:
	if not STAT_IDS.has(stat_id):
		return false
		
	set(stat_id, get_stat(stat_id) + amount)
	return true

## Checks whether the given buff is active
func has_buff(id: StringName)->bool:
	return buffs.has(id)
	
## Checks whether the given debuff is active
func has_debuff(id: StringName)->bool:
	return debuffs.has(id)

## Copies the player's stats, role, and effect lists for a new instance
func copy()->Player:
	var stats: Dictionary[StringName, int]={
		&"mental_health" : mental_health,
		&"intelligence" : intelligence,
		&"endurance" : endurance,
		&"discipline" : discipline,
		&"motivation" : motivation
	}
	
	var role_copy : PlayerRole = null
	
	if role != null:
		role_copy = role.duplicate(true) as PlayerRole
	
	return Player.new(
		role_copy,
		stats,
		money,
		buffs,
		debuffs
	)

func refresh_buffs()-> void:
	var conditional:Array[StringName] = []
	
	if discipline > 7:
		conditional.append(&"disciplined")
		
	if motivation > 7:
		conditional.append(&"motivated")
		
	if endurance > 7:
		conditional.append(&"resilient")
	buffs = conditional
	
func refresh_debuffs()-> void:
	var conditional : Array[StringName] = []
	
	if discipline < 4:
		conditional.append(&"undisciplined")
		
	if motivation < 4:
		conditional.append(&"unmotivated")
		
	if endurance < 4:
		conditional.append(&"delicate")
		
	if mental_health < 3:
		conditional.append(&"run-down")
	debuffs = conditional
