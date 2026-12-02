extends CharacterBody2D
class_name GameAPlayer

# ->> W,A,S,D FOR MOVEMENT J,K FOR DASH AND ATTACK <<-
# ->> W,A,S,D FOR MOVEMENT J,K FOR DASH AND ATTACK <<-
@export var player_projectile_scene: PackedScene
var is_attacking: bool = false
var is_heavy_attacking: bool = false
# -------------------------
# MOVEMENT
# -------------------------

var SPEED = 80
var facing_direction = Vector2.DOWN
var facing_left = false


# -------------------------
# PLAYER STATS
# -------------------------

var health = 200
var stamina = 100

var max_health = 200
var max_stamina = stamina

var is_stamina_regen = false
var is_dash_cooldown = false
var is_attack_cooldown = false
var is_heavy_attack_cooldown = false
var is_blocking = false
var is_stunned = false
var is_frozen = false
var was_blocking = false


# -------------------------
# ATTACK STATS
# -------------------------

var base_damage = 20
var heavy_damage = 30
var crit_chance = 0.05
var crit_multiplier = 2.0

# rotation of the slash art when it points right; -90 if the art is drawn facing down
@export var slash_rotation_offset = -90.0
@onready var slash: AnimatedSprite2D = find_child("slash")


# -------------------------
# START
# -------------------------

func _ready():
	$attack_area/attack_collision.disabled = true
	$attack_area/temp_visual.hide()
	$heavy_attack_area/attack_collision.disabled = true
	$heavy_attack_area/temp_visual.hide()

	$UI/health_bar.max_value = max_health
	$UI/health_bar.value = health

	$UI/stamina_bar.max_value = max_stamina
	$UI/stamina_bar.value = stamina

	$bubble.hide()
	$bubble.animation_finished.connect(_on_bubble_animation_finished)

	slash.hide()
	slash.animation_finished.connect(slash.hide)


# -------------------------
# MAIN PLAYER LOOP
# -------------------------

func _physics_process(_delta: float) -> void:
	
	update_bubble()
	
	if is_stunned or is_frozen:
		velocity = Vector2.ZERO
		update_idle(facing_direction)
		return

	var direction = Vector2(
		Input.get_axis("move_left", "move_right"),
		Input.get_axis("move_up", "move_down")
	)


	# DASH
	if Input.is_action_just_pressed("game_a_dash") && !is_dash_cooldown && stamina >= 20:
		$hitbox_area/hitbox_collision.disabled = true

		SPEED = 350

		is_dash_cooldown = true
		is_stamina_regen = false

		$dash_cooldown.start()
		$stamina_regen.start()

		stamina -= 20
		$UI/stamina_bar.value = stamina

		await get_tree().create_timer(0.2, false).timeout

		SPEED = 100
		$hitbox_area/hitbox_collision.disabled = false


	# ATTACK & BLOCK & SHOOT
	if Input.is_action_just_pressed("game_a_attack") && !is_attack_cooldown && stamina >= 10:
		attack("k")

		is_attack_cooldown = true
		is_stamina_regen = false

		$attack_cooldown.start()
		$stamina_regen.start()

		stamina -= 10
		$UI/stamina_bar.value = stamina
		
		
	if Input.is_action_just_pressed("game_a_heavy_attack") && !is_heavy_attack_cooldown && stamina >= 30:
		attack("l")

		is_heavy_attack_cooldown = true
		is_stamina_regen = false

		$heavy_attack_cooldown.start()
		$stamina_regen.start()

		stamina -= 30
		$UI/stamina_bar.value = stamina
		
		
	if Input.is_action_pressed("game_a_blocking"):
		is_blocking=true
		direction = Vector2.ZERO
		is_stamina_regen = false
		$stamina_regen.start()

	else:
		is_blocking=false
		
	if Input.is_action_just_pressed("game_a_projectile") && !is_attack_cooldown && stamina >= 10:
		shoot()
		is_attack_cooldown = true
		is_stamina_regen = false

		$attack_cooldown.start()
		$stamina_regen.start()

		stamina -= 10
		$UI/stamina_bar.value = stamina


	# MOVEMENT / ANIMATION
	if direction != Vector2.ZERO:
		facing_direction = direction
		direction = direction.normalized()

		update_animation(facing_direction)

	else:
		update_idle(facing_direction)


	velocity = direction * SPEED

	move_and_slide()

	update_attack_area(facing_direction)
	
# -------------------------
# MOVEMENT ANIMATIONS
# -------------------------

func update_animation(direction):
	# remember the last side for the idle animation
	if direction.x != 0:
		facing_left = direction.x < 0

	# diagonals use the side animation
	if abs(direction.x) >= abs(direction.y):
		if direction.x < 0:
			$animations.play("walk_left")
		else:
			$animations.play("walk_right")
	elif direction.y < 0:
		$animations.play("walk_up")
	else:
		$animations.play("walk_down")


# -------------------------
# IDLE ANIMATIONS
# -------------------------

func update_idle(_direction):
	if facing_left:
		$animations.play("idle_left")
	else:
		$animations.play("idle_right")


# -------------------------
# BUBBLE ANIMATIONS
# -------------------------

func update_bubble():
	# only react when blocking starts or stops
	if is_blocking == was_blocking:
		return
	was_blocking = is_blocking

	if is_blocking:
		$bubble.show()
		$bubble.play("start_bubble")
	else:
		$bubble.play("remove_bubble")

func _on_bubble_animation_finished():
	if $bubble.animation == "start_bubble":
		$bubble.play("bubble")
	elif $bubble.animation == "remove_bubble":
		$bubble.hide()


# -------------------------
# ATTACK AREA DIRECTION
# -------------------------

func update_attack_area(direction):

	if direction == Vector2.UP:
		$attack_area.position = Vector2(0, -20)
		$attack_area.rotation_degrees = 180
		$heavy_attack_area.position = Vector2(0, -20)
		$heavy_attack_area.rotation_degrees = 180

	elif direction == Vector2.DOWN:
		$attack_area.position = Vector2(0, 20)
		$attack_area.rotation_degrees = 0
		$heavy_attack_area.position = Vector2(0, 20)
		$heavy_attack_area.rotation_degrees = 0

	elif direction == Vector2.LEFT:
		$attack_area.position = Vector2(-20, 0)
		$attack_area.rotation_degrees = 90
		$heavy_attack_area.position = Vector2(-20, 0)
		$heavy_attack_area.rotation_degrees = 90

	elif direction == Vector2.RIGHT:
		$attack_area.position = Vector2(20, 0)
		$attack_area.rotation_degrees = -90
		$heavy_attack_area.position = Vector2(20, 0)
		$heavy_attack_area.rotation_degrees = -90

	elif direction == Vector2(1, -1):
		$attack_area.position = Vector2(15, -15)
		$attack_area.rotation_degrees = -135
		$heavy_attack_area.position = Vector2(15, -15)
		$heavy_attack_area.rotation_degrees = -135

	elif direction == Vector2(-1, -1):
		$attack_area.position = Vector2(-15, -15)
		$attack_area.rotation_degrees = 135
		$heavy_attack_area.position = Vector2(-15, -15)
		$heavy_attack_area.rotation_degrees = 135

	elif direction == Vector2(1, 1):
		$attack_area.position = Vector2(15, 15)
		$attack_area.rotation_degrees = -45
		$heavy_attack_area.position = Vector2(15, 15)
		$heavy_attack_area.rotation_degrees = -45

	elif direction == Vector2(-1, 1):
		$attack_area.position = Vector2(-15, 15)
		$attack_area.rotation_degrees = 45
		$heavy_attack_area.position = Vector2(-15, 15)
		$heavy_attack_area.rotation_degrees = 45


# -------------------------
# ATTACK
# -------------------------

func attack(a):
	if a=="k":
		is_attacking=true
		play_slash($attack_area)
		$attack_area/attack_collision.disabled = false
		await get_tree().create_timer(0.2, false).timeout
		$attack_area/attack_collision.disabled = true
		is_attacking=false
	
	elif a=="l":
		is_heavy_attacking=true
		play_slash($heavy_attack_area)
		$heavy_attack_area/attack_collision.disabled = false
		await get_tree().create_timer(0.2, false).timeout
		$heavy_attack_area/attack_collision.disabled = true
		is_heavy_attacking=false

func play_slash(area):
	# place the slash on the attack area, facing the attack direction
	slash.global_position = area.global_position
	slash.global_rotation = facing_direction.angle() + deg_to_rad(slash_rotation_offset)
	slash.show()
	# restart it even if the previous slash is still playing
	slash.stop()
	slash.play("slash")


# -------------------------
# HEALTH
# -------------------------

func heal(amount):

	health += amount
	health = min(health, max_health)

	$UI/health_bar.value = health

# -------------------------
# STAMINA
# -------------------------

func regen_stamina(amount):

	stamina += amount
	stamina = min(stamina, max_stamina)

	$UI/stamina_bar.value = stamina


func take_damage(dmg : int):

	if is_blocking:
		stamina -= dmg
		stamina = max(stamina, 0)
		$UI/stamina_bar.value = stamina

		if stamina <= 0:
			is_blocking = false
			is_stunned = true
			$stun_cooldown.start()
		return

	if dmg >= health:
		health = 0
		get_parent().lose()
	else:
		health -= dmg

	$UI/health_bar.value = health
		
# -------------------------
# COLLISION SIGNALS
# -------------------------

func _on_attack_area_area_entered(area: Area2D) -> void:
	if not is_attacking:
		return
	if area.get_parent() == null: return
	var enemy := area.get_parent()
	if enemy is GameAEnemy:
		var direction = global_position.direction_to(enemy.global_position)
		enemy.take_damage(base_damage, direction)
		
func _on_heavy_attack_area_area_entered(area: Area2D) -> void:
	if not is_heavy_attacking:
		return
	if area.get_parent() == null: return
	var enemy := area.get_parent()
	if enemy is GameAEnemy:
		var direction = global_position.direction_to(enemy.global_position)
		enemy.take_damage(heavy_damage, direction, true)
		
func shoot():
	var projectile: GameAProjectile = player_projectile_scene.instantiate()
	projectile.direction = facing_direction.normalized()
	projectile.speed = 250.0
	projectile.damage = 10
	get_parent().add_child(projectile)
	projectile.global_position = global_position + facing_direction.normalized() * 30
	
func _on_hitbox_area_area_entered(area: Area2D) -> void:
	# make sure area its the enemy hitbox
	if area.get_parent() == null: return
	
	var enemy := area.get_parent()
	
	if enemy is GameAEnemy:
		take_damage(enemy.dmg)

func _on_attack_area_body_entered(body: Node2D) -> void:
	pass

func _on_hitbox_area_body_entered(body: Node2D) -> void:
	pass

# -------------------------
# COOLDOWN / REGEN TIMERS
# -------------------------

func _on_dash_cooldown_timeout() -> void:
	is_dash_cooldown = false

func _on_attack_cooldown_timeout() -> void:
	is_attack_cooldown = false

func _on_stamina_regen_timeout() -> void:
	is_stamina_regen = true
	$regen.start()
	
func _on_regen_timeout() -> void:
	if is_stamina_regen:
		regen_stamina(50)

	if stamina >= max_stamina || !is_stamina_regen:
		$regen.stop()


func _on_heavy_attack_cooldown_timeout() -> void:
	is_heavy_attack_cooldown=false




func _on_stun_cooldown_timeout() -> void:
	is_stunned=false;
	$stamina_regen.start()
