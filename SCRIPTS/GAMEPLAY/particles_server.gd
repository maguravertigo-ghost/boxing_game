## Bullethell server to manage particles~
class_name PARTICLES_SERVER_class
extends Node2D

#@export var Debug_Label:Label

@export var particle_texture:CompressedTexture2D

var Particles_STACK:Array[Particle_object_class] = [] # to store particles~
var Garbage_Collector_ARR:Array = [] # to destory particles~

# particles settings for server~
var Color_sweat:Color = Color.WHITE
var Color_blood:Color = Color.RED

var MAX_particles:int = 50 # maximum particles at the time - to render~ (to create)

var MIN:float = 0.0
var MAX:float = 1.0

var base_magnitude:float = 220.0
var quarter_angle:float = deg_to_rad(45.0)

var half_spread:float

# physics settings for server~
var gravity:float = 820.0
var friction:float = 0.99

class Particle_object_class extends Object:
	# if is_sweat = true - we use Color.WHITE to recolor particle~ when redraw particle in server~
	# if is_sweat = false (is blood) - we use Color.RED to recolor particle~ when redraw particle in server~
	var is_sweat:bool = true 
	
	var _Koeff:float = 1.0
	var _alpha_speed:float = 0.01
	
	var velocity:Vector2 # particle speed vector~
	var position:Vector2 # particle position vector~
	
	var lifetime:int = 0

func _ready() -> void:
	var angle_spread:float = deg_to_rad(70.0)
	half_spread = angle_spread / 2.0
	
	# если текстура не задана в сцене~ - берём из общего набора~
	if particle_texture == null and G.TEX != null:
		particle_texture = G.TEX.sweat_n_blood
	
	G.PARTICLES_SERVER = self # global link~

func _process(delta: float) -> void:
	# operate with server~
	if Particles_STACK.size() > 0:
		
		# calculate physics for each particle~ methods here~
		for Particle_obj:Particle_object_class in Particles_STACK:
			# 1. Apply gravity~
			Particle_obj.velocity.y += gravity * delta
			# 2. Apply friction~
			Particle_obj.velocity *= friction
			# 3. Update position~
			Particle_obj.position += Particle_obj.velocity * delta
			# 4. change alpha~
			if Particle_obj.velocity.y > MIN:
				Particle_obj._Koeff -= Particle_obj._alpha_speed
				Particle_obj._alpha_speed *= 1.05
				
				if Particle_obj._Koeff < MIN:
					# destroy~
					Garbage_Collector_ARR.push_back(Particle_obj)
		
		if Garbage_Collector_ARR.size() > 0:
			for Particle_obj:Particle_object_class in Garbage_Collector_ARR:
				Particles_STACK.erase(Particle_obj)
				Particle_obj.free()
			
			Garbage_Collector_ARR.clear()
		
		queue_redraw()

func _draw() -> void:
	# без текстуры~ рисовать нечего - защита от 'p_texture.is_null()'
	if particle_texture == null:
		return
	# draw each particle~ as texture~
	var draw_Color:Color
	var _Koeff:float
	for Particle_obj:Particle_object_class in Particles_STACK:
		if Particle_obj.is_sweat:
			draw_Color = Color_sweat
		else:
			draw_Color = Color_blood
		
		draw_Color.a = Particle_obj._Koeff
		draw_texture(particle_texture, Particle_obj.position, draw_Color)

func Create_Particle(param_Emitter_pos:Vector2, param_is_sweat:bool, param_Boxer_side:float) -> void:
	if Particles_STACK.size() == MAX_particles: return
	
	var new_Particle:Particle_object_class = Particle_object_class.new()
	var velocity_vec:Vector2 = Vector2.UP
	
	var new_angle:float = randf_range(-half_spread, half_spread)
	velocity_vec = velocity_vec.rotated(new_angle - quarter_angle * param_Boxer_side)
	var add_magnitude = randf_range(70.0, 250.0)
	velocity_vec *= base_magnitude + add_magnitude
	
	var shift_mag:float = randf_range(-10.0, 10.0)
	var shift_vec:Vector2 = Vector2(shift_mag, shift_mag)
	new_Particle.velocity = velocity_vec
	new_Particle.position = param_Emitter_pos + shift_vec
	new_Particle.is_sweat = param_is_sweat
	
	Particles_STACK.push_back(new_Particle)

func Create_Particles_STACK(param_pos:Vector2, param_count:int, param_Koeff:float, param_Boxer_side:float) -> void:
	# counter~
	var max_sweat:int = int(param_Koeff * float(param_count))
	
	for repeat in param_count:
		if max_sweat > 0:
			Create_Particle(param_pos, true, param_Boxer_side)
			max_sweat -= 1
		else:
			Create_Particle(param_pos, false, param_Boxer_side)
