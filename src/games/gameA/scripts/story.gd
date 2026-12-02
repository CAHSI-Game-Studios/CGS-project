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
@export var boss_encounter: Node2D
@export var question_fight_boss_dialogue: Dialogue
@export var fight_boss_dialogue: Dialogue
@export var ally_boss_spawn: Vector2 = Vector2(3681, 1221)
@export var ally_boss_arrive: Vector2 = Vector2(3681, 989)

var game: Node
var boss: GameABoss
var boss_ui: CanvasLayer


func _ready() -> void:
	game = get_parent()
	knight.hide()
	forest_trigger.triggered.connect(_on_forest_trigger)
	oc_trigger.triggered.connect(_on_oc_trigger)
	boss_trigger.triggered.connect(_on_boss_trigger)
	boss_encounter.process_mode = Node.PROCESS_MODE_DISABLED
	boss_ui = boss_encounter.find_child("BossUI", true, false)
	boss_ui.hide()
	boss = boss_encounter.get_child(0) as GameABoss
	boss.boss_defeated.connect(_on_boss_defeated)

## ------- BEFORE FIGHT ----------------
func _on_forest_trigger() -> void:
	await game.play_dialogue(game.before_fight_dialogue)
	forest_encounter.start()

	await forest_encounter.cleared

	knight.appear_at(knight_spawn.global_position)
	var player := get_player()
	if player:
		await knight.approach(player, knight_talk_distance)
	face_player(knight)

	await game.play_dialogue(game.after_fight_dialogue)

	set_player_frozen(true)
	await knight.walk_to(knight_leave.global_position)
	knight.hide()
	set_player_frozen(false)

## ------- FIGHT WITH OC ----------------
func _on_oc_trigger() -> void:
	var old_leash := ally.leash_radius
	var old_return := ally.return_distance
	ally.leash_radius = INF
	ally.return_distance = INF

	ally.activate()
	oc_encounter.start()

	await oc_encounter.cleared

	ally.leash_radius = old_leash
	ally.return_distance = old_return
	if ally.is_downed:
		ally.revive(ally.health_bar.max_value if ally.health_bar else 100)

	await wait_for_ally_near_player(2.0)
	await game.play_dialogue(fight_with_oc_dialogue)

	ally.is_waiting = true

## ------- BOSS ----------------
func _on_boss_trigger() -> void:
	ally.activate()
	ally.is_waiting = true
	ally.teleport_to(ally_boss_spawn)

	await game.play_dialogue(question_fight_boss_dialogue)

	set_player_frozen(true)
	await ally.walk_to(ally_boss_arrive)

	await game.play_dialogue(fight_boss_dialogue)
	set_player_frozen(false)

	boss_ui.show()
	boss_encounter.process_mode = Node.PROCESS_MODE_INHERIT
	ally.is_waiting = false

func _on_boss_defeated() -> void:
	game.win()

# ------- HELPERS ----------------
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

func wait_for_ally_near_player(min_time: float, max_time: float = 8.0) -> void:
	var elapsed := 0.0
	while elapsed < max_time:
		var close_enough := ally.distance_to_player() <= ally.follow_distance + 10.0
		if elapsed >= min_time and close_enough:
			return
		await get_tree().process_frame
		elapsed += get_process_delta_time()
