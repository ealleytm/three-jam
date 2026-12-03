extends Node

var dictionary = {}

func append_new_shape(polygon : PackedVector2Array, shape_name : String):
	dictionary[shape_name] = polygon
	print("name ok!")
