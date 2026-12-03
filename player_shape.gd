extends RigidBody2D

@export var shape: PackedVector2Array
@export_range(0.0, 1.0) var max_floor_angle = 0.5
@export var color : Color
@export var dead_color : Color
@export var TTK : float = 3.0

var ShapeShower: Polygon2D
var ShapeGrower: CollisionPolygon2D
var timer_text: CanvasLayer
var bell_sound: AudioStreamPlayer2D
var is_on_floor: bool = false
var dying = false
var is_poly_oob = false

signal restart

func _ready():
	ShapeGrower = get_node("ShapeGrower")
	ShapeShower = get_node("ShapeShower")
	bell_sound = get_node("BellPlayer")
	timer_text = %Countdown
	ShapeGrower.polygon = shape
	ShapeShower.polygon = shape
	freeze = true
	dying = false
	
func set_poly_oob(b : bool):
	print(b)
	is_poly_oob = b
	
func start_new_shape(new_shape, new_name):
	dying = false
	visible = true
	freeze = true
	ShapeShower.color = color
	shape.clear()
	var centroid = calculate_centroid(new_shape)
	for i in new_shape.size():
		shape.append(new_shape[i] - centroid)
	global_position = centroid
	rotation = 0.0
	linear_velocity = Vector2.ZERO
	angular_velocity = 0.0
	ShapeGrower.polygon = shape
	ShapeShower.polygon = shape
	timer_text.start(new_name, TTK)
	freeze = false
	await get_tree().create_timer(TTK).timeout
	ShapeShower.color = dead_color
	dying = true
	bell_sound.play()
	await bell_sound.finished
	restart.emit()

@export var SPEED = 350.0
@export var JUMP_VELOCITY = 10000

func die():
	set_deferred("freeze", true)
	var body = StaticBody2D.new()
	body.global_transform = global_transform
	var poly = Polygon2D.new()
	poly.color = dead_color
	poly.polygon = shape
	poly.z_index = 999
	var poly_col = CollisionPolygon2D.new()
	poly_col.polygon = shape
	if !is_poly_oob:
		body.add_child(poly)
		body.add_child(poly_col)
		get_tree().get_current_scene().add_child.call_deferred(body)
	dying = false

func _integrate_forces(state: PhysicsDirectBodyState2D):
	is_on_floor = false
	var normal = Vector2.ZERO
	var best_dot = max_floor_angle
	for i in state.get_contact_count():
		var n := state.get_contact_local_normal(i)
		var d := n.dot(Vector2.UP)
		if d > best_dot:
			best_dot = d
			normal = n
	var direction = Input.get_axis("left", "right")
	is_on_floor = normal != Vector2.ZERO
	if is_on_floor:
		var tangent := Vector2(-normal.y, normal.x)
		var normal_speed := state.linear_velocity.dot(normal)
		if direction != 0.0:
			state.linear_velocity = tangent * direction * SPEED + normal * normal_speed
		if Input.is_action_just_pressed("jump"):
			state.apply_central_impulse(Vector2.UP * JUMP_VELOCITY)
	if get_contact_count() > 0 && dying || position.y > 1200 && dying:
		die()
	
func calculate_area(mesh_vertices: PackedVector2Array) -> float:
	var result := 0.0
	var num_vertices := mesh_vertices.size()
	
	for q in range(num_vertices):
		var p = (q - 1 + num_vertices) % num_vertices
		result += mesh_vertices[q].cross(mesh_vertices[p])
	
	mass = clamp(int(abs(result / 1000)), 10, 15)
	print(mass)
	return result * 0.5

func calculate_centroid(mesh_vertices: PackedVector2Array) -> Vector2:
	var centroid = Vector2()
	var area = calculate_area(mesh_vertices)
	var num_vertices = mesh_vertices.size()
	var factor = 0.0

	for q in range(num_vertices):
		var p = (q - 1 + num_vertices) % num_vertices
		factor = mesh_vertices[q].cross(mesh_vertices[p])
		centroid += (mesh_vertices[q] + mesh_vertices[p]) * factor

	centroid /= (6.0 * area)
	return centroid

func _on_oober_goober_body_entered(body):
	if body.is_in_group("Player"):
		is_poly_oob = true
		
func _on_oober_goober_body_exited(body):
	if body.is_in_group("Player"):
		is_poly_oob = false
