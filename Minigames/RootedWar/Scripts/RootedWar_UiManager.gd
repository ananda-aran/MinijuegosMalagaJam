extends CanvasLayer

@export var labels: Array[TextureRect]

func _ready() -> void:
	for label_idx in len(labels): # reverse loop
		if PlayersController.GetCurrentPlayersIds().has(label_idx):
			labels[label_idx].get_node("Label").text = PlayersController.GetPlayerNickName(label_idx)
		else:
			labels[label_idx].modulate.a = 0.0
