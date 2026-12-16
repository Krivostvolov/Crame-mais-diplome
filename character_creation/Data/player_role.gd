class_name PlayerRole
extends Resource

@export var id: StringName = &""
@export var display_name : String = ""
@export_multiline var description: String=""
@export var portrait: Texture2D

@export_group("Base characteristics")
@export_range(0,10) var base_mental_health: int = 1
@export_range(0,10) var base_intelligence: int = 1
@export_range(0,10) var base_endurance: int = 1
@export_range(0,10) var base_discipline: int = 1
@export_range(0,10) var base_motivation: int = 1
@export var base_money: int = 0

@export_group("Charcter creation")
@export var starting_points: int = 5

@export_group("Starting effects")
@export var starting_buffs: Array[StringName] = []
@export var starting_debuffs: Array[StringName] = []

@export_group("Cards")
@export var cards : Array[ActionCard] = []
