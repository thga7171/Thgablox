extends CanvasLayer

var move_vector := Vector2.ZERO
var jump_requested := false
var joystick_id := -1
var joystick_origin := Vector2.ZERO
var joystick_current := Vector2.ZERO
var jump_touch_id := -1
var stick_radius := 72.0
var jump_center := Vector2.ZERO

func _ready() -> void:
    get_viewport().size_changed.connect(queue_redraw)
    queue_redraw()

func _draw() -> void:
    var size = get_viewport().get_visible_rect().size
    joystick_origin = Vector2(118, size.y - 142)
    jump_center = Vector2(size.x - 100, size.y - 132)
    draw_circle(joystick_origin, stick_radius, Color(0.08, 0.08, 0.1, 0.36))
    draw_circle(joystick_origin, stick_radius, Color(1, 1, 1, 0.25), false, 4)
    var knob = joystick_current if joystick_id != -1 else joystick_origin
    draw_circle(knob, 31, Color(0.9, 0.9, 0.95, 0.7))
    draw_circle(jump_center, 53, Color(0.95, 0.42, 0.12, 0.8))
    draw_circle(jump_center, 53, Color(1, 1, 1, 0.8), false, 4)
    draw_string(ThemeDB.fallback_font, jump_center + Vector2(-25, 9), "JUMP", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color.WHITE)
    draw_string(ThemeDB.fallback_font, Vector2(24, 44), "THGABLOX", HORIZONTAL_ALIGNMENT_LEFT, -1, 25, Color.WHITE)

func _input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed:
            if event.position.distance_to(joystick_origin) < 110 and joystick_id == -1:
                joystick_id = event.index
                joystick_current = event.position
                _update_move()
            elif event.position.distance_to(jump_center) < 65:
                jump_touch_id = event.index
                jump_requested = true
        else:
            if event.index == joystick_id:
                joystick_id = -1
                move_vector = Vector2.ZERO
                joystick_current = joystick_origin
                queue_redraw()
            if event.index == jump_touch_id:
                jump_touch_id = -1
    elif event is InputEventScreenDrag and event.index == joystick_id:
        joystick_current = joystick_origin + (event.position - joystick_origin).limit_length(stick_radius)
        _update_move()

func _update_move() -> void:
    var offset = joystick_current - joystick_origin
    move_vector = Vector2(offset.x / stick_radius, -offset.y / stick_radius).limit_length(1.0)
    queue_redraw()
