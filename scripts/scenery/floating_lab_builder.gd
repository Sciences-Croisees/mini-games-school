@tool
class_name FloatingLabBuilder
extends Node3D

const MAIN_ISLAND_RADIUS := 11.5
const MAIN_ISLAND_DEPTH := 9.0
const MAIN_ISLAND_SALT := 0.0
const GRASS_SEGMENTS := 48

const SAND := Color(0.91, 0.8, 0.62)
const OCHRE := Color(0.82, 0.58, 0.34)
const WARM_BROWN := Color(0.6, 0.39, 0.25)
const DARK_BROWN := Color(0.36, 0.24, 0.2)
const GREY_VIOLET := Color(0.46, 0.4, 0.54)
const WALL_LIGHT := Color(0.9, 0.84, 0.72)
const WALL_SHADE := Color(0.76, 0.66, 0.53)
const GRASS_APPLE := Color(0.45, 0.74, 0.3)
const GRASS_LIGHT := Color(0.66, 0.87, 0.44)
const GRASS_SKIRT := Color(0.36, 0.6, 0.27)

const TURQUOISE := Color(0.52, 0.85, 0.8)
const LAB_OCHRE := Color(0.87, 0.71, 0.47)
const LAB_ORANGE := Color(0.98, 0.5, 0.16)
const SLIDE_ORANGE := Color(0.94, 0.56, 0.22)
const METAL_GREY := Color(0.66, 0.68, 0.74)
const FRAME_CREAM := Color(0.96, 0.93, 0.85)
const TRACK_BLUE := Color(0.46, 0.74, 0.96)
const RAIL_YELLOW := Color(0.96, 0.77, 0.3)
const TRACK_UNDERSIDE := Color(0.46, 0.5, 0.56)
const GLASS_TINT := Color(0.86, 0.94, 1.0)

const PETAL_COLORS: Array[Color] = [Color(1.0, 0.36, 0.62), Color(0.68, 0.36, 0.88), Color(0.77, 0.67, 0.96), Color(1.0, 0.83, 0.3), Color(1.0, 0.57, 0.22)]
const HEART_COLORS: Array[Color] = [Color(1.0, 0.86, 0.32), Color(1.0, 0.62, 0.2), Color(1.0, 0.96, 0.85)]
const FOLIAGE_COLORS: Array[Color] = [Color(0.74, 0.87, 0.3), Color(0.47, 0.74, 0.33), Color(0.27, 0.54, 0.31), Color(0.18, 0.41, 0.27)]
const VIAL_LIQUIDS: Array[Color] = [Color(0.62, 0.2, 0.88), Color(0.93, 0.17, 0.25), Color(1.0, 0.55, 0.12), Color(0.2, 0.5, 0.98), Color(0.25, 0.86, 0.4)]
const CORK_COLORS: Array[Color] = [Color(0.87, 0.77, 0.6), Color(0.8, 0.8, 0.82), Color(0.82, 0.62, 0.72)]
const CORAL_BASE := Color(1.0, 0.42, 0.28)
const CORAL_TIP := Color(1.0, 0.74, 0.58)
const TEAL_TUBE := Color(0.24, 0.6, 0.63)
const WATER_GREEN := Color(0.5, 0.82, 0.72)
const TUBE_PINKS: Array[Color] = [Color(0.8, 0.45, 0.85), Color(0.95, 0.55, 0.75), Color(0.66, 0.46, 0.9)]
const GREENHOUSE_PLANTS: Array[Color] = [Color(0.76, 0.9, 0.66), Color(0.97, 0.93, 0.8), Color(1.0, 0.78, 0.82)]

@export var random_seed := 7:
	set(value):
		random_seed = value
		if is_node_ready():
			rebuild()

var rng := RandomNumberGenerator.new()
var noise := FastNoiseLite.new()
var unit_sphere: SphereMesh
var materials_by_key: Dictionary = {}
var terraces: Array[Dictionary] = []
var exclusions: Array[Vector3] = []
var bobbing_islets: Array[Node3D] = []
var islet_rest_heights: Array[float] = []
var vial_followers: Array[PathFollow3D] = []
var bubbles: Array[MeshInstance3D] = []
var pulsing_lights: Array[OmniLight3D] = []
var pulsing_base_energies: Array[float] = []
var sparkle_orbit: Node3D
var elapsed := 0.0


func _ready() -> void:
	rebuild()


func _process(delta: float) -> void:
	elapsed += delta
	for index in bobbing_islets.size():
		var islet := bobbing_islets[index]
		islet.position.y = islet_rest_heights[index] + sin(elapsed * 0.6 + float(islet.get_meta("phase"))) * 0.35
	for follower in vial_followers:
		follower.progress += delta * 0.45
	for bubble in bubbles:
		bubble.position.y += float(bubble.get_meta("rise_speed")) * delta
		if bubble.position.y > float(bubble.get_meta("ceiling")):
			bubble.position.y = float(bubble.get_meta("floor"))
	if sparkle_orbit != null:
		sparkle_orbit.rotate_y(delta * 0.5)
	for index in pulsing_lights.size():
		pulsing_lights[index].light_energy = pulsing_base_energies[index] * (0.85 + 0.15 * sin(elapsed * 2.3 + index))


func rebuild() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	materials_by_key.clear()
	terraces.clear()
	exclusions.clear()
	bobbing_islets.clear()
	islet_rest_heights.clear()
	vial_followers.clear()
	bubbles.clear()
	pulsing_lights.clear()
	pulsing_base_energies.clear()
	sparkle_orbit = null
	elapsed = 0.0
	rng.seed = random_seed
	noise.seed = random_seed
	noise.frequency = 0.05
	unit_sphere = _sphere(0.5)
	_build_main_island()
	_build_terraces()
	_build_left_dome()
	_build_central_dome()
	_build_tower()
	_build_greenhouse()
	_build_coil_flask()
	_build_pipes()
	_build_conveyor()
	_build_slide()
	_build_crystals()
	_build_foreground_reef()
	_build_ground_vials()
	_build_vegetation()
	_build_islets()


func _build_main_island() -> void:
	var island := _group(self, "MainIsland", Vector3.ZERO)
	_floating_rock(island, MAIN_ISLAND_RADIUS, MAIN_ISLAND_DEPTH, MAIN_ISLAND_SALT)


func _build_terraces() -> void:
	_terrace(Vector2(-3.0, -2.8), 5.0, 0.8, 17.0)
	_terrace(Vector2(-5.0, -6.0), 2.3, 1.7, 29.0)


func _terrace(center: Vector2, radius: float, top: float, salt: float) -> void:
	var terrace := _group(self, "Terrace", Vector3(center.x, top, center.y))
	_mesh(terrace, _rock_mesh(radius, top + 0.6, 0.94, 1.0, 0.03, salt, _wall_gradient()), _rock_material(), Vector3.ZERO)
	_mesh(terrace, _grass_cap_mesh(radius * 0.97, salt, 0.14), _grass_material(), Vector3.ZERO)
	terraces.append({"center": center, "radius": radius * 0.97, "top": top, "salt": salt})


func _build_left_dome() -> void:
	var dome := _group(self, "PurpleDome", Vector3(-5.0, 0.8, -1.5))
	_mesh(dome, _cylinder(1.85, 1.95, 0.6), _satin(LAB_OCHRE), Vector3(0.0, 0.3, 0.0))
	_mesh(dome, _ring(1.9, 0.12), _glossy(LAB_ORANGE), Vector3(0.0, 0.6, 0.0))
	_mesh(dome, _sphere(1.55, true), _liquid(Color(0.38, 0.08, 0.62), Color(0.95, 0.55, 0.95), 0.82, 0.7, 0.03), Vector3(0.0, 0.6, 0.0), Vector3.ZERO, Vector3(1.0, 0.75, 1.0))
	_glass_mesh(dome, _sphere(1.7, true), Vector3(0.0, 0.6, 0.0))
	for angle in [0.0, 90.0]:
		_mesh(dome, _ring(1.71, 0.07), _satin(LAB_OCHRE), Vector3(0.0, 0.6, 0.0), Vector3(90.0, angle, 0.0))
	_mesh(dome, _cylinder(0.22, 0.3, 0.3), _glossy(METAL_GREY, 0.6), Vector3(0.0, 2.35, 0.0))
	var bubble_material := _emissive(Color(1.0, 0.82, 1.0), 2.0)
	for index in 16:
		var angle := rng.randf() * TAU
		var distance := sqrt(rng.randf()) * 1.1
		var ceiling := 0.6 + 1.16 * sqrt(1.0 - pow(distance / 1.55, 2.0)) - 0.1
		var bubble := _mesh(dome, unit_sphere, bubble_material, Vector3(cos(angle) * distance, rng.randf_range(0.7, ceiling), sin(angle) * distance), Vector3.ZERO, Vector3.ONE * rng.randf_range(0.06, 0.15))
		bubble.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bubble.set_meta("rise_speed", rng.randf_range(0.15, 0.4))
		bubble.set_meta("floor", 0.7)
		bubble.set_meta("ceiling", ceiling)
		bubbles.append(bubble)
	_light(dome, Vector3(0.0, 1.3, 0.0), Color(0.75, 0.35, 1.0), 1.6, 4.5, true)
	_exclude(Vector2(-5.0, -1.5), 2.3)


func _build_central_dome() -> void:
	var dome := _group(self, "BlueDome", Vector3(-0.5, 0.8, -3.5))
	_mesh(dome, _cylinder(2.3, 2.4, 0.7), _satin(LAB_OCHRE), Vector3(0.0, 0.35, 0.0))
	_mesh(dome, _ring(2.35, 0.14), _glossy(LAB_ORANGE), Vector3(0.0, 0.7, 0.0))
	_mesh(dome, _sphere(1.95, true), _liquid(Color(0.16, 0.3, 1.0), Color(0.62, 0.36, 1.0), 0.35, 0.9), Vector3(0.0, 0.7, 0.0))
	_mesh(dome, _sphere(0.95), _liquid(Color(0.3, 0.45, 1.0), Color(0.85, 0.6, 1.0), 0.75, 2.2, 0.04), Vector3(0.0, 1.55, 0.0))
	_glass_mesh(dome, _sphere(2.1, true), Vector3(0.0, 0.7, 0.0))
	for angle in [0.0, 45.0, 90.0, 135.0]:
		_mesh(dome, _ring(2.12, 0.08), _satin(WALL_LIGHT), Vector3(0.0, 0.7, 0.0), Vector3(90.0, angle, 0.0))
	_mesh(dome, _cylinder(0.3, 0.4, 0.3), _glossy(LAB_ORANGE), Vector3(0.0, 2.85, 0.0))
	sparkle_orbit = _group(dome, "Sparkles", Vector3(0.0, 1.5, 0.0))
	var sparkle_material := _emissive(Color(0.8, 0.9, 1.0), 4.0)
	for index in 20:
		var direction := Vector3(rng.randf_range(-1.0, 1.0), rng.randf_range(-0.3, 1.0), rng.randf_range(-1.0, 1.0)).normalized()
		var sparkle := _mesh(sparkle_orbit, unit_sphere, sparkle_material, direction * rng.randf_range(1.1, 1.7), Vector3.ZERO, Vector3.ONE * rng.randf_range(0.05, 0.1))
		sparkle.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_light(dome, Vector3(0.0, 1.5, 0.0), Color(0.45, 0.45, 1.0), 2.2, 6.0, true)
	_exclude(Vector2(-0.5, -3.5), 2.7)


func _build_tower() -> void:
	var tower := _group(self, "Tower", Vector3(3.8, 0.1, -1.8))
	_mesh(tower, _cylinder(1.3, 1.4, 0.7), _satin(LAB_OCHRE), Vector3(0.0, 0.35, 0.0))
	_mesh(tower, _ring(1.32, 0.14), _glossy(LAB_ORANGE), Vector3(0.0, 0.7, 0.0))
	_mesh(tower, _sphere(0.75), _emissive(Color(1.0, 0.32, 0.1), 5.0), Vector3(0.0, 0.95, 0.0), Vector3.ZERO, Vector3(1.0, 0.55, 1.0))
	_mesh(tower, _sphere(0.4), _emissive(Color(1.0, 0.62, 0.2), 6.0), Vector3(0.0, 1.35, 0.0))
	for index in 3:
		var angle := TAU * index / 3.0
		_mesh(tower, _cylinder(0.05, 0.05, 1.4, 8), _glossy(LAB_OCHRE, 0.4), Vector3(cos(angle) * 0.85, 1.4, sin(angle) * 0.85))
	_glass_mesh(tower, _cylinder(1.1, 1.1, 1.4, 40, false), Vector3(0.0, 1.4, 0.0))
	_mesh(tower, _cylinder(1.2, 1.2, 0.3), _glossy(LAB_ORANGE), Vector3(0.0, 2.25, 0.0))
	_mesh(tower, _cylinder(0.95, 1.05, 1.7), _satin(TURQUOISE), Vector3(0.0, 3.25, 0.0))
	for angle_degrees in [20.0, 70.0, 120.0]:
		var direction := Vector3(cos(deg_to_rad(angle_degrees)), 0.0, sin(deg_to_rad(angle_degrees)))
		var porthole := _group(tower, "Porthole", Vector3(0.0, 3.3, 0.0) + direction * 1.0)
		porthole.basis = Basis(Quaternion(Vector3.UP, direction))
		_mesh(porthole, _cylinder(0.2, 0.2, 0.06, 24), _emissive(Color(0.7, 0.92, 1.0), 1.6), Vector3.ZERO)
		_mesh(porthole, _ring(0.22, 0.07), _satin(LAB_OCHRE), Vector3(0.0, 0.02, 0.0))
	_mesh(tower, _cylinder(1.1, 1.1, 0.25), _satin(LAB_OCHRE), Vector3(0.0, 4.225, 0.0))
	_mesh(tower, _cylinder(0.45, 0.04, 0.55, 24), _emissive(Color(0.86, 0.94, 1.0), 3.5), Vector3(0.0, 5.28, 0.0))
	_mesh(tower, _cylinder(0.04, 0.45, 0.55, 24), _emissive(Color(0.86, 0.94, 1.0), 3.5), Vector3(0.0, 4.72, 0.0))
	for index in 4:
		var angle := TAU * index / 4.0 + PI / 4.0
		_mesh(tower, _cylinder(0.035, 0.035, 1.3, 8), _glossy(METAL_GREY, 0.6), Vector3(cos(angle) * 0.62, 5.0, sin(angle) * 0.62))
	_glass_mesh(tower, _cylinder(0.8, 0.8, 1.3, 40, false), Vector3(0.0, 5.0, 0.0))
	_mesh(tower, _cylinder(0.9, 0.9, 0.22), _glossy(LAB_ORANGE), Vector3(0.0, 5.76, 0.0))
	_mesh(tower, _cylinder(0.35, 0.85, 0.7), _satin(TURQUOISE), Vector3(0.0, 6.22, 0.0))
	_mesh(tower, _sphere(0.26), _glossy(LAB_ORANGE), Vector3(0.0, 6.65, 0.0))
	_mesh(tower, _cylinder(0.035, 0.035, 0.7, 8), _glossy(METAL_GREY, 0.6), Vector3(0.0, 7.1, 0.0))
	_mesh(tower, _sphere(0.09), _emissive(Color(1.0, 0.7, 0.3), 5.0), Vector3(0.0, 7.48, 0.0))
	_light(tower, Vector3(0.0, 1.1, 0.0), Color(1.0, 0.45, 0.15), 2.8, 4.5, true)
	_light(tower, Vector3(0.0, 5.0, 0.0), Color(0.7, 0.85, 1.0), 1.6, 3.0, false)
	_exclude(Vector2(3.8, -1.8), 1.8)


func _build_greenhouse() -> void:
	var greenhouse := _group(self, "Greenhouse", Vector3(5.4, 0.12, 3.4))
	greenhouse.rotation_degrees.y = -20.0
	_mesh(greenhouse, _box(Vector3(2.8, 0.3, 2.0)), _matte(WALL_LIGHT), Vector3(0.0, 0.15, 0.0))
	var frame := _satin(FRAME_CREAM)
	for x in [-1.3, 0.0, 1.3]:
		for z in [-0.9, 0.9]:
			_mesh(greenhouse, _box(Vector3(0.06, 1.3, 0.06)), frame, Vector3(x, 0.95, z))
	for z in [-0.9, 0.9]:
		_mesh(greenhouse, _box(Vector3(2.66, 0.06, 0.06)), frame, Vector3(0.0, 1.6, z))
	for x in [-1.3, 1.3]:
		_mesh(greenhouse, _box(Vector3(0.06, 0.06, 1.86)), frame, Vector3(x, 1.6, 0.0))
	_mesh(greenhouse, _box(Vector3(2.66, 0.06, 0.06)), frame, Vector3(0.0, 2.3, 0.0))
	for index in 10:
		var color := GREENHOUSE_PLANTS[index % GREENHOUSE_PLANTS.size()]
		var size := rng.randf_range(0.25, 0.45)
		var spot := Vector3(rng.randf_range(-1.0, 1.0), 0.3 + size * 0.4, rng.randf_range(-0.6, 0.6))
		_mesh(greenhouse, unit_sphere, _satin(color), spot, Vector3.ZERO, Vector3(size, size * 1.3, size))
	for index in 5:
		var leaf_base := Vector3(rng.randf_range(-1.0, 1.0), 0.3, rng.randf_range(-0.6, 0.6))
		_mesh(greenhouse, _capsule(0.05, 0.8), _satin(GREENHOUSE_PLANTS[0]), leaf_base + Vector3(0.0, 0.4, 0.0), Vector3(rng.randf_range(-20.0, 20.0), 0.0, rng.randf_range(-20.0, 20.0)))
	_glass_mesh(greenhouse, _box(Vector3(2.6, 1.3, 1.8)), Vector3(0.0, 0.95, 0.0))
	var roof := PrismMesh.new()
	roof.size = Vector3(1.8, 0.7, 2.6)
	_glass_mesh(greenhouse, roof, Vector3(0.0, 1.95, 0.0), Vector3(0.0, 90.0, 0.0))
	_exclude(Vector2(5.4, 3.4), 2.0)


func _build_coil_flask() -> void:
	var origin := Vector3(8.4, 0.05, -0.4)
	var flask := _group(self, "CoilFlask", origin)
	_mesh(flask, _cylinder(0.7, 0.95, 0.4), _satin(LAB_OCHRE), Vector3(0.0, 0.2, 0.0))
	_mesh(flask, _ring(0.82, 0.12), _glossy(LAB_ORANGE), Vector3(0.0, 0.4, 0.0))
	var liquid := _liquid(Color(0.82, 0.3, 0.72), Color(1.0, 0.7, 0.85), 0.85, 0.8, 0.02)
	_mesh(flask, _sphere(1.2, true), liquid, Vector3(0.0, 1.34, 0.0), Vector3(180.0, 0.0, 0.0), Vector3(1.0, 0.7, 1.0))
	_mesh(flask, _cylinder(1.18, 1.18, 0.01), liquid, Vector3(0.0, 1.34, 0.0))
	_glass_mesh(flask, _sphere(1.3), Vector3(0.0, 1.7, 0.0))
	_glass_mesh(flask, _cylinder(0.3, 0.3, 1.0, 24, false), Vector3(0.0, 3.4, 0.0))
	_mesh(flask, _cylinder(0.36, 0.36, 0.18), _satin(LAB_OCHRE), Vector3(0.0, 3.95, 0.0))
	var coil_points := PackedVector3Array([origin + Vector3(0.0, 3.7, 0.0), origin + Vector3(0.0, 2.9, 0.0)])
	var turns := 5.0
	var steps := 60
	for step in steps + 1:
		var progress := float(step) / steps
		var angle := progress * TAU * turns
		coil_points.append(origin + Vector3(cos(angle) * 0.55, 2.55 - progress * 1.5, sin(angle) * 0.55))
	var coil_path := _path(coil_points)
	var coil := _extrude_along(coil_path, _circle_profile(0.045, 8), _emissive(Color(1.0, 0.72, 0.2), 4.5))
	coil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_light(flask, Vector3(0.0, 1.8, 0.0), Color(1.0, 0.75, 0.3), 2.2, 4.5, true)
	_exclude(Vector2(origin.x, origin.z), 1.6)


func _build_pipes() -> void:
	_pipe(PackedVector3Array([Vector3(3.1, 3.5, -2.3), Vector3(1.6, 4.4, -3.0), Vector3(-0.3, 3.75, -3.4)]), Color(0.6, 0.45, 1.0))
	_pipe(PackedVector3Array([Vector3(-2.1, 2.7, -3.3), Vector3(-3.6, 3.7, -2.6), Vector3(-4.85, 3.0, -1.6)]), Color(0.75, 0.35, 1.0))
	_pipe(PackedVector3Array([Vector3(8.4, 3.65, -0.4), Vector3(6.6, 4.7, -1.2), Vector3(4.65, 4.75, -1.8)]), Color(1.0, 0.7, 0.3))
	_pipe(PackedVector3Array([Vector3(4.7, 0.55, -0.9), Vector3(5.6, 0.75, 0.9), Vector3(5.3, 0.6, 2.4)]), Color(0.45, 0.85, 1.0))


func _pipe(points: PackedVector3Array, filament_color: Color) -> void:
	var path := _path(points)
	var tube := _extrude_along(path, _circle_profile(0.13, 14), _glass())
	tube.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var filament := _extrude_along(path, _circle_profile(0.045, 8), _emissive(filament_color, 2.5))
	filament.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var curve := path.curve
	var length := curve.get_baked_length()
	var joint_material := _glossy(METAL_GREY, 0.6)
	for offset in [0.05, length - 0.05]:
		var joint := _group(path, "Joint", curve.sample_baked(offset))
		joint.basis = Basis(Quaternion(Vector3.UP, _tangent(curve, offset)))
		_mesh(joint, _cylinder(0.19, 0.19, 0.24, 20), joint_material, Vector3.ZERO)
	var ring_offset := 0.9
	while ring_offset < length - 0.6:
		var ring_holder := _group(path, "Clamp", curve.sample_baked(ring_offset))
		ring_holder.basis = Basis(Quaternion(Vector3.UP, _tangent(curve, ring_offset)))
		_mesh(ring_holder, _ring(0.14, 0.05), _satin(LAB_OCHRE), Vector3.ZERO)
		ring_offset += 0.9


func _build_conveyor() -> void:
	var path := _path(PackedVector3Array([Vector3(-1.2, 2.0, -0.8), Vector3(-3.3, 1.75, 0.9), Vector3(-2.7, 1.4, 3.3), Vector3(-0.2, 1.05, 4.6), Vector3(2.0, 0.8, 3.6), Vector3(2.6, 0.7, 2.0)]))
	path.name = "Conveyor"
	_extrude_along(path, _rectangle_profile(-0.62, 0.62, -0.22, 0.0), _matte(TRACK_UNDERSIDE, 0.7))
	_extrude_along(path, _rectangle_profile(-0.5, 0.5, 0.0, 0.04), _satin(TRACK_BLUE))
	_extrude_along(path, _rectangle_profile(-0.64, -0.5, -0.06, 0.14), _glossy(RAIL_YELLOW))
	_extrude_along(path, _rectangle_profile(0.5, 0.64, -0.06, 0.14), _glossy(RAIL_YELLOW))
	var curve := path.curve
	var length := curve.get_baked_length()
	for ratio in [0.15, 0.35, 0.55, 0.75, 0.9]:
		var top := curve.sample_baked(length * ratio)
		_support(top - Vector3(0.0, 0.22, 0.0), _satin(LAB_OCHRE))
	var sample_offset := 0.0
	while sample_offset < length:
		var sample := curve.sample_baked(sample_offset)
		_exclude(Vector2(sample.x, sample.z), 0.8)
		sample_offset += 0.7
	for offset in [0.35, length - 0.35]:
		var housing := _group(self, "ConveyorHousing", curve.sample_baked(offset) + Vector3(0.0, 0.3, 0.0))
		housing.basis = Basis.looking_at(_tangent(curve, offset) * Vector3(1.0, 0.0, 1.0), Vector3.UP)
		_mesh(housing, _box(Vector3(1.6, 1.0, 1.0)), _satin(TURQUOISE), Vector3.ZERO)
		_mesh(housing, _box(Vector3(1.7, 0.16, 1.1)), _glossy(LAB_ORANGE), Vector3(0.0, 0.55, 0.0))
		_mesh(housing, _box(Vector3(1.1, 0.5, 1.02)), _emissive(Color(0.25, 0.2, 0.35), 0.3), Vector3(0.0, -0.18, 0.0))
	var vial_count := 8
	for index in vial_count:
		var follower := PathFollow3D.new()
		follower.rotation_mode = PathFollow3D.ROTATION_ORIENTED
		follower.loop = true
		path.add_child(follower)
		follower.progress_ratio = float(index) / vial_count
		_vial(follower, Vector3(0.0, 0.04, 0.0), 1.0, Vector3.ZERO)
		vial_followers.append(follower)


func _build_slide() -> void:
	var path := _path(PackedVector3Array([Vector3(1.0, 2.6, -3.0), Vector3(1.6, 2.05, -1.7), Vector3(1.1, 1.4, -0.4), Vector3(0.3, 0.8, 0.5), Vector3(-0.6, 0.5, 0.9)]))
	path.name = "Slide"
	var profile := PackedVector2Array()
	var steps := 12
	for step in steps + 1:
		var angle := PI + PI * step / steps
		profile.append(Vector2(cos(angle), sin(angle)) * 0.42)
	for step in range(steps, -1, -1):
		var angle := PI + PI * step / steps
		profile.append(Vector2(cos(angle), sin(angle)) * 0.34)
	_extrude_along(path, profile, _glossy(SLIDE_ORANGE))
	var curve := path.curve
	var length := curve.get_baked_length()
	for ratio in [0.35, 0.7]:
		_support(curve.sample_baked(length * ratio) - Vector3(0.0, 0.42, 0.0), _satin(LAB_OCHRE))
	var sample_offset := 0.0
	while sample_offset < length:
		var sample := curve.sample_baked(sample_offset)
		_exclude(Vector2(sample.x, sample.z), 0.6)
		sample_offset += 0.7


func _support(top: Vector3, material: Material) -> void:
	var ground := _surface_height(top.x, top.z)
	var height := top.y - ground
	if height < 0.1:
		return
	_mesh(self, _cylinder(0.08, 0.08, height, 12), material, Vector3(top.x, ground + height * 0.5, top.z))
	_mesh(self, _cylinder(0.2, 0.24, 0.1, 16), material, Vector3(top.x, ground + 0.05, top.z))


func _build_crystals() -> void:
	_crystal_cluster(self, _ground_point(-8.6, 2.4), 7, 1.6, Vector3.UP)
	_crystal_cluster(self, _ground_point(7.0, -5.6), 6, 1.3, Vector3.UP)
	_crystal_cluster(self, _ground_point(4.6, -6.8), 4, 1.0, Vector3.UP)
	_crystal_cluster(self, _ground_point(9.6, 3.6), 5, 0.9, Vector3.UP)
	_crystal_cluster(self, _ground_point(-5.0, -6.0), 7, 1.5, Vector3.UP)
	_crystal_cluster(self, _ground_point(-7.4, -1.2), 3, 0.8, Vector3.UP)
	for angle_degrees in [35.0, 70.0, 105.0, 150.0]:
		var angle := deg_to_rad(angle_degrees)
		var height := -rng.randf_range(2.5, 4.5)
		var fraction := 1.0 - pow(-height / MAIN_ISLAND_DEPTH, 1.8)
		var outward := Vector3(cos(angle), 0.0, sin(angle))
		var anchor := outward * MAIN_ISLAND_RADIUS * fraction * 0.88 + Vector3(0.0, height, 0.0)
		_crystal_cluster(self, anchor, 5, 1.2, (outward * 0.7 + Vector3.DOWN).normalized())
	for point in [Vector2(-8.6, 2.4), Vector2(7.0, -5.6), Vector2(4.6, -6.8), Vector2(9.6, 3.6), Vector2(-5.0, -6.0), Vector2(-7.4, -1.2)]:
		_exclude(point, 1.2)


func _crystal_cluster(parent: Node3D, location: Vector3, count: int, size: float, growth_direction: Vector3) -> void:
	var cluster := _group(parent, "CrystalCluster", location)
	if growth_direction.dot(Vector3.UP) < -0.99:
		cluster.rotation_degrees.x = 180.0
	else:
		cluster.basis = Basis(Quaternion(Vector3.UP, growth_direction))
	for index in count:
		var height := rng.randf_range(0.6, 1.6) * size * (1.4 if index == 0 else 1.0)
		var radius := rng.randf_range(0.12, 0.22) * size
		var crystal := _group(cluster, "Crystal", Vector3(rng.randf_range(-0.3, 0.3), 0.0, rng.randf_range(-0.3, 0.3)) * size)
		crystal.rotation_degrees = Vector3(rng.randf_range(-35.0, 35.0), rng.randf_range(0.0, 360.0), rng.randf_range(-35.0, 35.0))
		if index == 0:
			crystal.rotation_degrees.x *= 0.3
			crystal.rotation_degrees.z *= 0.3
		var material := _crystal(rng.randf())
		var body := _mesh(crystal, _cylinder(radius, radius * 1.1, height, 6), material, Vector3(0.0, height * 0.5 - 0.1, 0.0))
		var tip := _mesh(crystal, _cylinder(0.0, radius, radius * 2.2, 6), material, Vector3(0.0, height + radius * 1.1 - 0.1, 0.0))
		body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		tip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _build_foreground_reef() -> void:
	for angle_degrees in [62.0, 84.0, 97.0, 112.0, 128.0]:
		var spot := _rim_point(angle_degrees, rng.randf_range(0.86, 0.93))
		_coral(spot, rng.randf_range(0.8, 1.2))
		_exclude(Vector2(spot.x, spot.z), 0.9)
	for angle_degrees in [74.0, 104.0, 120.0]:
		var spot := _rim_point(angle_degrees, rng.randf_range(0.84, 0.9))
		_teal_tubes(spot)
		_exclude(Vector2(spot.x, spot.z), 0.8)
	for angle_degrees in [50.0, 56.0]:
		var spot := _rim_point(angle_degrees, rng.randf_range(0.86, 0.9))
		_pink_tubes(spot)
		_exclude(Vector2(spot.x, spot.z), 0.7)


func _rim_point(angle_degrees: float, fraction: float) -> Vector3:
	var angle := deg_to_rad(angle_degrees)
	var distance := MAIN_ISLAND_RADIUS * fraction * _outline_scale(angle, MAIN_ISLAND_SALT)
	return _ground_point(cos(angle) * distance, sin(angle) * distance)


func _coral(location: Vector3, size: float) -> void:
	var coral := _group(self, "Coral", location)
	coral.rotation.y = rng.randf() * TAU
	coral.scale = Vector3.ONE * size
	_coral_branch(coral, 0, 3, 0.7, 0.13)


func _coral_branch(parent: Node3D, level: int, max_level: int, length: float, thickness: float) -> void:
	var color := CORAL_BASE.lerp(CORAL_TIP, float(level) / max_level)
	_mesh(parent, _capsule(thickness, length), _waxy(color), Vector3(0.0, length * 0.5 - thickness, 0.0))
	if level == max_level:
		_mesh(parent, unit_sphere, _waxy(CORAL_TIP.lightened(0.1)), Vector3(0.0, length - thickness, 0.0), Vector3.ZERO, Vector3.ONE * thickness * 2.6)
		return
	var branch_count := rng.randi_range(2, 3)
	for index in branch_count:
		var branch := _group(parent, "Branch", Vector3(0.0, length - thickness * 1.5, 0.0))
		branch.rotation_degrees = Vector3(rng.randf_range(20.0, 42.0), 360.0 * index / branch_count + rng.randf_range(-25.0, 25.0), 0.0)
		_coral_branch(branch, level + 1, max_level, length * rng.randf_range(0.7, 0.85), thickness * 0.78)


func _teal_tubes(location: Vector3) -> void:
	var cluster := _group(self, "TealTubes", location)
	for index in rng.randi_range(3, 5):
		var height := rng.randf_range(0.4, 1.1)
		var radius := rng.randf_range(0.11, 0.18)
		var color := WATER_GREEN.lerp(TEAL_TUBE, rng.randf())
		var tube := _group(cluster, "Tube", Vector3(rng.randf_range(-0.35, 0.35), 0.0, rng.randf_range(-0.35, 0.35)))
		tube.rotation_degrees = Vector3(rng.randf_range(-12.0, 12.0), 0.0, rng.randf_range(-12.0, 12.0))
		_mesh(tube, _cylinder(radius * 1.15, radius, height, 16), _waxy(color), Vector3(0.0, height * 0.5, 0.0))
		_mesh(tube, _ring(radius * 1.12, radius * 0.35), _waxy(color.lightened(0.25)), Vector3(0.0, height, 0.0))
		_mesh(tube, _cylinder(radius * 0.95, radius * 0.95, 0.02, 16), _matte(TEAL_TUBE.darkened(0.55)), Vector3(0.0, height + 0.005, 0.0))


func _pink_tubes(location: Vector3) -> void:
	var cluster := _group(self, "PinkTubes", location)
	for index in 12:
		var height := rng.randf_range(0.15, 0.45)
		var radius := rng.randf_range(0.035, 0.06)
		var color := TUBE_PINKS[rng.randi_range(0, TUBE_PINKS.size() - 1)]
		var tube := _group(cluster, "Tube", Vector3(rng.randf_range(-0.4, 0.4), 0.0, rng.randf_range(-0.4, 0.4)))
		tube.rotation_degrees = Vector3(rng.randf_range(-25.0, 25.0), 0.0, rng.randf_range(-25.0, 25.0))
		_mesh(tube, _cylinder(radius, radius * 1.2, height, 10), _waxy(color), Vector3(0.0, height * 0.5, 0.0))
		_mesh(tube, unit_sphere, _waxy(color.lightened(0.3)), Vector3(0.0, height, 0.0), Vector3.ZERO, Vector3.ONE * radius * 2.6)


func _build_ground_vials() -> void:
	for anchor in [Vector2(3.2, 1.2), Vector2(1.2, 6.2), Vector2(6.6, 6.2), Vector2(-3.8, 5.6), Vector2(6.6, -3.4)]:
		for index in rng.randi_range(2, 3):
			var spot := _free_spot(anchor, 1.4, 0.2)
			if not spot.is_finite():
				continue
			var lying := rng.randf() < 0.3
			var rotation_value := Vector3(0.0, rng.randf_range(0.0, 360.0), 90.0 if lying else 0.0)
			var lift := 0.12 if lying else 0.0
			_vial(self, spot + Vector3(0.0, lift, 0.0), 1.3, rotation_value)
			_exclude(Vector2(spot.x, spot.z), 0.3)


func _vial(parent: Node3D, location: Vector3, size: float, rotation_value: Vector3) -> void:
	var vial := _group(parent, "Vial", location)
	vial.rotation_degrees = rotation_value
	vial.scale = Vector3.ONE * size
	var liquid_color := VIAL_LIQUIDS[rng.randi_range(0, VIAL_LIQUIDS.size() - 1)]
	_mesh(vial, _cylinder(0.075, 0.075, 0.17, 16), _liquid(liquid_color, liquid_color.lightened(0.5), 0.85, 0.5), Vector3(0.0, 0.095, 0.0))
	_glass_mesh(vial, _cylinder(0.09, 0.09, 0.3, 20), Vector3(0.0, 0.15, 0.0))
	_glass_mesh(vial, _cylinder(0.045, 0.06, 0.08, 16, false), Vector3(0.0, 0.34, 0.0))
	_mesh(vial, _cylinder(0.055, 0.05, 0.07, 12), _matte(CORK_COLORS[rng.randi_range(0, CORK_COLORS.size() - 1)], 0.95), Vector3(0.0, 0.4, 0.0))


func _build_vegetation() -> void:
	for index in 55:
		var spot := _free_spot(Vector2.ZERO, MAIN_ISLAND_RADIUS * 0.86, 0.25)
		if spot.is_finite():
			_flower(self, spot, rng.randf_range(0.9, 1.4))
			_exclude(Vector2(spot.x, spot.z), 0.2)
	for terrace in terraces:
		var center: Vector2 = terrace["center"]
		var radius: float = terrace["radius"]
		for index in int(radius * 3.0):
			var spot := _free_spot(center, radius * 0.85, 0.25)
			if spot.is_finite():
				_flower(self, spot, rng.randf_range(0.9, 1.3))
				_exclude(Vector2(spot.x, spot.z), 0.2)
	for index in 16:
		var angle_degrees := rng.randf_range(185.0, 355.0)
		var spot := _rim_point(angle_degrees, rng.randf_range(0.8, 0.92))
		if _is_free(Vector2(spot.x, spot.z), 0.4):
			_bush(self, spot, rng.randf_range(1.0, 1.7))
			_exclude(Vector2(spot.x, spot.z), 0.7)
	for index in 10:
		var spot := _free_spot(Vector2.ZERO, MAIN_ISLAND_RADIUS * 0.82, 0.4)
		if spot.is_finite():
			_leaf_fan(self, spot, rng.randf_range(0.8, 1.3))
			_exclude(Vector2(spot.x, spot.z), 0.5)


func _flower(parent: Node3D, location: Vector3, size: float) -> void:
	var flower := _group(parent, "Flower", location)
	flower.rotation.y = rng.randf() * TAU
	var stem_height := rng.randf_range(0.25, 0.6) * size
	var leaf_color := FOLIAGE_COLORS[rng.randi_range(0, 2)]
	_mesh(flower, _cylinder(0.022 * size, 0.03 * size, stem_height, 8), _satin(leaf_color), Vector3(0.0, stem_height * 0.5, 0.0))
	_mesh(flower, unit_sphere, _satin(leaf_color), Vector3(0.08 * size, stem_height * 0.35, 0.0), Vector3(0.0, 0.0, 30.0), Vector3(0.22, 0.05, 0.1) * size)
	var head := _group(flower, "Head", Vector3(0.0, stem_height, 0.0))
	head.rotation_degrees = Vector3(rng.randf_range(-20.0, 20.0), 0.0, rng.randf_range(-20.0, 20.0))
	var petal_material := _satin(PETAL_COLORS[rng.randi_range(0, PETAL_COLORS.size() - 1)])
	if rng.randf() < 0.3:
		_mesh(head, unit_sphere, petal_material, Vector3(0.0, 0.1 * size, 0.0), Vector3.ZERO, Vector3(0.17, 0.24, 0.17) * size)
		return
	var petal_count := rng.randi_range(5, 7)
	for index in petal_count:
		var pivot := _group(head, "Petal", Vector3.ZERO)
		pivot.rotation.y = TAU * index / petal_count
		_mesh(pivot, unit_sphere, petal_material, Vector3(0.11 * size, 0.02 * size, 0.0), Vector3(0.0, 0.0, 18.0), Vector3(0.2, 0.05, 0.11) * size)
	_mesh(head, unit_sphere, _glossy(HEART_COLORS[rng.randi_range(0, HEART_COLORS.size() - 1)]), Vector3(0.0, 0.04 * size, 0.0), Vector3.ZERO, Vector3.ONE * 0.1 * size)


func _bush(parent: Node3D, location: Vector3, size: float) -> void:
	var bush := _group(parent, "Bush", location)
	var base_color := FOLIAGE_COLORS[rng.randi_range(1, FOLIAGE_COLORS.size() - 1)]
	for index in rng.randi_range(3, 5):
		var radius := rng.randf_range(0.3, 0.55) * size
		var color := base_color.lerp(Color.WHITE, rng.randf_range(0.0, 0.12))
		_mesh(bush, unit_sphere, _velvet(color), Vector3(rng.randf_range(-0.4, 0.4) * size, radius * 0.75, rng.randf_range(-0.4, 0.4) * size), Vector3.ZERO, Vector3.ONE * radius * 2.0)


func _leaf_fan(parent: Node3D, location: Vector3, size: float) -> void:
	var plant := _group(parent, "LeafFan", location)
	var leaf_count := rng.randi_range(5, 7)
	for index in leaf_count:
		var leaf_color := FOLIAGE_COLORS[rng.randi_range(0, FOLIAGE_COLORS.size() - 1)]
		var pivot := _group(plant, "Leaf", Vector3.ZERO)
		pivot.rotation_degrees = Vector3(rng.randf_range(18.0, 40.0), 360.0 * index / leaf_count, 0.0)
		var length := rng.randf_range(0.5, 0.9) * size
		_mesh(pivot, unit_sphere, _satin(leaf_color), Vector3(0.0, length * 0.5, 0.0), Vector3.ZERO, Vector3(0.16 * size, length, 0.05 * size))
	if rng.randf() < 0.6:
		var bloom_color := PETAL_COLORS[rng.randi_range(0, PETAL_COLORS.size() - 1)]
		_mesh(plant, _cylinder(0.025, 0.03, 0.9 * size, 8), _satin(FOLIAGE_COLORS[1]), Vector3(0.0, 0.45 * size, 0.0))
		_mesh(plant, unit_sphere, _satin(bloom_color), Vector3(0.0, 0.95 * size, 0.0), Vector3.ZERO, Vector3.ONE * 0.24 * size)


func _build_islets() -> void:
	_islet(Vector3(-13.0, 3.5, -6.0), 2.6, 3.6, 0.0)
	_islet(Vector3(14.0, 5.5, -9.0), 3.0, 4.0, 1.7)
	_islet(Vector3(-9.0, -5.5, 3.0), 2.0, 2.8, 3.1)
	_islet(Vector3(11.0, -4.0, 4.0), 1.6, 2.2, 4.4)
	_islet(Vector3(4.0, 9.0, -14.0), 1.8, 2.4, 5.2)


func _islet(location: Vector3, radius: float, depth: float, phase: float) -> void:
	var salt := 40.0 + phase * 13.0
	var islet := _group(self, "Islet", location)
	islet.set_meta("phase", phase)
	_floating_rock(islet, radius, depth, salt)
	_crystal_cluster(islet, _islet_point(radius, salt, 0.35), rng.randi_range(3, 5), radius * 0.45, Vector3.UP)
	_bush(islet, _islet_point(radius, salt, 0.7), radius * 0.5)
	for index in rng.randi_range(3, 5):
		_flower(islet, _islet_point(radius, salt, 0.75), 1.0)
	_crystal_cluster(islet, Vector3(0.0, -depth * 0.9, 0.0), 3, radius * 0.35, Vector3.DOWN)
	bobbing_islets.append(islet)
	islet_rest_heights.append(location.y)


func _islet_point(radius: float, salt: float, max_fraction: float) -> Vector3:
	var angle := rng.randf() * TAU
	var fraction := sqrt(rng.randf()) * max_fraction
	var distance := radius * _outline_scale(angle, salt) * fraction
	return Vector3(cos(angle) * distance, _cap_height(fraction), sin(angle) * distance)


func _floating_rock(parent: Node3D, radius: float, depth: float, salt: float) -> void:
	_mesh(parent, _rock_mesh(radius, depth, 0.0, 1.8, 0.12, salt, _rock_gradient()), _rock_material(), Vector3.ZERO)
	_mesh(parent, _grass_cap_mesh(radius, salt, 0.32), _grass_material(), Vector3.ZERO)


func _rock_mesh(radius: float, depth: float, bottom_ratio: float, taper_power: float, lumpiness: float, salt: float, gradient: Gradient) -> ArrayMesh:
	var segments := 30
	var rings := 10
	var ring_points: Array[PackedVector3Array] = []
	for ring in rings + 1:
		var progress := float(ring) / rings
		var ring_radius := radius * lerpf(1.0, bottom_ratio, pow(progress, taper_power))
		var height := -depth * progress
		var points := PackedVector3Array()
		for segment in segments:
			var angle := TAU * segment / segments
			var direction := Vector3(cos(angle), 0.0, sin(angle))
			var lump := 0.0
			if ring > 0:
				lump = lumpiness * noise.get_noise_3d(direction.x * 30.0 + salt, height * 3.0, direction.z * 30.0 - salt)
			var point := direction * ring_radius * _outline_scale(angle, salt) * (1.0 + lump)
			point.y = height
			if ring > 0 and ring < rings:
				point.y += rng.randf_range(-0.3, 0.3) * depth / rings
			points.append(point)
		ring_points.append(points)
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_smooth_group(-1)
	for segment in segments:
		var next := (segment + 1) % segments
		_add_triangle(tool, Vector3.ZERO, ring_points[0][segment], ring_points[0][next], gradient.sample(0.0))
	for ring in rings:
		var shade := float(ring) / rings
		for segment in segments:
			var next := (segment + 1) % segments
			var top_current := ring_points[ring][segment]
			var top_next := ring_points[ring][next]
			var bottom_current := ring_points[ring + 1][segment]
			var bottom_next := ring_points[ring + 1][next]
			_add_triangle(tool, top_next, top_current, bottom_current, _facet_color(gradient, shade))
			_add_triangle(tool, top_next, bottom_current, bottom_next, _facet_color(gradient, shade + 0.5 / rings))
	tool.generate_normals()
	return tool.commit()


func _grass_cap_mesh(radius: float, salt: float, skirt_drop: float) -> ArrayMesh:
	var fractions: Array[float] = [0.3, 0.6, 0.82, 0.94, 1.0, 1.035]
	var rings: Array[PackedVector3Array] = []
	var ring_colors: Array[PackedColorArray] = []
	for fraction in fractions:
		var points := PackedVector3Array()
		var colors := PackedColorArray()
		for segment in GRASS_SEGMENTS:
			var angle := TAU * segment / GRASS_SEGMENTS
			var direction := Vector3(cos(angle), 0.0, sin(angle))
			var point := direction * radius * _outline_scale(angle, salt) * fraction
			var is_skirt := fraction > 1.0
			if is_skirt:
				point.y = -skirt_drop * (0.75 + 0.5 * (noise.get_noise_2d(angle * 20.0 + salt, salt) * 0.5 + 0.5))
			else:
				point.y = _cap_height(fraction)
			points.append(point)
			colors.append(GRASS_SKIRT if is_skirt else _grass_color(point, salt))
		rings.append(points)
		ring_colors.append(colors)
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var center := Vector3(0.0, _cap_height(0.0), 0.0)
	var center_color := _grass_color(center, salt)
	for segment in GRASS_SEGMENTS:
		var next := (segment + 1) % GRASS_SEGMENTS
		_add_colored(tool, center, center_color)
		_add_colored(tool, rings[0][segment], ring_colors[0][segment])
		_add_colored(tool, rings[0][next], ring_colors[0][next])
	for ring in rings.size() - 1:
		for segment in GRASS_SEGMENTS:
			var next := (segment + 1) % GRASS_SEGMENTS
			_add_colored(tool, rings[ring][segment], ring_colors[ring][segment])
			_add_colored(tool, rings[ring + 1][segment], ring_colors[ring + 1][segment])
			_add_colored(tool, rings[ring + 1][next], ring_colors[ring + 1][next])
			_add_colored(tool, rings[ring][segment], ring_colors[ring][segment])
			_add_colored(tool, rings[ring + 1][next], ring_colors[ring + 1][next])
			_add_colored(tool, rings[ring][next], ring_colors[ring][next])
	tool.generate_normals()
	return tool.commit()


func _add_triangle(tool: SurfaceTool, first: Vector3, second: Vector3, third: Vector3, color: Color) -> void:
	tool.set_color(color)
	tool.add_vertex(first)
	tool.add_vertex(second)
	tool.add_vertex(third)


func _add_colored(tool: SurfaceTool, point: Vector3, color: Color) -> void:
	tool.set_color(color)
	tool.add_vertex(point)


func _facet_color(gradient: Gradient, shade: float) -> Color:
	var color := gradient.sample(clampf(shade + rng.randf_range(-0.07, 0.07), 0.0, 1.0))
	return color.darkened(rng.randf_range(0.0, 0.1))


func _grass_color(point: Vector3, salt: float) -> Color:
	var variation := noise.get_noise_2d(point.x * 6.0 + salt, point.z * 6.0 - salt) * 0.5 + 0.5
	return GRASS_APPLE.lerp(GRASS_LIGHT, variation)


func _rock_gradient() -> Gradient:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.12, 0.45, 0.78, 1.0])
	gradient.colors = PackedColorArray([SAND, OCHRE, WARM_BROWN, DARK_BROWN, GREY_VIOLET])
	return gradient


func _wall_gradient() -> Gradient:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 1.0])
	gradient.colors = PackedColorArray([WALL_LIGHT, WALL_SHADE])
	return gradient


func _outline_scale(angle: float, salt: float) -> float:
	return 1.0 + 0.08 * noise.get_noise_2d(cos(angle) * 14.0 + salt, sin(angle) * 14.0 - salt)


func _cap_height(fraction: float) -> float:
	return 0.02 + 0.2 * (1.0 - pow(clampf(fraction, 0.0, 1.0), 3.0))


func _surface_height(x: float, z: float) -> float:
	var location := Vector2(x, z)
	var main_fraction := location.length() / (MAIN_ISLAND_RADIUS * _outline_scale(atan2(z, x), MAIN_ISLAND_SALT))
	var height := _cap_height(main_fraction)
	for terrace in terraces:
		var center: Vector2 = terrace["center"]
		var radius: float = terrace["radius"]
		var top: float = terrace["top"]
		var salt: float = terrace["salt"]
		var offset := location - center
		var fraction := offset.length() / (radius * _outline_scale(atan2(offset.y, offset.x), salt))
		if fraction < 1.0:
			height = maxf(height, top + _cap_height(fraction))
	return height


func _ground_point(x: float, z: float) -> Vector3:
	return Vector3(x, _surface_height(x, z), z)


func _exclude(center: Vector2, radius: float) -> void:
	exclusions.append(Vector3(center.x, center.y, radius))


func _is_free(point: Vector2, margin: float) -> bool:
	for zone in exclusions:
		if Vector2(zone.x, zone.y).distance_to(point) < zone.z + margin:
			return false
	return true


func _free_spot(center: Vector2, radius: float, margin: float) -> Vector3:
	for attempt in 40:
		var angle := rng.randf() * TAU
		var candidate := center + Vector2(cos(angle), sin(angle)) * sqrt(rng.randf()) * radius
		if _is_free(candidate, margin):
			return _ground_point(candidate.x, candidate.y)
	return Vector3.INF


func _path(points: PackedVector3Array) -> Path3D:
	var curve := Curve3D.new()
	curve.bake_interval = 0.1
	for index in points.size():
		var previous := points[maxi(index - 1, 0)]
		var following := points[mini(index + 1, points.size() - 1)]
		var handle := (following - previous) * 0.25
		curve.add_point(points[index], -handle, handle)
	var path := Path3D.new()
	path.curve = curve
	add_child(path)
	return path


func _extrude_along(path: Path3D, profile: PackedVector2Array, material: Material) -> CSGPolygon3D:
	var extrusion := CSGPolygon3D.new()
	extrusion.polygon = profile
	extrusion.mode = CSGPolygon3D.MODE_PATH
	extrusion.path_interval_type = CSGPolygon3D.PATH_INTERVAL_DISTANCE
	extrusion.path_interval = 0.12
	extrusion.path_rotation = CSGPolygon3D.PATH_ROTATION_PATH_FOLLOW
	extrusion.smooth_faces = true
	extrusion.material = material
	path.add_child(extrusion)
	extrusion.path_node = extrusion.get_path_to(path)
	return extrusion


func _tangent(curve: Curve3D, offset: float) -> Vector3:
	var length := curve.get_baked_length()
	var before := curve.sample_baked(clampf(offset - 0.05, 0.0, length))
	var after := curve.sample_baked(clampf(offset + 0.05, 0.0, length))
	return (after - before).normalized()


func _circle_profile(radius: float, segments: int) -> PackedVector2Array:
	var profile := PackedVector2Array()
	for segment in segments:
		var angle := TAU * segment / segments
		profile.append(Vector2(cos(angle), sin(angle)) * radius)
	return profile


func _rectangle_profile(left: float, right: float, bottom: float, top: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(left, bottom), Vector2(left, top), Vector2(right, top), Vector2(right, bottom)])


func _group(parent: Node3D, group_name: String, location: Vector3) -> Node3D:
	var group := Node3D.new()
	group.name = group_name
	group.position = location
	parent.add_child(group)
	return group


func _mesh(parent: Node3D, mesh: Mesh, material: Material, location: Vector3, rotation_value: Vector3 = Vector3.ZERO, scale_value: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = location
	instance.rotation_degrees = rotation_value
	instance.scale = scale_value
	parent.add_child(instance)
	return instance


func _glass_mesh(parent: Node3D, mesh: Mesh, location: Vector3, rotation_value: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var instance := _mesh(parent, mesh, _glass(), location, rotation_value)
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return instance


func _light(parent: Node3D, location: Vector3, color: Color, energy: float, light_range: float, pulsing: bool) -> void:
	var light := OmniLight3D.new()
	light.position = location
	light.light_color = color
	light.light_energy = energy
	light.omni_range = light_range
	light.shadow_enabled = false
	parent.add_child(light)
	if pulsing:
		pulsing_lights.append(light)
		pulsing_base_energies.append(energy)


func _cylinder(top_radius: float, bottom_radius: float, height: float, segments: int = 32, capped: bool = true) -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top_radius
	mesh.bottom_radius = bottom_radius
	mesh.height = height
	mesh.radial_segments = segments
	mesh.rings = 1
	mesh.cap_top = capped
	mesh.cap_bottom = capped
	return mesh


func _sphere(radius: float, hemisphere: bool = false) -> SphereMesh:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius if hemisphere else radius * 2.0
	mesh.is_hemisphere = hemisphere
	mesh.radial_segments = 40
	mesh.rings = 20
	return mesh


func _ring(radius: float, thickness: float) -> TorusMesh:
	var mesh := TorusMesh.new()
	mesh.inner_radius = radius - thickness * 0.5
	mesh.outer_radius = radius + thickness * 0.5
	mesh.rings = 48
	mesh.ring_segments = 12
	return mesh


func _box(size: Vector3) -> BoxMesh:
	var mesh := BoxMesh.new()
	mesh.size = size
	return mesh


func _capsule(radius: float, height: float) -> CapsuleMesh:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = maxf(height, radius * 2.0)
	return mesh


func _cached_material(key: String, factory: Callable) -> Material:
	if not materials_by_key.has(key):
		materials_by_key[key] = factory.call()
	return materials_by_key[key]


func _rock_material() -> Material:
	return _cached_material("rock", func() -> Material: return FloatingLabMaterials.clay_vertex_colored())


func _grass_material() -> Material:
	return _cached_material("grass", func() -> Material: return FloatingLabMaterials.velvet_grass())


func _glass() -> Material:
	return _cached_material("glass", func() -> Material: return FloatingLabMaterials.glass(GLASS_TINT))


func _matte(color: Color, roughness: float = 0.9) -> Material:
	return _cached_material("matte%s%s" % [color.to_html(), roughness], func() -> Material: return FloatingLabMaterials.matte(color, roughness))


func _velvet(color: Color) -> Material:
	return _cached_material("velvet" + color.to_html(), func() -> Material: return FloatingLabMaterials.velvet(color))


func _satin(color: Color) -> Material:
	return _cached_material("satin" + color.to_html(), func() -> Material: return FloatingLabMaterials.satin(color))


func _glossy(color: Color, metallic: float = 0.0) -> Material:
	return _cached_material("glossy%s%s" % [color.to_html(), metallic], func() -> Material: return FloatingLabMaterials.glossy(color, metallic))


func _waxy(color: Color) -> Material:
	return _cached_material("waxy" + color.to_html(), func() -> Material: return FloatingLabMaterials.waxy(color))


func _emissive(color: Color, energy: float) -> Material:
	return _cached_material("emissive%s%s" % [color.to_html(), energy], func() -> Material: return FloatingLabMaterials.emissive(color, energy))


func _liquid(color: Color, highlight: Color, opacity: float, glow: float, wobble: float = 0.0) -> Material:
	return _cached_material("liquid%s%s%s%s%s" % [color.to_html(), highlight.to_html(), opacity, glow, wobble], func() -> Material: return FloatingLabMaterials.liquid(color, highlight, opacity, glow, wobble))


func _crystal(hue_shift: float) -> Material:
	return FloatingLabMaterials.crystal(hue_shift)
