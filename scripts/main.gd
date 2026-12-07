extends Node2D

var soldiers: Array = []
var enemies: Array = []
var selected := -1
var credits := 500
var status_label: Label

const FRIENDLY := Color(0.20, 0.75, 1.0)
const HOSTILE := Color(0.95, 0.25, 0.18)

func _ready() -> void:
    for i in range(5):
        soldiers.append({"pos": Vector2(260 + i * 42, 340), "hp": 100, "target": Vector2(260 + i * 42, 340)})
    for i in range(4):
        enemies.append({"pos": Vector2(1030 + i * 35, 340), "hp": 100})
    make_hud()
    queue_redraw()

func make_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var panel := Panel.new()
    panel.position = Vector2(20, 18)
    panel.size = Vector2(390, 90)
    layer.add_child(panel)

    status_label = Label.new()
    status_label.position = Vector2(35, 28)
    status_label.add_theme_font_size_override("font_size", 22)
    status_label.text = "ART OF WAR 2  |  Kredit: 500"
    layer.add_child(status_label)

    var train := Button.new()
    train.text = "LATIH INFANTERI (100)"
    train.position = Vector2(25, 620)
    train.size = Vector2(260, 65)
    train.add_theme_font_size_override("font_size", 19)
    train.pressed.connect(train_soldier)
    layer.add_child(train)

    var help := Label.new()
    help.text = "Ketuk pasukan untuk memilih. Ketuk tanah untuk bergerak."
    help.position = Vector2(310, 635)
    help.add_theme_font_size_override("font_size", 18)
    layer.add_child(help)

func train_soldier() -> void:
    if credits < 100:
        status_label.text = "Kredit tidak cukup!"
        return
    credits -= 100
    soldiers.append({"pos": Vector2(180, 340), "hp": 100, "target": Vector2(180, 340)})
    update_hud()
    queue_redraw()

func update_hud() -> void:
    status_label.text = "ART OF WAR 2  |  Kredit: %d  |  Pasukan: %d" % [credits, soldiers.size()]

func _unhandled_input(event: InputEvent) -> void:
    var point := Vector2.ZERO
    var pressed := false
    if event is InputEventScreenTouch and event.pressed:
        point = event.position
        pressed = true
    elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        point = event.position
        pressed = true
    if not pressed:
        return

    for i in range(soldiers.size()):
        if soldiers[i]["pos"].distance_to(point) < 42:
            selected = i
            queue_redraw()
            return

    if selected >= 0 and selected < soldiers.size():
        soldiers[selected]["target"] = point
        queue_redraw()

func _process(delta: float) -> void:
    for unit in soldiers:
        var direction: Vector2 = unit["target"] - unit["pos"]
        if direction.length() > 3:
            unit["pos"] += direction.normalized() * 105.0 * delta

    for enemy in enemies:
        var target := Vector2(260, 340)
        var direction: Vector2 = target - enemy["pos"]
        if direction.length() > 170:
            enemy["pos"] += direction.normalized() * 27.0 * delta

    for i in range(enemies.size() - 1, -1, -1):
        for soldier in soldiers:
            if soldier["pos"].distance_to(enemies[i]["pos"]) < 55:
                enemies[i]["hp"] -= 30.0 * delta
                break
        if enemies[i]["hp"] <= 0:
            enemies.remove_at(i)
            credits += 50
            update_hud()

    queue_redraw()

func _draw() -> void:
    draw_rect(Rect2(0, 0, 1280, 720), Color("#344b36"))
    for x in range(0, 1280, 80):
        draw_line(Vector2(x, 0), Vector2(x, 720), Color(0.7, 0.8, 0.6, 0.08), 1)
    for y in range(0, 720, 80):
        draw_line(Vector2(0, y), Vector2(1280, y), Color(0.7, 0.8, 0.6, 0.08), 1)

    draw_rect(Rect2(0, 285, 1280, 110), Color("#756b50"))
    draw_rect(Rect2(0, 310, 1280, 60), Color("#8a8060"))

    draw_set_transform(Vector2(120, 340))
    draw_circle(Vector2.ZERO, 75, Color("#34495e"))
    draw_circle(Vector2.ZERO, 54, Color("#54758a"))
    draw_rect(Rect2(-32, -30, 64, 60), Color("#aab7b8"))
    draw_rect(Rect2(-18, -45, 36, 15), Color("#d8e0e0"))
    draw_set_transform(Vector2.ZERO)

    draw_set_transform(Vector2(1160, 340))
    draw_circle(Vector2.ZERO, 70, Color("#642f2f"))
    draw_circle(Vector2.ZERO, 48, Color("#9b4540"))
    draw_rect(Rect2(-30, -28, 60, 56), Color("#c36b45"))
    draw_set_transform(Vector2.ZERO)

    for i in range(soldiers.size()):
        var p: Vector2 = soldiers[i]["pos"]
        draw_circle(p, 19, FRIENDLY if i != selected else Color.YELLOW)
        draw_circle(p, 11, Color("#263d55"))
        draw_line(p + Vector2(-7, -5), p + Vector2(9, 7), Color.WHITE, 3)
        if i == selected:
            draw_arc(p, 27, 0, TAU, 32, Color.YELLOW, 3)

    for enemy in enemies:
        var p: Vector2 = enemy["pos"]
        draw_circle(p, 20, HOSTILE)
        draw_circle(p, 11, Color("#4b2020"))
        draw_line(p + Vector2(-7, -5), p + Vector2(9, 7), Color.WHITE, 3)

    draw_string(ThemeDB.fallback_font, Vector2(75, 245), "MARKAS SEKUTU", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color.WHITE)
    draw_string(ThemeDB.fallback_font, Vector2(1060, 245), "MARKAS MUSUH", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color.WHITE)
