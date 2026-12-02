extends Node2D

@onready var sprite: Sprite2D = $Sprite2D
# Declare signals that the main scene can listen to
signal lane_pressed(note_index: int)

# Array mapping lane indices to your input actions
const NOTE_ACTIONS: Array[String] = [
	"s_note", # s
	"d_note", # d
	"j_note", # j
	"k_note"  # k
]
var fps := 6.0
var _t := 0.0

func _process(delta: float) -> void:
	_t += delta * fps
	sprite.frame = int(_t) % (sprite.hframes * sprite.vframes)

func _input(event: InputEvent) -> void:
	for i in range(NOTE_ACTIONS.size()):
		if event.is_action_pressed(NOTE_ACTIONS[i]):
			lane_pressed.emit(i)
			get_viewport().set_input_as_handled()
			break
