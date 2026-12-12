## Container to store boxer's data
class_name Boxer_DATA_class
extends Node

# personal~
var path_name:String

@export var _name:String
@export var _age:int
# stats~
@export var health:int
@export var strength:int
@export var chin:int
@export var recovery:int

# unlocked~
@export var unlocked:bool = false
# unlocked~
@export var hidden:bool = false

# condition
var points_cost:int = 0
@export var condition_A:String = ""
@export var condition_B:String = ""
var win_novice:bool = false
var win_pro:bool = false

# RATING~
var rating_points:int = -1

# description~
@export var self_description:String = "not_set_yet"

# sprites~
@export var Bio_Screen:CompressedTexture2D
@export var Bio_Icon:CompressedTexture2D
# head sprites
@export var head_0:CompressedTexture2D
@export var head_1:CompressedTexture2D
@export var head_2:CompressedTexture2D
@export var head_3:CompressedTexture2D
# tatto : body parts~
@export var tatto_body:CompressedTexture2D
@export var tatto_R_shoulder:CompressedTexture2D
@export var tatto_R_forearm:CompressedTexture2D
@export var tatto_L_shoulder:CompressedTexture2D
@export var tatto_L_forearm:CompressedTexture2D
@export var tatto_R_leg:CompressedTexture2D
@export var tatto_L_leg:CompressedTexture2D
# gloves~
@export var custom_R_glove:CompressedTexture2D
@export var custom_L_glove:CompressedTexture2D
# pants~
@export var custom_pants:CompressedTexture2D
# shoes~
@export var custom_R_shoe:CompressedTexture2D
@export var custom_L_shoe:CompressedTexture2D
