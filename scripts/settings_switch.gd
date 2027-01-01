@tool
extends Button

const TRACK_SIZE := Vector2(116, 46)
const GOLD := Color("#ffcf47")
const INK := Color("#332211")
const SILVER := Color("#e0dcd7")

var track := StyleBoxFlat.new()


func _ready() -> void:
	track.set_corner_radius_all(int(TRACK_SIZE.y / 2))
	track.set_border_width_all(2)
	track.anti_aliasing = true
	track.shadow_color = Color(0, 0, 0, 0.35)
	track.shadow_offset = Vector2(0, 2)
	track.shadow_size = 2


func _draw() -> void:
	var origin := Vector2(size.x - TRACK_SIZE.x - 6, (size.y - TRACK_SIZE.y) / 2)
	var active := button_pressed
	track.bg_color = GOLD if active else Color("#413a39")
	track.border_color = Color("#ffe496") if active else Color("#918783")
	if is_hovered() or has_focus():
		track.border_color = Color.WHITE
	draw_style_box(track, Rect2(origin, TRACK_SIZE))

	var ink := INK if active else SILVER
	var inset: float = TRACK_SIZE.y / 2
	var center := origin + Vector2(TRACK_SIZE.x - inset if active else inset, inset)
	draw_circle(center, 16, ink, true, -1, true)
	var caption := "ON" if active else "OFF"
	var font: Font = get_theme_font("font")
	var baseline: float = (TRACK_SIZE.y - font.get_height(20)) / 2 + font.get_ascent(20)
	var label_x: float = 4 if active else TRACK_SIZE.y - 4
	draw_string(font, origin + Vector2(label_x, baseline), caption,
			HORIZONTAL_ALIGNMENT_CENTER, TRACK_SIZE.x - TRACK_SIZE.y, 20, ink)
