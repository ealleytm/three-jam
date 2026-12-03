extends CanvasLayer

var shapeCredits : RichTextLabel
var names = NameTracker.dictionary.keys()

# Called when the node enters the scene tree for the first time.
func _ready():
	shapeCredits = get_node("RichTextLabel")
	for i in NameTracker.dictionary.size():
		await get_tree().create_timer(0.7).timeout
		shapeCredits.append_text(names[i])
		shapeCredits.append_text("- Shape Number ")
		shapeCredits.append_text(str(i + 1))
		shapeCredits.newline()
