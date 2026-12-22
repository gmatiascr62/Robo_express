class_name WallShade
extends Node2D
## Draws, once, the depth cues between walls and floors: a soft shadow cast
## by each wall onto the floor below or beside it, and a dark cartoon edge
## wherever a wall meets the floor.

const T := Layers.TILE
const OUTLINE := Color(0.08, 0.07, 0.1)

var _layout: Array = []


func setup(layout: Array) -> void:
	_layout = layout
	z_index = -9
	queue_redraw()


func _is_wall(x: int, y: int) -> bool:
	if y < 0 or y >= _layout.size():
		return true
	var row: String = _layout[y]
	if x < 0 or x >= row.length():
		return true
	return row[x] == "#" or row[x] == " "


func _draw() -> void:
	for y in _layout.size():
		var row: String = _layout[y]
		for x in row.length():
			if _is_wall(x, y):
				continue
			var p := Vector2(x * T, y * T)
			if _is_wall(x, y - 1):
				for k in 4:
					draw_rect(Rect2(p + Vector2(0, k * 5), Vector2(T, 5)), Color(0, 0, 0, 0.22 - k * 0.05))
				draw_rect(Rect2(p, Vector2(T, 3)), OUTLINE)
			if _is_wall(x - 1, y):
				for k in 3:
					draw_rect(Rect2(p + Vector2(k * 4, 0), Vector2(4, T)), Color(0, 0, 0, 0.14 - k * 0.04))
				draw_rect(Rect2(p, Vector2(3, T)), OUTLINE)
			if _is_wall(x + 1, y):
				draw_rect(Rect2(p + Vector2(T - 3, 0), Vector2(3, T)), OUTLINE)
			if _is_wall(x, y + 1):
				draw_rect(Rect2(p + Vector2(0, T - 3), Vector2(T, 3)), OUTLINE)
