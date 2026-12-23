@tool
extends EditorPlugin
## Registers the export plugin that wires Google Play Billing into Android (Gradle) builds.

var _export: EditorExportPlugin


func _enter_tree() -> void:
	_export = preload("res://addons/robo_billing/export_plugin.gd").new()
	add_export_plugin(_export)


func _exit_tree() -> void:
	if _export:
		remove_export_plugin(_export)
		_export = null
