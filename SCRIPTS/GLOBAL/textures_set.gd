## Textures set - preloading~
class_name Texture_set_class
extends Node

@export var Referee_count_0:CompressedTexture2D
@export var Referee_count_1:CompressedTexture2D
@export var Referee_done_0:CompressedTexture2D
@export var Referee_done_1:CompressedTexture2D

@export var Stun_logo:CompressedTexture2D
@export var Flash_logo:CompressedTexture2D

@export var Manager:CompressedTexture2D
@export var Trainer_A:CompressedTexture2D
@export var Trainer_B:CompressedTexture2D

@export var EMPTY_SPRITE:CompressedTexture2D

@export var base_head:CompressedTexture2D
@export var base_body:CompressedTexture2D
@export var base_R_shoulder:CompressedTexture2D
@export var base_R_forearm:CompressedTexture2D
@export var base_L_shoulder:CompressedTexture2D
@export var base_L_forearm:CompressedTexture2D
@export var base_R_glove:CompressedTexture2D
@export var base_L_glove:CompressedTexture2D

@export var Kappa:CompressedTexture2D
@export var sweat_n_blood:CompressedTexture2D

func _ready() -> void:
	G.TEX = self
