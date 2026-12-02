class_name GameAEncounter
extends Node2D

signal cleared


@export var trigger: Area2D

var is_active: bool = false
var enemies_left: int = 0


func _ready() -> void:
	# hidden and frozen until the encounter starts
	hide()
	process_mode = Node.PROCESS_MODE_DISABLED
	if trigger:
		trigger.triggered.connect(start)

func start() -> void:
	if is_active:
		return
	is_active = true
	show()
	process_mode = Node.PROCESS_MODE_INHERIT

	for child in get_children():
		if child is GameAEnemy:
			enemies_left += 1
			child.tree_exiting.connect(_on_enemy_exiting.bind(child))

	if enemies_left == 0:
		cleared.emit()

func _on_enemy_exiting(enemy: GameAEnemy) -> void:
	# only count real deaths: when the game restarts, enemies leave the tree without dying
	if not enemy.is_queued_for_deletion():
		return
	enemies_left -= 1
	if enemies_left == 0:
		is_active = false
		cleared.emit()
