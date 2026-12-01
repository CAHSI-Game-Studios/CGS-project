class_name PortalItem
extends Area2D
var _activated: bool = false
signal portal_entered(game_path: String)

@export var game_path: String = ""


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("Player"):
		return
	if _activated:
		return
	_activated = true
	print ("changegame")
	portal_entered.emit(game_path)
