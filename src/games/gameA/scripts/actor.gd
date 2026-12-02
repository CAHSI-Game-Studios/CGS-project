extends Node2D

signal arrived

@export var walk_speed: float = 60.0

@export_group("Animations")
@export var walk_front_animation: String = "walk_front"
@export var walk_back_animation: String = "walk_back"
@export var idle_front_animation: String = "idle_front"
@export var idle_back_animation: String = "idle_back"

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var facing_back: bool = false

var approach_target: Node2D
var approach_distance: float = 0.0
var approach_speed: float = 0.0
var approach_time_left: float = 0.0


func _ready() -> void:
	play_idle()

func appear_at(point: Vector2) -> void:
	global_position = point
	show()
	play_idle()

func walk_to(point: Vector2, speed: float = walk_speed) -> void:
	var offset := point - global_position
	if offset.length() < 1.0:
		return
	face(offset)
	sprite.play(walk_back_animation if facing_back else walk_front_animation)

	var tween := create_tween()
	tween.tween_property(self, "global_position", point, offset.length() / speed)
	await tween.finished
	play_idle()

func approach(target: Node2D, stop_distance: float, speed: float = walk_speed, max_time: float = 5.0) -> void:
	approach_target = target
	approach_distance = stop_distance
	approach_speed = speed
	approach_time_left = max_time
	await arrived

func _process(delta: float) -> void:
	if approach_target == null:
		return
	if not is_instance_valid(approach_target):
		finish_approach()
		return

	approach_time_left -= delta
	var offset := approach_target.global_position - global_position
	if offset.length() <= approach_distance or approach_time_left <= 0.0:
		face(offset)
		finish_approach()
		return

	face(offset)
	sprite.play(walk_back_animation if facing_back else walk_front_animation)
	# don't step past the stop distance
	var step: float = min(approach_speed * delta, offset.length() - approach_distance)
	global_position += offset.normalized() * step

func finish_approach() -> void:
	approach_target = null
	play_idle()
	arrived.emit()

func face(direction: Vector2) -> void:
	facing_back = direction.y < 0 and abs(direction.y) > abs(direction.x)
	if abs(direction.x) > 0.1:
		sprite.flip_h = direction.x > 0

func play_idle() -> void:
	sprite.play(idle_back_animation if facing_back else idle_front_animation)
