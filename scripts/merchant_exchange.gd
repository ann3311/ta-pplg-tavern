extends CanvasLayer

@onready var sfx_tukar: AudioStreamPlayer2D = $SfxTukar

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
	
	%TukarGold.pressed.connect(_tukar_gold)
	%TukarEnergy.pressed.connect(_tukar_energy)
	%TukarHeart.pressed.connect(_tukar_heart)
	%BtnClose.pressed.connect(tutup)
	
	%TukarGoldCoin.pressed.connect(_beli_energy)
	%TukarGoldCoin1.pressed.connect(_beli_nyawa)
	_refresh()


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
	
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("merchant") or event.is_action_pressed("ui_cancel"):		
		get_viewport().set_input_as_handled()

func tutup() -> void:
	queue_free()
	
func _get_player() -> Node:
	return get_tree().get_first_node_in_group("player")


func _refresh() -> void:
	%LblGold.text = str(Coin.gold_coin)
	%LblCrystal.text = str(Crystal.total_crystal)
	%LblHeart.text = str(HeartCrystal.total_heart)

	var p = _get_player()
	var energy_penuh: bool = p != null and p.current_energy >= p.max_energy
	var nyawa_penuh: bool = p != null and p.current_lives >= p.max_lives

	_set_btn(%TukarGold, Coin.gold_coin >= 5)
	_set_btn(%TukarEnergy, Crystal.total_crystal >= 3 and not energy_penuh)
	_set_btn(%TukarHeart, HeartCrystal.total_heart >= 3 and not nyawa_penuh)
	
	_set_btn(%TukarGoldCoin, Coin.small_coin >= 50 and not energy_penuh)
	_set_btn(%TukarGoldCoin1, Coin.small_coin >= 100 and not nyawa_penuh)

func _set_btn(btn: BaseButton, enough: bool) -> void:
	btn.disabled = not enough
	btn.modulate = Color.WHITE if enough else Color(0.45, 0.45, 0.45, 1.0)

func _tukar_gold() -> void:
	if Coin.gold_coin < 5:
		return
	Coin.gold_coin -= 5
	Coin.small_coin += 50
	sfx_tukar.play()
	print("TUKAR GOLD OK! small_coin sekarang: ", Coin.small_coin)
	_refresh()

func _tukar_energy() -> void:
	if Crystal.total_crystal < 3:
		return
	var p := _get_player()
	if p == null:
		return
	if p.current_energy >= p.max_energy:
		print("ENERGY SUDAH PENUH!")
		return
	Crystal.total_crystal -= 3
	p.tambah_energy(30)
	sfx_tukar.play()
	_refresh()

func _tukar_heart() -> void:
	if HeartCrystal.total_heart < 3:
		return
	var p := _get_player()
	if p == null:
		return
	if p.current_lives >= p.max_lives:
		print("NYAWA SUDAH PENUH!")
		return
	HeartCrystal.total_heart -= 3
	p.tambah_lives(1)
	sfx_tukar.play()
	_refresh()

func _beli_energy() -> void:
	if Coin.small_coin < 50:
		return
	var p = _get_player()
	if p == null:
		return
	if p.current_energy >= p.max_energy:
		print("ENERGY SUDAH PENUH!")
		return
	Coin.small_coin -= 50
	p.tambah_energy(30)
	sfx_tukar.play()
	_refresh()

func _beli_nyawa() -> void:
	if Coin.small_coin < 100:
		return
	var p = _get_player()
	if p == null:
		return
	if p.current_lives >= p.max_lives:
		print("NYAWA SUDAH PENUH!")
		return
	Coin.small_coin -= 100
	p.tambah_lives(1)
	sfx_tukar.play()
	_refresh()
