extends Node

@export var forest_trigger: Area2D
@export var forest_encounter: Node2D
@export var knight: Node2D
@export var knight_spawn: Marker2D
@export var knight_leave: Marker2D
@export var knight_talk_distance: float = 60

@export var oc_trigger: Area2D
@export var oc_encounter: Node2D
@export var ally: GameAAlly
@export var fight_with_oc_dialogue: Dialogue

@export var boss_trigger: Area2D
@export var boss: Node2D
@export var question_fight_boss_dialogue: Dialogue
@export var fight_boss_dialogue: Dialogue
# same X on both points so the knight walks in a perfectly straight line
@export var ally_boss_spawn: Vector2 = Vector2(3681, 1221)
@export var ally_boss_arrive: Vector2 = Vector2(3681, 989)


var game: Node


func _ready() -> void:
	# the story node is a direct child of Game A
	game = get_parent()
	knight.hide()
	forest_trigger.triggered.connect(_on_forest_trigger)
	oc_trigger.triggered.connect(_on_oc_trigger)
	boss_trigger.triggered.connect(_on_boss_trigger)
	# the boss is visible but frozen until the fight starts
	boss.process_mode = Node.PROCESS_MODE_DISABLED

## ------- BEFORE FIGHT ----------------
func _on_forest_trigger() -> void:
	await game.play_dialogue(game.before_fight_dialogue)
	forest_encounter.start()

	await forest_encounter.cleared

	# the knight walks up to the player, following them if they move
	knight.appear_at(knight_spawn.global_position)
	var player := get_player()
	if player:
		await knight.approach(player, knight_talk_distance)
	face_player(knight)

	await game.play_dialogue(game.after_fight_dialogue)

	# the player watches the knight leave
	set_player_frozen(true)
	await knight.walk_to(knight_leave.global_position)
	knight.hide()
	set_player_frozen(false)

## ------- FIGHT WITH OC ----------------
func _on_oc_trigger() -> void:
	# let the ally fight freely, wherever the player is
	var old_leash := ally.leash_radius
	var old_return := ally.return_distance
	ally.leash_radius = INF
	ally.return_distance = INF

	ally.activate()
	oc_encounter.start()

	await oc_encounter.cleared

	ally.leash_radius = old_leash
	ally.return_distance = old_return
	# get the ally back up if it was knocked out during the fight
	if ally.is_downed:
		ally.revive(ally.health_bar.max_value if ally.health_bar else 100)

	# wait for the knight to walk back to the player
	await wait_for_ally_near_player(2.0)
	await game.play_dialogue(fight_with_oc_dialogue)

	# the knight stays where he is after talking
	ally.is_waiting = true

## ------- BOSS ----------------
func _on_boss_trigger() -> void:
	# the knight waits at the castle entrance
	ally.activate()
	ally.is_waiting = true
	ally.teleport_to(ally_boss_spawn)

	await game.play_dialogue(question_fight_boss_dialogue)

	# the player watches the knight walk up to the boss
	set_player_frozen(true)
	await ally.walk_to(ally_boss_arrive)

	await game.play_dialogue(fight_boss_dialogue)
	set_player_frozen(false)

	# the fight starts: the boss and the knight come to life
	boss.process_mode = Node.PROCESS_MODE_INHERIT
	ally.is_waiting = false

## ------- HELPERS ----------------
func get_player() -> Node2D:
	return game.get_node_or_null("Player") as Node2D

func face_player(actor) -> void:
	var player := get_player()
	if player:
		actor.face(player.global_position - actor.global_position)
		actor.play_idle()

func set_player_frozen(frozen: bool) -> void:
	var player := get_player()
	if player:
		player.is_frozen = frozen

## Waits at least [param min_time] seconds AND until the ally is next to the player.
## Gives up after [param max_time] seconds so the scene can't get stuck.
func wait_for_ally_near_player(min_time: float, max_time: float = 8.0) -> void:
	var elapsed := 0.0
	while elapsed < max_time:
		var close_enough := ally.distance_to_player() <= ally.follow_distance + 10.0
		if elapsed >= min_time and close_enough:
			return
		await get_tree().process_frame
		elapsed += get_process_delta_time()
