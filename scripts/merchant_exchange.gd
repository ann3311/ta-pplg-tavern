extends CanvasLayer

var tween: Tween

func _ready() -> void:
	# Tab: hanya satu yang aktif
	var group := ButtonGroup.new()
	%TabCollectible.button_group = group
	%TabCoins.button_group = group

	%TabCollectible.pressed.connect(_show_tab.bind(true))
	%TabCoins.pressed.connect(_show_tab.bind(false))

	%TabCollectible.button_pressed = true
	_show_tab(true)

	# Efek pop saat popup dibuka
	$Panel.pivot_offset = $Panel.size / 2
	$Panel.scale = Vector2(0.8, 0.8)
	$Panel.modulate.a = 0.0
	var t := create_tween().set_parallel(true)
	t.tween_property($Panel, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property($Panel, "modulate:a", 1.0, 0.15)


func _show_tab(collectible: bool) -> void:
	var masuk: Control = %CollectibleContent if collectible else %CoinsContent
	var keluar: Control = %CoinsContent if collectible else %CollectibleContent

	if tween:
		tween.kill()

	keluar.visible = false
	masuk.visible = true
	masuk.modulate.a = 0.0

	tween = create_tween()
	tween.tween_property(masuk, "modulate:a", 1.0, 0.2)
