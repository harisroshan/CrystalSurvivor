extends CharacterBody2D

signal health_changed(current_health: int)
signal died

@export var move_speed: float = 260.0
@export var max_health: int = 100
var health: int = 100
var bullet_scene: PackedScene
var shoot_timer: float = 0.0
var shoot_delay: float = 0.22

func _ready() -> void:
    health = max_health
    add_to_group("player")
    var sprite := Sprite2D.new()
    sprite.texture = load("res://assets/player_robot.png")
    sprite.scale = Vector2(0.72, 0.72)
    add_child(sprite)
    var shape := CollisionShape2D.new()
    var circle := CircleShape2D.new()
    circle.radius = 22.0
    shape.shape = circle
    add_child(shape)

func _physics_process(delta: float) -> void:
    var input_vector := Vector2.ZERO
    input_vector.x = float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
    input_vector.y = float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) - float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))
    velocity = input_vector.normalized() * move_speed
    move_and_slide()
    global_position.x = clamp(global_position.x, 28.0, 932.0)
    global_position.y = clamp(global_position.y, 28.0, 512.0)
    look_at(get_global_mouse_position())
    shoot_timer -= delta
    if (Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or Input.is_key_pressed(KEY_SPACE)) and shoot_timer <= 0.0:
        shoot()
        shoot_timer = shoot_delay

func shoot() -> void:
    if bullet_scene == null:
        return
    var bullet = bullet_scene.instantiate()
    get_tree().current_scene.add_child(bullet)
    bullet.global_position = global_position + (get_global_mouse_position() - global_position).normalized() * 28.0
    bullet.direction = (get_global_mouse_position() - global_position).normalized()

func take_damage(amount: int) -> void:
    health = max(health - amount, 0)
    health_changed.emit(health)
    if health <= 0:
        died.emit()
