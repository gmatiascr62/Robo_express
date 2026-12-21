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
	var rng := RandomNumberGenerator.new()
	rng.seed = 1234
	# Wall: dark plum block, lighter top face with a soft brick pattern.
	_rect(img, 0, 0, 0, T, T, Color("3f3550"))
	_rect(img, 0, 0, 0, T, 18, Color("6d5f85"))
	_rect(img, 0, 0, 0, T, 3, Color("8a7aa3"))
	_rect(img, 0, 0, 18, T, 3, OUTLINE)
	for row in 3:
		var y := 24 + row * 13
		_rect(img, 0, 0, y + 11, T, 2, Color("352c45"))
		var off := 0 if row % 2 == 0 else 16
		for x in [off, off + 32]:
			_rect(img, 0, x, y, 2, 11, Color("352c45"))
	# Wood planks with alternating tones and grain.
	var tones := [Color("d9a066"), Color("cf9559"), Color("e0aa70"), Color("d39b60")]
	for row in 4:
		_rect(img, 1, 0, row * 16, T, 16, tones[row])
		_rect(img, 1, 0, row * 16, T, 2, tones[row].lightened(0.12))
		_rect(img, 1, 0, row * 16 + 14, T, 2, Color("9a6234"))
		var seam: int = [20, 44, 10, 36][row]
		_rect(img, 1, seam, row * 16, 2, 16, Color("9a6234"))
		for g in 3:
			_rect(img, 1, rng.randi_range(2, 54), row * 16 + rng.randi_range(5, 10), rng.randi_range(6, 12), 1, tones[row].darkened(0.12))
	# Kitchen ceramic: glossy checker with grout.
	for cy in 2:
		for cx in 2:
			var c := Color("f4f1e8") if (cx + cy) % 2 == 0 else Color("8fc1e3")
			_rect(img, 2, cx * 32, cy * 32, 32, 32, c)
			_rect(img, 2, cx * 32 + 4, cy * 32 + 4, 10, 3, c.lightened(0.5))
			_rect(img, 2, cx * 32 + 4, cy * 32 + 4, 3, 8, c.lightened(0.5))
	for i in [0, 31]:
		_rect(img, 2, i, 0, 1, T, Color("c9c3b4"))
		_rect(img, 2, 0, i, T, 1, Color("c9c3b4"))
	# Carpet: velvet noise and a diamond motif.
	_rect(img, 3, 0, 0, T, T, Color("c45b75"))
	for i in 220:
		_rect(img, 3, rng.randi_range(0, 62), rng.randi_range(0, 62), 2, 2, Color("b94f6a") if i % 2 else Color("cc6680"))
	for k in 6:
		_rect(img, 3, 32 - k * 2, 26 + k, k * 4 + 2, 1, Color("e08aa0"))
		_rect(img, 3, 32 - k * 2, 38 - k, k * 4 + 2, 1, Color("e08aa0"))
	for p in [[2, 2], [58, 2], [2, 58], [58, 58]]:
		_rect(img, 3, p[0], p[1], 4, 4, Color("e08aa0"))
	# Bathroom small tiles with highlights.
	_rect(img, 4, 0, 0, T, T, Color("bfe8e0"))
	for ty in 4:
		for tx in 4:
			_rect(img, 4, tx * 16 + 3, ty * 16 + 3, 5, 2, Color("e3f7f3"))
	for i in [0, 16, 32, 48]:
		_rect(img, 4, i, 0, 2, T, Color("8fc9bd"))
		_rect(img, 4, 0, i, T, 2, Color("8fc9bd"))
	# Exit doormat: striped mat with a light border.
	_rect(img, 5, 0, 0, T, T, Color("d9a066"))
	_rect(img, 5, 2, 6, T - 4, T - 12, OUTLINE)
	_rect(img, 5, 5, 9, T - 10, T - 18, Color("3fae5a"))
	for y in range(13, T - 12, 6):
		_rect(img, 5, 9, y, T - 18, 3, Color("67d17f"))
	return img


static func _rect(img: Image, tile: int, x: int, y: int, w: int, h: int, c: Color) -> void:
	img.fill_rect(Rect2i(tile * T + x, y, w, h), c)
