class_name Format
extends RefCounted


## 1100 -> "$1.100" in Spanish, "$1,100" in English.
static func money(value: int) -> String:
	var sep := "." if Loc.lang() == "es" else ","
	var s := str(absi(value))
	var out := ""
	while s.length() > 3:
		out = sep + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return ("-" if value < 0 else "") + "$" + s + out


static func time(seconds: float) -> String:
	var t := maxi(0, ceili(seconds))
	return "%d:%02d" % [t / 60, t % 60]
