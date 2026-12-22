extends RefCounted

var r


func _entry(id: String, slots: int, value: int, main := false) -> Dictionary:
	return Inventory.make_entry(id, {"name": id, "slots": slots, "value": value}, main)


func test_capacity_and_totals() -> void:
	var inv := Inventory.new(10)
	r.check(inv.add(_entry("tv", 4, 1100)), "tv fits")
	r.check(inv.add(_entry("notebook", 2, 650)), "notebook fits")
	r.eq(inv.used_slots(), 6, "used slots")
	r.eq(inv.total_value(), 1750, "total value")
	r.check(inv.add(_entry("tv", 4, 1100)), "second tv fits exactly")
	r.check(not inv.can_fit(1), "backpack is full")
	r.check(not inv.add(_entry("watch", 1, 150)), "cannot exceed capacity")
	r.eq(inv.used_slots(), 10, "still 10 slots")


func test_remove_and_has_item() -> void:
	var inv := Inventory.new(10)
	inv.add(_entry("gold_watch", 1, 250, true))
	inv.add(_entry("phone", 1, 300))
	r.check(inv.has_item("gold_watch"), "has main item")
	var removed := inv.remove_at(0)
	r.eq(removed["item_id"], "gold_watch", "removed the right entry")
	r.check(not inv.has_item("gold_watch"), "main item gone after drop")
	r.eq(inv.total_value(), 300, "dropped item no longer counts as loot")
	r.check(inv.remove_at(5).is_empty(), "out-of-range remove is safe")


func test_format_money() -> void:
	r.eq(Format.money(0), "$0", "zero")
	r.eq(Format.money(150), "$150", "hundreds")
	r.eq(Format.money(1100), "$1.100", "thousands")
	r.eq(Format.money(1234567), "$1.234.567", "millions")
	r.eq(Format.time(61.2), "1:02", "time format rounds up")
