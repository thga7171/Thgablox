extends CharacterBody3D

var hud: CanvasLayer
var speed := 8.0
var jump_velocity := 8.0
var gravity := 22.0
var camera_yaw := 0.0
var camera_pitch := -0.22
var look_touch := -1
var last_look := Vector2.ZERO
var camera_pivot: Node3D

func _ready() -> void:
    _build_avatar()
    camera_pivot = Node3D.new()
    camera_pivot.position = Vector3(0, 2.3, 0)
    add_child(camera_pivot)
    var camera = Camera3D.new()
    camera.position = Vector3(0, 2.2, 7.5)
    camera.rotation_degrees.x = -10
    camera.current = true
    camera_pivot.add_child(camera)
    floor_snap_length = 0.3

func _build_avatar() -> void:
    var capsule = CapsuleMesh.new()
    capsule.radius = 0.48
    capsule.height = 1.8
    _part("Body", capsule, Vector3(0, 1.0, 0), Color(0.98, 0.48, 0.12))
    var head = BoxMesh.new()
    head.size = Vector3(0.9, 0.9, 0.9)
    _part("Head", head, Vector3(0, 2.35, 0), Color(0.92, 0.72, 0.53))
    var leg = BoxMesh.new()
    leg.size = Vector3(0.38, 0.85, 0.4)
    _part("LeftLeg", leg, Vector3(-0.25, 0.38, 0), Color(0.15, 0.25, 0.72))
    _part("RightLeg", leg, Vector3(0.25, 0.38, 0), Color(0.15, 0.25, 0.72))
    var arm = BoxMesh.new()
    arm.size = Vector3(0.32, 0.95, 0.38)
    _part("LeftArm", arm, Vector3(-0.72, 1.05, 0), Color(0.92, 0.72, 0.53))
    _part("RightArm", arm, Vector3(0.72, 1.05, 0), Color(0.92, 0.72, 0.53))
    var shape = CollisionShape3D.new()
    var capsule_shape = CapsuleShape3D.new()
    capsule_shape.radius = 0.45
    capsule_shape.height = 2.7
    shape.shape = capsule_shape
    shape.position.y = 1.35
    add_child(shape)

func _part(label: String, mesh: Mesh, pos: Vector3, color: Color) -> void:
    var item = MeshInstance3D.new()
    item.name = label
    item.mesh = mesh
    item.position = pos
    var mat = StandardMaterial3D.new()
    mat.albedo_color = color
    item.material_override = mat
    add_child(item)

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= gravity * delta
    elif hud and hud.jump_requested:
        velocity.y = jump_velocity
        hud.jump_requested = false
    var input_dir = Vector2.ZERO
    if hud:
        input_dir = hud.move_vector
    else:
        input_dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
    var forward = Vector3(-sin(camera_yaw), 0, -cos(camera_yaw))
    var right = Vector3(-forward.z, 0, forward.x)
    var direction = (right * input_dir.x + forward * input_dir.y).normalized()
    velocity.x = direction.x * speed
    velocity.z = direction.z * speed
    if direction.length() > 0.1:
        rotation.y = atan2(direction.x, direction.z)
    move_and_slide()

func _input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed and event.position.x > get_viewport().get_visible_rect().size.x * 0.35 and event.position.y < get_viewport().get_visible_rect().size.y * 0.72:
            look_touch = event.index
            last_look = event.position
        elif not event.pressed and event.index == look_touch:
            look_touch = -1
    elif event is InputEventScreenDrag and event.index == look_touch:
        var delta = event.position - last_look
        camera_yaw -= delta.x * 0.006
        camera_pitch = clamp(camera_pitch - delta.y * 0.003, -0.65, 0.12)
        last_look = event.position
        camera_pivot.rotation = Vector3(camera_pitch, camera_yaw, 0)
