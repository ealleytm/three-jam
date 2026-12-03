extends CanvasLayer

var drawable_area : ColorRect
var player : RigidBody2D
var cursor : Polygon2D
var input : LineEdit
var drawing_overlap_check : CollisionShape2D

var line_grabbed : bool = false
var first_point : bool = true
var mouse_pos : Vector2
var line : Line2D
var points : PackedVector2Array
var intersecting_line_index : int
var accepting_input : bool = true
var text_edited : bool = false
var mouse_present : bool = false
var shape_name

signal shape_named

@export_range(0, 1000) var drawing_size_height = 100
@export_range(0, 1000) var drawing_size_width = 500
@export_range(0, 1000) var drawing_origin_x = 150
@export_range(0, 1000) var drawing_origin_y = 650
@export var drawing_rotation = 0.0
@export var bg_color : Color
@export var canvas_color : Color
@export var ink_color: Color

# Called when the node enters the scene tree for the first time.
func _ready():
	visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	cursor = get_node("Cursor")
	drawable_area = get_node("DrawableArea")
	drawing_overlap_check = get_node("DrawableArea/Area2D/CollisionShape2D")
	drawable_area.size = Vector2(drawing_size_width, drawing_size_height)
	drawable_area.position = Vector2(drawing_origin_x, drawing_origin_y)
	drawable_area.rotation_degrees = drawing_rotation
	get_node("Frame").color = bg_color
	cursor.color = ink_color
	drawing_overlap_check.shape.size = drawable_area.size
	drawing_overlap_check.transform = drawable_area.get_transform()
	line = get_node("Line2D")
	input = get_node("LineEdit")
	
	drawable_area.color = canvas_color
	
	line.default_color = ink_color
	
	input.add_theme_color_override("font_color", canvas_color)
	input.add_theme_color_override("font_selected_color", canvas_color)
	input.add_theme_color_override("caret_color", canvas_color)
	input.add_theme_color_override("selection_color", ink_color)
	
	var enter_button : Button = get_node("LineEdit/Button")
	var reset_button : Button = get_node("LineEdit/Reset")
	
	enter_button.get_theme_stylebox("normal").border_color = canvas_color
	enter_button.get_theme_stylebox("hover").border_color = canvas_color
	enter_button.add_theme_color_override("font_color", canvas_color)
	enter_button.add_theme_color_override("font_pressed_color", canvas_color)
	enter_button.add_theme_color_override("font_hover_color", canvas_color)
	reset_button.add_theme_color_override("font_color", canvas_color)
	reset_button.add_theme_color_override("font_pressed_color", canvas_color)
	reset_button.add_theme_color_override("font_hover_color", canvas_color)
	
	get_node("LineEdit/Label").add_theme_color_override("font_color", canvas_color)
	
	get_node("LineEdit/Line2D").default_color = canvas_color
	
	
	player = %Player_Shape
	intersecting_line_index = 0

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	mouse_pos = get_viewport().get_mouse_position()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	cursor.visible = false
	if mouse_present && visible == true:
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
		cursor.visible = true
		cursor.position = mouse_pos
		if accepting_input && Input.is_action_pressed("click") && mouse_pos.distance_to(line.get_point_position(line.get_point_count() - 2)) > 10.0:
			handle_click()
		if accepting_input && !first_point:
			line.set_point_position(line.get_point_count() - 1, check_intersections(mouse_pos))

func reset():
	first_point = true
	line_grabbed = false
	line.clear_points()
	points.clear()
	line.add_point(Vector2.ZERO)
	line.add_point(Vector2.ZERO)
	intersecting_line_index = 0
	accepting_input = false
	shape_name = null
	input.text = "..."
	text_edited = false
	
func reboot():
	accepting_input = true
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
			accepting_input = false
			await shape_named
			build_new_polygon()
			player.start_new_shape(points, shape_name)
			visible = false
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

func _on_line_edit_text_submitted(new_text : String):
	if (!new_text.is_empty() && new_text != "..."):
		shape_name = new_text
		emit_signal("shape_named")

func _on_button_pressed():
	if (!input.text.is_empty() && input.text != "..."):
		shape_name = input.text
		emit_signal("shape_named")

func _on_line_edit_text_changed(_new_text):
	text_edited = true

func _on_drawable_area_mouse_entered():
	mouse_present = true

func _on_drawable_area_mouse_exited():
	mouse_present = false


func _on_reset_pressed():
	get_tree().reload_current_scene()


func _on_area_2d_body_entered(body):
	if body.is_in_group("Player"):
		player.set_poly_oob(true)


func _on_area_2d_body_exited(body):
	if body.is_in_group("Player"):
		player.set_poly_oob(true)
