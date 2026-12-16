class_name PointsCounter
extends RichTextLabel

const PENCIL_SVG := """
<svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" viewBox="0 0 24 24">
  <g fill="none" stroke="#fff" stroke-width="2.25" stroke-linejoin="round" stroke-linecap="round">
    <path d="M3 21l1.2-5.3L16.5 3.4a2.1 2.1 0 0 1 3 0l1.1 1.1a2.1 2.1 0 0 1 0 3L8.3 19.8Z"/>
    <path d="M14.4 5.5l4.1 4.1M4.2 15.7l4.1 4.1"/>
  </g>
</svg>
"""

@export var available_color := Color("#c9a227")
@export var spent_color := Color("#cfc8b7")

var _pencil := DPITexture.create_from_string(PENCIL_SVG)


func _ready() -> void:
	fit_content = true
	scroll_active = false
	horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


func show_points(remaining: int, total: int) -> void:
	clear()
	add_text("Points restants :  ")
	for i in range(total):
		var tint := available_color if i < remaining else spent_color
		add_image(_pencil, 18, 18, tint)
		add_text(" ")

	var count_color := get_theme_color(&"default_color", &"NotificationGood")
	push_color(count_color if remaining > 0 else Color.BLACK)
	add_text(" %d/%d" % [remaining, total])
	pop()
