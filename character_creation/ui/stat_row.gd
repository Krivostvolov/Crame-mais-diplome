class_name StatRow
extends VBoxContainer

signal change_requested(stat_id: StringName, amount: int)

var stat_id :StringName
var _current_value : int
var _minimum_value : int
var _maximum_allowed : int

@onready var stat_name : Label = $StatHeader/StatName
@onready var stat_icon : TextureRect = $StatHeader/StatIcon
@onready var bar: HSlider = $Controls/Bar
@onready var marker : ColorRect = $Controls/Bar/minMarker
@onready var value_label: Label = $Controls/Value

## Configure le curseur et connecte la mise à jour du repère de minimum
func _ready()->void:
	bar.step = 1
	bar.scrollable = false
	
	bar.value_changed.connect(_on_value_changed)
	
	marker.size = Vector2(2, 8)
	marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	bar.resized.connect(_update_marker)
	bar.theme_changed.connect(_update_marker)
	
	_update_marker()
	
## Définit l'identifiant, le libellé et l'icône de cette ligne
func setup(id: StringName, title : String)->void:
	stat_id= id
	stat_name.text = title
	stat_icon.texture = load("res://design/icons/%s.svg"%stat_id)

## Affiche la valeur confirmée et limite les hausses aux points disponibles
func update_view(val:int, base_val:int, max_val: int, available_points:int, editable:bool=true)->void:
	_current_value = val
	_minimum_value = base_val
	_maximum_allowed = mini(max_val, val+available_points)
	
	bar.min_value = 0
	bar.max_value = max_val
	bar.editable = editable
	bar.set_value_no_signal(val)
	
	bar.tooltip_text = ("Minimum pour cette classe : %d\nChaque niveau supplémentaire coûte 1 point"%base_val)
	
	value_label.text = "%d/%d"%[val, max_val]
	
	_update_marker()

## Demande un changement valide en gardant la dernière valeur confirmée
func _on_value_changed(new_val :float)->void:
	bar.set_value_no_signal(_current_value)
	
	if not bar.editable:
		return
		
	var target := clampi(
		int(new_val),
		_minimum_value,
		_maximum_allowed
	)
	
	var amount := target - _current_value
	
	if amount != 0:
		change_requested.emit(stat_id, amount)

## Aligne le repère sur le minimum du rôle le long du curseur
func _update_marker()->void:
	var fraction := inverse_lerp(
		bar.min_value,
		bar.max_value,
		float(_minimum_value)
	)
	
	var grabber_width := float(bar.get_theme_icon("grabber").get_width())
	if bar.get_theme_constant("center_grabber") != 0:
		grabber_width = 0.0
	var track_width := maxf(bar.size.x - grabber_width, 0.0)
	var marker_x := grabber_width * 0.5 + track_width * fraction
	
	marker.position = Vector2(marker_x - marker.size.x * 0.5, bar.size.y * 0.5 + 8.0)
