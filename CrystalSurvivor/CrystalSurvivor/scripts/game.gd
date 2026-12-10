extends Node2D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const ENEMY_SCRIPT = preload("res://scripts/enemy.gd")
const BULLET_SCRIPT = preload("res://scripts/bullet.gd")

var player
var enemy_spawn_timer: float = 0.0
var elapsed: float = 0.0
var score: int = 0
var game_over: bool = false
var health_bar: ProgressBar
var score_label: Label
var time_label: Label
var message_label: Label
var restart_button: Button
var rng := RandomNumberGenerator.new()

func _ready() -> void:
    rng.randomize()
    _make_background()
    _make_trees()
    _make_hud()
    _spawn_player()
    for i in range(7):
        _spawn_enemy()

func _process(delta: float) -> void:
    if game_over:
        return
    elapsed += delta
    enemy_spawn_timer += delta
    if enemy_spawn_timer >= 2.2:
        enemy_spawn_timer = 0.0
        _spawn_enemy()
    time_label.text = "TIME  %02d:%02d" % [int(elapsed) / 60, int(elapsed) % 60]
    score_label.text = "CRYSTALS  %d" % score

func _make_background() -> void:
    var bg := ColorRect.new()
    bg.color = Color("eaf4e9")
    bg.size = Vector2(960, 540)
    bg.z_index = -20
    add_child(bg)
    var grid := Node2D.new()
    grid.z_index = -19
    add_child(grid)
    for x in range(0, 960, 48):
        var line := Line2D.new()
        line.add_point(Vector2(x, 0)); line.add_point(Vector2(x, 540))
        line.default_color = Color(0.72, 0.83, 0.72, 0.22); line.width = 1
        grid.add_child(line)
    for y in range(0, 540, 48):
        var line := Line2D.new()
        line.add_point(Vector2(0, y)); line.add_point(Vector2(960, y))
        line.default_color = Color(0.72, 0.83, 0.72, 0.22); line.width = 1
        grid.add_child(line)

func _make_trees() -> void:
    var spots := [Vector2(100,100),Vector2(270,75),Vector2(480,100),Vector2(830,95),Vector2(160,390),Vector2(380,450),Vector2(700,420),Vector2(865,330),Vector2(570,270),Vector2(70,260),Vector2(760,190)]
    for p in spots:
        var tree := Sprite2D.new()
        tree.texture = load("res://assets/crystal_tree.png")
        tree.position = p
        tree.scale = Vector2(0.72,0.72)
        tree.z_index = 1
        add_child(tree)

func _make_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var panel := PanelContainer.new()
    panel.position = Vector2(16, 14)
    panel.custom_minimum_size = Vector2(270, 76)
    layer.add_child(panel)
    var box := VBoxContainer.new()
    panel.add_child(box)
    var title := Label.new(); title.text = "CRYSTAL SURVIVOR"; title.add_theme_color_override("font_color", Color("245b55")); title.add_theme_font_size_override("font_size", 18)
    box.add_child(title)
    health_bar = ProgressBar.new(); health_bar.max_value = 100; health_bar.value = 100; health_bar.show_percentage = false; health_bar.custom_minimum_size.y = 16
    box.add_child(health_bar)
    score_label = Label.new(); score_label.position = Vector2(760, 18); score_label.text = "CRYSTALS  0"; score_label.add_theme_color_override("font_color", Color("245b55")); layer.add_child(score_label)
    time_label = Label.new(); time_label.position = Vector2(760, 42); time_label.text = "TIME  00:00"; time_label.add_theme_color_override("font_color", Color("245b55")); layer.add_child(time_label)
    var help := Label.new(); help.position = Vector2(16, 510); help.text = "WASD / ARROWS: MOVE     MOUSE: AIM     LEFT CLICK / SPACE: SHOOT"; help.add_theme_color_override("font_color", Color("426a60")); layer.add_child(help)
    message_label = Label.new(); message_label.position = Vector2(330, 205); message_label.size = Vector2(300, 70); message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; message_label.add_theme_font_size_override("font_size", 34); message_label.add_theme_color_override("font_color", Color("51306d")); layer.add_child(message_label)
    restart_button = Button.new(); restart_button.text = "PLAY AGAIN"; restart_button.position = Vector2(410, 285); restart_button.size = Vector2(140, 44); restart_button.visible = false; restart_button.pressed.connect(_restart); layer.add_child(restart_button)

func _spawn_player() -> void:
    player = CharacterBody2D.new()
    player.set_script(PLAYER_SCRIPT)
    player.position = Vector2(480, 270)
    player.bullet_scene = _bullet_packed_scene()
    player.health_changed.connect(_on_health_changed)
    player.died.connect(_on_player_died)
    add_child(player)

func _bullet_packed_scene() -> PackedScene:
    var scene := PackedScene.new()
    var node := Area2D.new(); node.set_script(BULLET_SCRIPT)
    scene.pack(node)
    return scene

func _spawn_enemy() -> void:
    if game_over or not is_instance_valid(player):
        return
    var enemy = CharacterBody2D.new()
    enemy.set_script(ENEMY_SCRIPT)
    var side := rng.randi_range(0, 3)
    if side == 0: enemy.position = Vector2(rng.randf_range(20,940), 15)
    elif side == 1: enemy.position = Vector2(rng.randf_range(20,940), 525)
    elif side == 2: enemy.position = Vector2(15, rng.randf_range(20,520))
    else: enemy.position = Vector2(945, rng.randf_range(20,520))
    enemy.target = player
    enemy.move_speed = rng.randf_range(60.0, 90.0) + min(elapsed * 0.35, 45.0)
    enemy.tree_exited.connect(_on_enemy_removed)
    add_child(enemy)

func _on_enemy_removed() -> void:
    if not game_over:
        score += 1

func _on_health_changed(value: int) -> void:
    health_bar.value = value

func _on_player_died() -> void:
    game_over = true
    message_label.text = "GAME OVER"
    restart_button.visible = true
    for enemy in get_tree().get_nodes_in_group("enemies"):
        enemy.set_physics_process(false)
    player.set_physics_process(false)

func _restart() -> void:
    get_tree().reload_current_scene()
