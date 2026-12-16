class_name StatRow
extends VBoxContainer

signal change_requested(stat_id: StringName, amoun: int)

var stat_id :StringName
var _current_value : int = 0
var _minimum_value : int = 0
var _maximum_allowed : int = 10

@onready var stat_name : Label = $StatHeader/StatName
@onready var stat_icon : TextureRect = $StatHeader/StatIcon
@onready var bar: HSlider = $Controls/Bar
@onready var marker : ColorRect = $Controls/Bar/minMarker
@onready var value_label: Label = $Controls/Value

func _ready()->void:
	bar.step = 1
	bar.scrollable = false
	bar.value_changed.connect(_on_value_changed)
	
	marker.size = Vector2(2, 8)
	marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.resized.connect(_update_marker)
	bar.theme_changed.connect(_update_marker)
	_update_marker()
	
## sets which stat the row presents
func setup(id: StringName, title : String)->void:
	stat_id= id
	stat_name.text = title
	stat_icon.texture = load("res://Design/icons/%s.svg" % stat_id)

## updates UI after changes
func update_view(value : int, minn: int, maxx: int,points: int, editable : bool = true)->void:
	_current_value = value
	_minimum_value = minn
	_maximum_allowed = mini(maxx, value + points)
	
	bar.tooltip_text =("Minimum pour cette classe : %d\nChaque niveau supplémentaire coûte 1 point"%_minimum_value)
	
	bar.min_value = 0
	bar.max_value = maxx
	bar.editable = editable
	bar.set_value_no_signal(value)
	
	value_label.text = "%d/%d" % [value,maxx]
	
	_update_marker()
	
func _on_value_changed(new_value : float)->void:
	bar.set_value_no_signal(_current_value)
	
	if not bar.editable:
		return
		
	var target := clampi(
		int(new_value),
		_minimum_value,
		_maximum_allowed
	)
	
	var amount := target - _current_value
	if amount == 0:
		return
		
	var direction : int = 1 if amount > 0 else -1
		
	for _step in range(absi(amount)):
		change_requested.emit(stat_id, direction)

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
