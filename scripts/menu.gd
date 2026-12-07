extends Control

func _ready():
    var bg = ColorRect.new()
    bg.color = Color("#172b35")
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(bg)

    var title = Label.new()
    title.text = "ART OF WAR 2"
    title.position = Vector2(0,150)
    title.size = Vector2(1280,100)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size",58)
    add_child(title)

    var subtitle = Label.new()
    subtitle.text = "GLOBAL CONFLICT — REMAKE"
    subtitle.position = Vector2(0,250)
    subtitle.size = Vector2(1280,50)
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.add_theme_font_size_override("font_size",25)
    subtitle.modulate = Color("#75c9e8")
    add_child(subtitle)

    var start = Button.new()
    start.text = "MULAI PERTEMPURAN"
    start.position = Vector2(440,370)
    start.size = Vector2(400,80)
    start.add_theme_font_size_override("font_size",26)
    start.pressed.connect(start_game)
    add_child(start)

    var info = Label.new()
    info.text = "STRATEGI • PERTAHANAN • PENAKLUKAN"
    info.position = Vector2(0,520)
    info.size = Vector2(1280,50)
    info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    info.add_theme_font_size_override("font_size",20)
    add_child(info)

func start_game():
    get_tree().change_scene_to_file("res://main.tscn")
