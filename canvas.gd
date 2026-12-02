extends CanvasLayer

var drawable_area : ColorRect
var player : RigidBody2D
var cursor : Sprite2D

var line_grabbed : bool = false
var first_point : bool = true
var ref_rect : Rect2
var mouse_pos : Vector2
var line : Line2D
var points : PackedVector2Array
var intersecting_line_index : int
var pause : bool = false

@export_range(0, 1000) var drawing_size_height = 100
@export_range(0, 1000) var drawing_size_width = 500
@export_range(0, 1000) var drawing_origin_x = 150
@export_range(0, 1000) var drawing_origin_y = 650

# Called when the node enters the scene tree for the first time.
func _ready():
	visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	cursor = get_node("Cursor")
	drawable_area = get_node("DrawableArea")
	line = get_node("Line2D")
	player = %Player_Shape
	drawable_area.size = Vector2(drawing_size_width, drawing_size_height)
	drawable_area.position = Vector2(drawing_origin_x, drawing_origin_y)
	ref_rect.size = drawable_area.size
	ref_rect.position = drawable_area.position
	intersecting_line_index = 0


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	mouse_pos = get_viewport().get_mouse_position()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	cursor.visible = false
	if ref_rect.has_point(mouse_pos) && visible == true:
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
		cursor.visible = true
		cursor.position = mouse_pos
		if !pause && Input.is_action_pressed("click") && mouse_pos.distance_to(line.get_point_position(line.get_point_count() - 2)) > 10.0:
			handle_click()
		if !first_point:
			line.set_point_position(line.get_point_count() - 1, check_intersections(mouse_pos))

func reset():
	first_point = true
	line_grabbed = false
	line.clear_points()
	points.clear()
	line.add_point(Vector2.ZERO)
	line.add_point(Vector2.ZERO)
	intersecting_line_index = 0
	
func reboot():
	pause = false
	visible = true

func handle_click():
	if first_point:
		first_point = false
		line.set_point_position(0, mouse_pos)
		line.set_point_position(1, mouse_pos)
	else:
		var valid_pos = check_intersections(mouse_pos)
		if valid_pos != mouse_pos:
			line.set_point_position(0, valid_pos)
			build_new_polygon()
			print(points)
			player.new_shape(points)
			visible = false
			pause = true
			reset()
		else:
			line.add_point(valid_pos)
		
func check_intersections(target: Vector2) -> Vector2:
	var count = line.get_point_count()
	if count < 3:
		return target
	var start = line.get_point_position(count - 2)
	var closest_hit = null
	var closest_dist = INF
	for i in range(count - 3):
		var a = line.get_point_position(i)
		var b = line.get_point_position(i + 1)
		var hit = Geometry2D.segment_intersects_segment(start, target, a, b)
		if hit != null:
			var dist = start.distance_to(hit)
			if dist < closest_dist:
				closest_dist = dist
				closest_hit = hit
				intersecting_line_index = i + 1
	if closest_hit != null:
		return closest_hit
	return target
	
func build_new_polygon():
	for i in range(intersecting_line_index, line.get_point_count()):
		points.append(line.points[i])


func _on_player_shape_restart():
	reboot()
