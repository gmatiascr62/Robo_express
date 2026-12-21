class_name TilesetFactory
extends RefCounted
## Builds the placeholder floor/wall TileSet procedurally (cartoon colors,
## thick dark outlines). Swap the atlas texture for final art in Phase 5;
## the atlas coordinates below stay the same.

const T := Layers.TILE
## Layout character -> atlas x coordinate.
const CODES := {"#": 0, ".": 1, ",": 2, "~": 3, ";": 4, "E": 5}
const OUTLINE := Color(0.08, 0.07, 0.1)

static var _tileset: TileSet


static func atlas_for(code: String) -> Vector2i:
	return Vector2i(CODES.get(code, 1), 0)


static func is_wall(code: String) -> bool:
	return code == "#"


static func get_tileset() -> TileSet:
	if _tileset:
		return _tileset
	var ts := TileSet.new()
	ts.tile_size = Vector2i(T, T)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, Layers.WALLS | Layers.VISION_BLOCK)
	ts.set_physics_layer_collision_mask(0, 0)
	var src := TileSetAtlasSource.new()
	src.texture = ImageTexture.create_from_image(_build_atlas())
	src.texture_region_size = Vector2i(T, T)
	ts.add_source(src, 0)
	for i in CODES.size():
		src.create_tile(Vector2i(i, 0))
	var wall: TileData = src.get_tile_data(Vector2i(0, 0), 0)
	var h := T / 2.0
	wall.add_collision_polygon(0)
	wall.set_collision_polygon_points(0, 0, PackedVector2Array([
		Vector2(-h, -h), Vector2(h, -h), Vector2(h, h), Vector2(-h, h)]))
	_tileset = ts
	return ts


static func _build_atlas() -> Image:
	var img := Image.create(T * CODES.size(), T, false, Image.FORMAT_RGBA8)
	# Wall: dark plum block with a lighter top face.
	_rect(img, 0, 0, 0, T, T, Color("4a3f5c"))
	_rect(img, 0, 0, 0, T, 14, Color("6d5f85"))
	_rect(img, 0, 0, 14, T, 3, OUTLINE)
	# Wood planks.
	_rect(img, 1, 0, 0, T, T, Color("d9a066"))
	for y in [15, 31, 47, 63]:
		_rect(img, 1, 0, y, T, 2, Color("a86f3c"))
	for p in [[20, 0], [44, 16], [10, 32], [36, 48]]:
		_rect(img, 1, p[0], p[1], 2, 16, Color("a86f3c"))
	# Kitchen ceramic (checker).
	for cy in 2:
		for cx in 2:
			var c := Color("f4f1e8") if (cx + cy) % 2 == 0 else Color("8fc1e3")
			_rect(img, 2, cx * 32, cy * 32, 32, 32, c)
	# Carpet with dots.
	_rect(img, 3, 0, 0, T, T, Color("c45b75"))
	for p in [[12, 12], [44, 12], [28, 30], [12, 48], [44, 48]]:
		_rect(img, 3, p[0], p[1], 6, 6, Color("d97a91"))
	# Bathroom small tiles.
	_rect(img, 4, 0, 0, T, T, Color("bfe8e0"))
	for i in [0, 16, 32, 48]:
		_rect(img, 4, i, 0, 2, T, Color("8fc9bd"))
		_rect(img, 4, 0, i, T, 2, Color("8fc9bd"))
	# Exit doormat.
	_rect(img, 5, 0, 0, T, T, Color("d9a066"))
	_rect(img, 5, 4, 8, T - 8, T - 16, Color("3fae5a"))
	_rect(img, 5, 10, 14, T - 20, T - 28, Color("67d17f"))
	return img


static func _rect(img: Image, tile: int, x: int, y: int, w: int, h: int, c: Color) -> void:
	img.fill_rect(Rect2i(tile * T + x, y, w, h), c)
