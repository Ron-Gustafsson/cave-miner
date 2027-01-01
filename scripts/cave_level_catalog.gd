class_name CaveLevelCatalog
extends RefCounted

const LEVELS = [
	preload("res://resources/level_01.tres"),
	preload("res://resources/level_02.tres"),
	preload("res://resources/level_03.tres"),
	preload("res://resources/level_04.tres"),
]


static func count() -> int:
	return LEVELS.size()


static func level(index: int) -> CaveLevel:
	return LEVELS[index]
