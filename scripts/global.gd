extends Node

# Hanya disimpan di memori, otomatis reset tiap game dijalankan ulang
var level_terbuka: int = 1

func is_terbuka(nomor: int) -> bool:
	return nomor <= level_terbuka

func selesaikan_level(nomor: int) -> void:
	# selesai level N -> level N+1 kebuka (maks 3)
	if nomor + 1 > level_terbuka:
		level_terbuka = min(nomor + 1, 3)
