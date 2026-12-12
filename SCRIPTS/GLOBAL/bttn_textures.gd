## Textures set for Buttons - preloading~
class_name Bttn_Texture_set_class
extends Node

# Main menu~
@export var Career_idle:CompressedTexture2D
@export var Career_pressed:CompressedTexture2D

@export var Play_Fast_Match_idle:CompressedTexture2D
@export var Play_Fast_Match_pressed:CompressedTexture2D

@export var Settings_idle:CompressedTexture2D
@export var Settings_pressed:CompressedTexture2D


func _ready() -> void:
	G.BTTN_TEX = self
