extends Node2D

var soldiers: Array = []
var enemies: Array = []
var buildings: Array = []
var selected := -1
var credits := 1000
var base_hp := 1000
var enemy_base_hp := 1000
var status_label: Label
var mission_over := false
var enemy_attack_timer := 0.0
var income_timer := 0.0

const BLUE := Color("#35b9ff")
const RED := Color("#f05252")

func _ready():
    for i in range(5):
        soldiers.append(make_unit("infantry", Vector2(240 + i * 38, 350)))
    for i in range(5):
        enemies.append({"pos": Vector2(1030 + i * 30, 350), "hp": 100})
    buildings.append({"type":"hq", "pos":Vector2(120,350), "hp":1000})
    create_hud()
    queue_redraw()

func make_unit(kind: String, pos: Vector2) -> Dictionary:
    return {"type":kind, "pos":pos, "target":pos, "hp":180 if kind=="tank" else 100, "cooldown":0.0}

func create_hud():
    var layer = CanvasLayer.new()
    add_child(layer)
    var panel = Panel.new()
    panel.position = Vector2(15,15)
    panel.size = Vector2(480,105)
    layer.add_child(panel)

    status_label = Label.new()
    status_label.position = Vector2(28,24)
    status_label.add_theme_font_size_override("font_size",19)
    layer.add_child(status_label)

    add_button(layer,"INFANTERI 100",20,590,train_infantry)
    add_button(layer,"TANK 250",225,590,train_tank)
    add_button(layer,"BANGUN BARAK 300",430,590,build_barracks)
    add_button(layer,"BANGUN PABRIK 500",650,590,build_factory)
    update_hud()

func add_button(layer, caption, x, y, callback):
    var b = Button.new()
    b.text = caption
    b.position = Vector2(x,y)
    b.size = Vector2(195,65)
    b.add_theme_font_size_override("font_size",15)
    b.pressed.connect(callback)
    layer.add_child(b)

func update_hud():
    status_label.text = "ART OF WAR 2 | KREDIT: %d\nMARKAS: %d | MUSUH: %d | UNIT: %d" % [credits,base_hp,enemy_base_hp,soldiers.size()]

func train_infantry():
    if credits < 100:
        return
    credits -= 100
    soldiers.append(make_unit("infantry",Vector2(180,350)))
    update_hud()
    queue_redraw()

func train_tank():
    if credits < 250 or not has_building("factory"):
        status_label.text = "Butuh pabrik kendaraan dan 250 kredit"
        return
    credits -= 250
    soldiers.append(make_unit("tank",Vector2(180,420)))
    update_hud()
    queue_redraw()

func build_barracks():
    if credits < 300 or has_building("barracks"):
        return
    credits -= 300
    buildings.append({"type":"barracks","pos":Vector2(250,180),"hp":500})
    update_hud()
    queue_redraw()

func build_factory():
    if credits < 500 or has_building("factory"):
        return
    credits -= 500
    buildings.append({"type":"factory","pos":Vector2(250,500),"hp":700})
    update_hud()
    queue_redraw()

func has_building(kind):
    for b in buildings:
        if b["type"] == kind:
            return true
    return false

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
    for unit in soldiers:
        var direction: Vector2 = unit["target"] - unit["pos"]
        var speed = 65.0 if unit["type"] == "tank" else 105.0
        if direction.length() > 4:
            unit["pos"] += direction.normalized() * speed * delta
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

    for i in range(enemies.size()-1,-1,-1):
        if enemies[i]["hp"] <= 0:
            enemies.remove_at(i)
            credits += 50
            update_hud()

    if mission_over:
        return

    # AI musuh bergerak menuju markas pemain
    for enemy in enemies:
        var direction: Vector2 = Vector2(120,350) - enemy["pos"]
        if direction.length() > 85:
            enemy["pos"] += direction.normalized() * 38.0 * delta
        else:
            base_hp = maxf(0.0, base_hp - 12.0 * delta)

    # Kredit bertambah setiap beberapa detik
    income_timer += delta
    if income_timer >= 5.0:
        income_timer = 0.0
        credits += 25
        update_hud()

    # Pasukan dapat menyerang markas musuh
    for unit in soldiers:
        if unit["pos"].distance_to(Vector2(1160,350)) < 105:
            enemy_base_hp = maxf(0.0, enemy_base_hp - 20.0 * delta)

    if enemy_base_hp <= 0:
        finish_mission(true)
    elif base_hp <= 0:
        finish_mission(false)

    queue_redraw()

func finish_mission(won: bool):
    mission_over = true
    var layer = CanvasLayer.new()
    add_child(layer)

    var panel = Panel.new()
    panel.position = Vector2(340,230)
    panel.size = Vector2(600,240)
    layer.add_child(panel)

    var title = Label.new()
    title.text = "MISI BERHASIL!" if won else "MARKAS TELAH JATUH!"
    title.position = Vector2(40,35)
    title.size = Vector2(520,70)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size",32)
    panel.add_child(title)

    var retry = Button.new()
    retry.text = "ULANGI PERTEMPURAN"
    retry.position = Vector2(150,135)
    retry.size = Vector2(300,60)
    retry.pressed.connect(func(): get_tree().reload_current_scene())
    panel.add_child(retry)

    update_hud()

func _draw():
    draw_rect(Rect2(0,0,1280,720),Color("#344b36"))
    for x in range(0,1280,80):
        draw_line(Vector2(x,0),Vector2(x,720),Color(0.8,0.9,0.7,0.08))
    for y in range(0,720,80):
        draw_line(Vector2(0,y),Vector2(1280,y),Color(0.8,0.9,0.7,0.08))
    draw_rect(Rect2(0,290,1280,110),Color("#756b50"))

    for b in buildings:
        var p: Vector2 = b["pos"]
        if b["type"] == "hq":
            draw_rect(Rect2(p.x-38,p.y-38,76,76),Color("#aab7b8"))
            draw_string(ThemeDB.fallback_font,p+Vector2(-30,60),"MARKAS",HORIZONTAL_ALIGNMENT_LEFT,-1,16)
        elif b["type"] == "barracks":
            draw_rect(Rect2(p.x-30,p.y-25,60,50),Color("#4a9dca"))
            draw_string(ThemeDB.fallback_font,p+Vector2(-30,45),"BARAK",HORIZONTAL_ALIGNMENT_LEFT,-1,16)
        elif b["type"] == "factory":
            draw_rect(Rect2(p.x-38,p.y-30,76,60),Color("#d18b43"))
            draw_string(ThemeDB.fallback_font,p+Vector2(-35,50),"PABRIK",HORIZONTAL_ALIGNMENT_LEFT,-1,16)

    draw_rect(Rect2(1125,315,70,70),Color("#c36b45"))
    draw_string(ThemeDB.fallback_font,Vector2(1080,260),"MARKAS MUSUH",HORIZONTAL_ALIGNMENT_LEFT,-1,20)

    for i in range(soldiers.size()):
        var unit = soldiers[i]
        var p: Vector2 = unit["pos"]
        if unit["type"] == "tank":
            draw_rect(Rect2(p.x-22,p.y-13,44,26),Color("#398b9c"))
            draw_rect(Rect2(p.x-8,p.y-22,24,16),Color("#65c5cc"))
            draw_line(p,p+Vector2(25,0),Color.WHITE,5)
        else:
            draw_circle(p,16,BLUE)
            draw_circle(p,8,Color("#263d55"))
        if i == selected:
            draw_arc(p,30,0,TAU,32,Color.YELLOW,3)

    for enemy in enemies:
        draw_circle(enemy["pos"],19,RED)
        draw_circle(enemy["pos"],10,Color("#4b2020"))
