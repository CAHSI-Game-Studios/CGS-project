extends Node
class_name Main

@export var terminal: DebugTerminal

@onready var hub: Node2D = $HubScene
@onready var game_manager: GameManager = $GameManager
#@onready var play_game_a: PortalItem = $HubScene/PortalGameA


func _ready() -> void:
	for node in hub.find_children("*", "Area2D", true, false):
		if node is PortalItem:
			node.portal_entered.connect(_on_portal_entered)
	game_manager.game_started.connect(_on_game_started)
	game_manager.game_exited.connect(_on_game_exited)


func _on_portal_entered(game_path: String) -> void:
	
	print("Portal requested: ", game_path)

	if not ResourceLoader.exists(game_path):
		push_error("Game scene not found: " + game_path)
		return

	print("Scene found! Starting game.")
	game_manager.start_game_from_path(game_path)


func _on_game_started(_enter_data: Variant) -> void:
	print("started")
	for layer in hub.find_children("*", "TileMapLayer", true, false):
		layer.set_deferred("collision_enabled", false)
	hub.process_mode = Node.PROCESS_MODE_DISABLED
	hub.hide()



func _on_game_exited(_exit_data: Variant) -> void:
	print("stopped")

	hub.process_mode = Node.PROCESS_MODE_INHERIT
	hub.show()
	for layer in hub.find_children("*", "TileMapLayer", true, false):
		layer.set_deferred("collision_enabled", true)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("open_terminal") and not event.is_echo():
		terminal.visible = !terminal.visible
################
#extends Node
#class_name Main
#
#@export var terminal: DebugTerminal
#@export var game_a: PackedScene
#
#@onready var hub: Node2D = $HubScene
#@onready var game_manager: GameManager = $GameManager
##@onready var play_game_a: Button = $HubScene/Menu/Center/Actions/PlayGameA
#@onready var play_game_a: Area2D = $HubScene/PortalGameA
#
#func _ready() -> void:
	#play_game_a.portal_entered.connect(_on_portal_entered)
	#game_manager.game_started.connect(_on_game_started)
	#game_manager.game_exited.connect(_on_game_exited)
#
#
#
#func _on_portal_entered() -> void:
	#print("setscene")
	#game_manager.start_game_from_packed_scene(game_a)
#
#
#func _on_game_started(_enter_data: Variant) -> void:
	#hub.hide()
#
#
#func _on_game_exited(_exit_data: Variant) -> void:
	#hub.show()
#
#
#
#func _unhandled_input(event: InputEvent) -> void:
	#if event.is_action_pressed("open_terminal") and not event.is_echo():
		#terminal.visible = !terminal.visible
########
#extends Node
#class_name Main
#
#@export var terminal: DebugTerminal
#@export var game_a: PackedScene
#
#@onready var hub: Node2D = $HubScene
#@onready var game_manager: GameManager = $GameManager
##@onready var play_game_a: Button = $HubScene/Menu/Center/Actions/PlayGameA
#@onready var play_game_a: Area2D = $HubScene/PortalGameA
#
#func _ready() -> void:
	#play_game_a.portal_entered.connect(_on_portal_entered)
	#game_manager.game_started.connect(_on_game_started)
	#game_manager.game_exited.connect(_on_game_exited)
	#play_game_a.grab_focus()
#
#
#func _on_portal_entered() -> void:
	#game_manager.start_game_from_packed_scene(game_a)
#
#
#func _on_game_started(_enter_data: Variant) -> void:
	#hub.hide()
#
#
#func _on_game_exited(_exit_data: Variant) -> void:
	#hub.show()
	#play_game_a.grab_focus()
#
#
#func _unhandled_input(event: InputEvent) -> void:
	#if event.is_action_pressed("open_terminal") and not event.is_echo():
		#terminal.visible = !terminal.visible
