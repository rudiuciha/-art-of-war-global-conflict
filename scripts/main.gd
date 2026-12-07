extends Node2D

var soldiers: Array = []
var enemies: Array = []
var selected := -1
var credits := 600
var base_hp := 1000
var enemy_base_hp := 1000
var attack_timer := 0.0
var status_label: Label

const BLUE := Color("#35b9ff")
const RED := Color("#f05252")

func _ready():
    for i in range(5):
        soldiers.append(make_unit("infantry", Vector2(240 + i * 38, 350)))
    for i in range(5):
        enemies.append({"pos": Vector2(1030 + i * 30, 350), "hp": 100})
    create_hud()
    queue_redraw()

func make_unit(kind: String, pos: Vector2) -> Dictionary:
    return {
        "type": kind,
        "pos": pos,
        "target": pos,
        "hp": 180 if kind == "tank" else 100,
        "cooldown": 0.0
    }

func create_hud():
    var layer = CanvasLayer.new()
    add_child(layer)

    var panel = Panel.new()
    panel.position = Vector2(15, 15)
    panel.size = Vector2(480, 105)
    layer.add_child(panel)

    status_label = Label.new()
    status_label.position = Vector2(28, 24)
    status_label.add_theme_font_size_override("font_size", 19)
    layer.add_child(status_label)

    var infantry_button = Button.new()
    infantry_button.text = "INFANTERI - 100"
    infantry_button.position = Vector2(20, 610)
    infantry_button.size = Vector2(210, 65)
    infantry_button.pressed.connect(train_infantry)
    layer.add_child(infantry_button)

    var tank_button = Button.new()
    tank_button.text = "TANK - 250"
    tank_button.position = Vector2(245, 610)
    tank_button.size = Vector2(190, 65)
    tank_button.pressed.connect(train_tank)
    layer.add_child(tank_button)

    update_hud()

func update_hud():
    status_label.text = "ART OF WAR 2  |  KREDIT: %d\nMARKAS: %d  |  MUSUH: %d  |  UNIT: %d" % [
        credits, base_hp, enemy_base_hp, soldiers.size()
    ]

func train_infantry():
    if credits < 100:
        return
    credits -= 100
    soldiers.append(make_unit("infantry", Vector2(180, 350)))
    update_hud()
    queue_redraw()

func train_tank():
    if credits < 250:
        return
    credits -= 250
    soldiers.append(make_unit("tank", Vector2(180, 420)))
    update_hud()
    queue_redraw()

func _unhandled_input(event):
    var point = Vector2.ZERO
    var pressed = false

    if event is InputEventScreenTouch and event.pressed:
        point = event.position
        pressed = true
    elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        point = event.position
        pressed = true

    if not pressed:
        return

    for i in range(soldiers.size()):
        if soldiers[i]["pos"].distance_to(point) < 35:
            selected = i
            queue_redraw()
            return

    if selected >= 0 and selected < soldiers.size():
        soldiers[selected]["target"] = point

func _process(delta):
    attack_timer += delta

    for unit in soldiers:
        var pos: Vector2 = unit["pos"]
        var target: Vector2 = unit["target"]
        var direction = target - pos
        var speed = 65.0 if unit["type"] == "tank" else 105.0

        if direction.length() > 4:
            unit["pos"] = pos + direction.normalized() * speed * delta

        unit["cooldown"] -= delta

        if enemies.size() > 0:
            var nearest = 0
            var distance = 99999.0
            for i in range(enemies.size()):
                var d = unit["pos"].distance_to(enemies[i]["pos"])
                if d < distance:
                    distance = d
                    nearest = i

            var attack_range = 230.0 if unit["type"] == "tank" else 145.0
            if distance <= attack_range and unit["cooldown"] <= 0:
                enemies[nearest]["hp"] -= 45 if unit["type"] == "tank" else 15
                unit["cooldown"] = 1.0

    for i in range(enemies.size() - 1, -1, -1):
        if enemies[i]["hp"] <= 0:
            enemies.remove_at(i)
            credits += 50
            update_hud()

    if attack_timer >= 1.0:
        attack_timer = 0.0
        if enemies.size() > 0:
            var target_index = 0
            var nearest_distance = 99999.0
            for i in range(soldiers.size()):
                var d = soldiers[i]["pos"].distance_to(enemies[0]["pos"])
                if d < nearest_distance:
                    nearest_distance = d
                    target_index = i
            if soldiers.size() > 0 and nearest_distance < 400:
                soldiers[target_index]["hp"] -= 8
                if soldiers[target_index]["hp"] <= 0:
                    soldiers.remove_at(target_index)
                    selected = -1

        if enemies.size() == 0:
            enemy_base_hp = max(0, enemy_base_hp - 10)
            if enemy_base_hp == 0:
                credits += 100
                enemy_base_hp = 1000

        update_hud()

    queue_redraw()

func _draw():
    draw_rect(Rect2(0, 0, 1280, 720), Color("#344b36"))

    for x in range(0, 1280, 80):
        draw_line(Vector2(x, 0), Vector2(x, 720), Color(0.8, 0.9, 0.7, 0.08))
    for y in range(0, 720, 80):
        draw_line(Vector2(0, y), Vector2(1280, y), Color(0.8, 0.9, 0.7, 0.08))

    draw_rect(Rect2(0, 290, 1280, 110), Color("#756b50"))
    draw_rect(Rect2(0, 320, 1280, 50), Color("#938364"))

    draw_circle(Vector2(120, 350), 65, Color("#34495e"))
    draw_rect(Rect2(85, 315, 70, 70), Color("#aab7b8"))
    draw_rect(Rect2(105, 295, 30, 20), Color("#d8e0e0"))

    draw_circle(Vector2(1160, 350), 65, Color("#642f2f"))
    draw_rect(Rect2(1125, 315, 70, 70), Color("#c36b45"))

    draw_string(ThemeDB.fallback_font, Vector2(65, 260), "MARKAS SEKUTU", HORIZONTAL_ALIGNMENT_LEFT, -1, 20)
    draw_string(ThemeDB.fallback_font, Vector2(1080, 260), "MARKAS MUSUH", HORIZONTAL_ALIGNMENT_LEFT, -1, 20)

    for i in range(soldiers.size()):
        var unit = soldiers[i]
        var p: Vector2 = unit["pos"]
        var is_tank = unit["type"] == "tank"

        if is_tank:
            draw_rect(Rect2(p.x - 22, p.y - 13, 44, 26), Color("#398b9c"))
            draw_rect(Rect2(p.x - 8, p.y - 22, 24, 16), Color("#65c5cc"))
            draw_line(p, p + Vector2(25, 0), Color.WHITE, 5)
        else:
            draw_circle(p, 16, BLUE)
            draw_circle(p, 8, Color("#263d55"))
            draw_line(p, p + Vector2(14, 8), Color.WHITE, 3)

        if i == selected:
            draw_arc(p, 30, 0, TAU, 32, Color.YELLOW, 3)

    for enemy in enemies:
        var p: Vector2 = enemy["pos"]
        draw_circle(p, 19, RED)
        draw_circle(p, 10, Color("#4b2020"))
        draw_line(p, p + Vector2(15, 8), Color.WHITE, 3)

    draw_rect(Rect2(25, 530, 220, 12), Color("#222222"))
    draw_rect(Rect2(25, 530, 220.0 * base_hp / 1000.0, 12), BLUE)
    draw_rect(Rect2(1035, 530, 220, 12), Color("#222222"))
    draw_rect(Rect2(1035, 530, 220.0 * enemy_base_hp / 1000.0, 12), RED)
