class_name PlayerRole
extends Resource

const MAX_STAT := 10

@export_group("General information")
@export var id: StringName = &""
@export var display_name : String = ""
@export_multiline var description: String=""
@export var portrait: Texture2D

@export_group("Base characteristics")
@export_range(0,MAX_STAT) var base_mental_health: int = 1
@export_range(0,MAX_STAT) var base_intelligence: int = 1
@export_range(0,MAX_STAT) var base_endurance: int = 1
@export_range(0,MAX_STAT) var base_discipline: int = 1
@export_range(0,MAX_STAT) var base_motivation: int = 1

@export_group("Charcter creation")
@export var base_money: int = 0
@export var starting_points: int = 5

@export_group("Cards")
@export var cards : Array[ActionCard] = []

## Returns a fresh dictionary of starting stats for this role
func get_base_stats()->Dictionary[StringName, int]:
	return{
		&"mental_health" : base_mental_health,
		&"intelligence" : base_intelligence,
		&"endurance" : base_endurance,
		&"discipline" : base_discipline,
		&"motivation" : base_motivation,
	}
