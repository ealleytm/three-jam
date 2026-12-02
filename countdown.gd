extends CanvasLayer

var ttk : float = 3.0
var name_text : Label
var flavor_text : Label
var countdown_text : Label

func _ready():
	name_text = get_node("Name")
	flavor_text = get_node("will die in")
	countdown_text = get_node("Countdown")

func start(new_name : String, new_ttk : float):
	ttk = new_ttk / 3
	name_text.text = new_name
	flavor_text.text = "will die in"
	countdown_text.text = "3..."
	await get_tree().create_timer(ttk).timeout
	countdown_text.text = "2..."
	await get_tree().create_timer(ttk).timeout
	countdown_text.text = "1..."
	await get_tree().create_timer(ttk).timeout
	countdown_text.text = ""
	flavor_text.text = "has died."
