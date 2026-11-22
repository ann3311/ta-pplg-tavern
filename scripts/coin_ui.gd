extends CanvasLayer

@onready var small_label: Label = $HBoxContainer/smallcoinLabel

func _process(_delta: float) -> void:
	# Update teks setiap frame (selama angkanya beda, teksnya ganti)
	if small_label.text != str(Coin.small_coin):
		small_label.text = str(Coin.small_coin)
