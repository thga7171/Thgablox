extends Node3D

const PlayerScript = preload("res://scripts/player.gd")
const HudScript = preload("res://scripts/mobile_hud.gd")

func _ready() -> void:
    _make_environment()
    _make_city()
    var player = CharacterBody3D.new()
    player.name = "Player"
    player.set_script(PlayerScript)
    add_child(player)
    player.position = Vector3(0, 1.2, 5)
    var hud = Control.new()
    hud.name = "MobileHUD"
    hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    hud.set_script(HudScript)
    var hud_layer = CanvasLayer.new()
    hud_layer.add_child(hud)
    add_child(hud_layer)
    player.set("hud", hud)

func _make_environment() -> void:
    var world = WorldEnvironment.new()
    var env = Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = Sky.new()
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.72, 0.78, 0.9)
    env.ambient_light_energy = 0.8
    world.environment = env
    add_child(world)
    var sun = DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-52, -28, 0)
    sun.light_energy = 1.25
    add_child(sun)
    _box("Grass", Vector3(0, -0.6, 0), Vector3(180, 1, 180), Color(0.25, 0.62, 0.3), true)
    _box("MainRoad", Vector3(0, -0.08, 0), Vector3(18, 0.12, 150), Color(0.18, 0.19, 0.22), true)
    _box("CrossRoad", Vector3(0, -0.07, -18), Vector3(150, 0.13, 14), Color(0.18, 0.19, 0.22), true)
    for z in range(-65, 75, 12):
        _box("RoadLine", Vector3(0, 0.01, z), Vector3(0.35, 0.025, 5), Color(1, 0.88, 0.35), false)
    for x in [-7.0, 7.0]:
        for z in range(-65, 75, 12):
            _box("Sidewalk", Vector3(x, 0.03, z), Vector3(2.2, 0.25, 10), Color(0.58, 0.59, 0.61), true)

func _make_city() -> void:
    var colors = [Color(0.83,0.38,0.27), Color(0.34,0.52,0.76), Color(0.78,0.72,0.52), Color(0.48,0.62,0.53)]
    var rng = RandomNumberGenerator.new()
    rng.randomize()
    for side in [-1, 1]:
        for i in range(11):
            var x = side * rng.randf_range(15,  thirty())
            var z = -58 + i * 12
            var h = rng.randf_range(9, 27)
            var w = rng.randf_range(7, 11)
            var d = rng.randf_range(7, 10)
            var color = colors[rng.randi_range(0, colors.size() - 1)]
            _box("Building_%d_%d" % [side, i], Vector3(x, h / 2.0, z), Vector3(w, h, d), color, true)
            _add_windows(x, h, z, w, d)

func thirty() -> float:
    return 24.0

func _add_windows(x: float, h: float, z: float, w: float, d: float) -> void:
    var window_mat = Color(0.62, 0.83, 0.96)
    for floor_index in range(1, int(h / 3.5)):
        for column in range(2):
            var wx = x + (float(column) - 0.5) * w * 0.48
            _box("Window", Vector3(wx, floor_index * 3.5, z - d / 2.0 - 0.035), Vector3(1.25, 1.45, 0.08), window_mat, false)

func _box(label: String, pos: Vector3, size: Vector3, color: Color, collision: bool) -> void:
    var body = StaticBody3D.new() if collision else Node3D.new()
    body.name = label
    body.position = pos
    var mesh_instance = MeshInstance3D.new()
    var mesh = BoxMesh.new()
    mesh.size = size
    mesh_instance.mesh = mesh
    var material = StandardMaterial3D.new()
    material.albedo_color = color
    mesh_instance.material_override = material
    body.add_child(mesh_instance)
    if collision:
        var shape_node = CollisionShape3D.new()
        var shape = BoxShape3D.new()
        shape.size = size
        shape_node.shape = shape
        body.add_child(shape_node)
    add_child(body)
