class_name HouseBuilder
extends RefCounted
## Builds a house from mission data: a TileMapLayer for floors/walls (from
## the ASCII layout), furniture scenes, and a baked navigation mesh.

const T := Layers.TILE
const NAV_AGENT_RADIUS := 20.0
const FURNITURE_SCENE := preload("res://scenes/objects/furniture.tscn")


## Returns {region, tiles, bounds: Rect2, exit_rect: Rect2}.
static func build(mission: Dictionary, parent: Node2D) -> Dictionary:
	var region := NavigationRegion2D.new()
	region.name = "House"
	parent.add_child(region)

	var tiles := TileMapLayer.new()
	tiles.name = "Tiles"
	tiles.tile_set = TilesetFactory.get_tileset()
	tiles.z_index = -10
	tiles.navigation_enabled = false
	region.add_child(tiles)

	var layout: Array = mission["layout"]
	var width := 0
	var exit_rect := Rect2()
	for y in layout.size():
		var row: String = layout[y]
		width = maxi(width, row.length())
		for x in row.length():
			var code := row[x]
			if code == " ":
				continue
			tiles.set_cell(Vector2i(x, y), 0, TilesetFactory.atlas_for(code))
			if code == "E":
				var r := Rect2(x * T, y * T, T, T)
				exit_rect = r if exit_rect.size == Vector2.ZERO else exit_rect.merge(r)

	var shade := WallShade.new()
	shade.name = "WallShade"
	region.add_child(shade)
	shade.setup(layout)

	var hiding_spots: Array[HidingSpot] = []
	for f: Dictionary in mission.get("furniture", []):
		var piece: Furniture = FURNITURE_SCENE.instantiate()
		var rect := tile_rect(f["rect"])
		piece.setup(f["type"], rect)
		region.add_child(piece)
		if f.get("hide", false):
			var spot := HidingSpot.new()
			spot.name = "HidingSpot"
			spot.setup(rect.size)
			piece.add_child(spot)
			hiding_spots.append(spot)

	var doors: Array[Door] = []
	for d: Dictionary in mission.get("doors", []):
		var door := Door.new()
		door.setup(tile_rect(d["rect"]))
		region.add_child(door)
		doors.append(door)

	return {
		"region": region,
		"tiles": tiles,
		"bounds": Rect2(0, 0, width * T, layout.size() * T),
		"exit_rect": exit_rect,
		"hiding_spots": hiding_spots,
		"doors": doors,
	}


static func tile_rect(r: Array) -> Rect2:
	return Rect2(float(r[0]) * T, float(r[1]) * T, float(r[2]) * T, float(r[3]) * T)


## Bakes navigation from wall tiles and furniture colliders. Call after build().
static func bake_navigation(region: NavigationRegion2D, bounds: Rect2) -> void:
	var poly := NavigationPolygon.new()
	poly.agent_radius = NAV_AGENT_RADIUS
	poly.parsed_geometry_type = NavigationPolygon.PARSED_GEOMETRY_STATIC_COLLIDERS
	poly.parsed_collision_mask = Layers.WALLS | Layers.FURNITURE
	poly.add_outline(PackedVector2Array([
		bounds.position,
		Vector2(bounds.end.x, bounds.position.y),
		bounds.end,
		Vector2(bounds.position.x, bounds.end.y),
	]))
	region.navigation_polygon = poly
	region.bake_navigation_polygon(false)


static func tile_to_world(p: Array) -> Vector2:
	return Vector2(float(p[0]) * T, float(p[1]) * T)
