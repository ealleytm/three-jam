extends Node

var dictionary = {}

func append_new_shape(polygon : PackedVector2Array, shape_name : String):
	if dictionary.has(shape_name):
		var i = 2
		shape_name = shape_name + " " + str(i)
		while dictionary.has(shape_name):
			i += 1
	dictionary[shape_name] = polygon
	print("name ok!")
