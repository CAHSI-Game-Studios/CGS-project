extends Area2D

signal triggered

@export var one_shot: bool = true

var has_triggered: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body is not GameAPlayer:
		return
	if one_shot and has_triggered:
		return
	has_triggered = true
	triggered.emit.call_deferred()
