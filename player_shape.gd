extends RigidBody2D

@export var shape: PackedVector2Array

var ShapeShower: Polygon2D
var ShapeGrower: CollisionPolygon2D

func _ready():
	ShapeGrower = get_node("ShapeGrower")
	ShapeShower = get_node("ShapeShower")
	ShapeGrower.polygon = shape
	ShapeShower.polygon = shape

const SPEED = 7000.0
const JUMP_VELOCITY = -1600.0

func _physics_process(delta):
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		apply_central_force(Vector2(0.0, JUMP_VELOCITY))
	var direction = Input.get_axis("ui_left", "ui_right")
	if direction:
		add_constant_torque(direction * SPEED)

func is_on_floor():
	return true
