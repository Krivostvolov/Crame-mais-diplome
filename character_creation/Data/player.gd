class_name Player
extends Resource

@export var role: PlayerRole

@export var mental_health : int
@export var intelligence : int
@export var endurance : int
@export var discipline : int
@export var motivation : int
@export var money : int

@export var buffs : Array[StringName]
@export var debuffs : Array[StringName]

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
