extends RefCounted
## packs frames into one picture and writes the SpriteFrames that slices it, so a character is two
## files and shows up animated in the editor.

const Canvas = preload("canvas.gd")

const COLUMNS: int = 12

var _cell: Vector2i
var _cells: Array[Canvas] = []
var _animations: Array[Dictionary] = []

func _init(cell: Vector2i) -> void:
	_cell = cell

## order lists which of the frames play and in what sequence. empty plays them once through.
func add(animation: String, frames: Array[Canvas], speed: float, loops: bool = true, order: PackedInt32Array = []) -> void:
	var first: int = _cells.size()
	_cells.append_array(frames)
	var cells: PackedInt32Array = []
	for i: int in (order if not order.is_empty() else PackedInt32Array(range(frames.size()))):
		cells.append(first + i)
	_animations.append({"name": animation, "cells": cells, "speed": speed, "loops": loops})

func save(path: String) -> void:
	var sheet: Canvas = Canvas.new(_cell.x * COLUMNS, _cell.y * ceili(_cells.size() / float(COLUMNS)))
	for i: int in range(_cells.size()):
		sheet.blit(_cells[i], (i % COLUMNS) * _cell.x, (i / COLUMNS) * _cell.y)
	sheet.save(path + ".png")

	var text: String = "[gd_resource type=\"SpriteFrames\" format=3]\n\n"
	text += "[ext_resource type=\"Texture2D\" path=\"%s.png\" id=\"1\"]\n\n" % path
	for i: int in range(_cells.size()):
		text += "[sub_resource type=\"AtlasTexture\" id=\"c%d\"]\natlas = ExtResource(\"1\")\n" % i
		text += "region = Rect2(%d, %d, %d, %d)\n\n" % [(i % COLUMNS) * _cell.x, (i / COLUMNS) * _cell.y, _cell.x, _cell.y]
	var blocks: PackedStringArray = []
	for a: Dictionary in _animations:
		var frames: PackedStringArray = []
		for cell: int in a["cells"]:
			frames.append("{\n\"duration\": 1.0,\n\"texture\": SubResource(\"c%d\")\n}" % cell)
		blocks.append("{\n\"frames\": [%s],\n\"loop\": %d,\n\"name\": &\"%s\",\n\"speed\": %.1f\n}" % [", ".join(frames), 1 if a["loops"] else 0, a["name"], a["speed"]])
	text += "[resource]\nanimations = [%s]\n" % ", ".join(blocks)
	var file: FileAccess = FileAccess.open(path + ".tres", FileAccess.WRITE)
	file.store_string(text)
	file.close()
