## Show debug info~
class_name Debug_HUD_EX_class
extends Panel

@export var Boxer_link:Rigid_Boxer_class

@export var Output_Label:Label

# limb buttoms
@export var LA_bttn:Panel_bttn_class
@export var RA_bttn:Panel_bttn_class
@export var H_bttn:Panel_bttn_class
@export var B_bttn:Panel_bttn_class
@export var LL_bttn:Panel_bttn_class
@export var RL_bttn:Panel_bttn_class
@export var RB_bttn:Panel_bttn_class

# behaviour buttons
@export var Drag_visible:Panel_bttn_class
@export var Drag_draw:Panel_bttn_class
@export var Drag_info:Panel_bttn_class
@export var ALL_switch:Panel_bttn_class

# copy data
@export var Copy_Marker_bttn:Panel_bttn_class
@export var Copy_ALL_bttn:Panel_bttn_class
@export var Reset_Marker_bttn:Panel_bttn_class

# sliders
@export var Koeff_release_cross:Debug_Slider_class

var Limbs_bttns_ARR:Array = []
var Settings_bttns_ARR:Array = []

var ALL_Markers_ARR:Array = []

enum { VISIBILITY, DRAW, INFO, ALL }
var Limb_bttn_in_focus_index:int = -1

var all_is_hidden:bool = true
var show_a:float = 1.0
var hide_a:float = 0.5

func _ready() -> void:
	# fill group array~
	Limbs_bttns_ARR.push_back(LA_bttn)
	Limbs_bttns_ARR.push_back(RA_bttn)
	Limbs_bttns_ARR.push_back(H_bttn)
	Limbs_bttns_ARR.push_back(B_bttn)
	Limbs_bttns_ARR.push_back(LL_bttn)
	Limbs_bttns_ARR.push_back(RL_bttn)
	Limbs_bttns_ARR.push_back(RB_bttn)
	
	Settings_bttns_ARR.push_back(Drag_visible)
	Settings_bttns_ARR.push_back(Drag_draw)
	Settings_bttns_ARR.push_back(Drag_info)
	Settings_bttns_ARR.push_back(ALL_switch)
	
	# all markers - links~
	ALL_Markers_ARR.push_back(Boxer_link.L_Arm_Marker)
	ALL_Markers_ARR.push_back(Boxer_link.R_Arm_Marker)
	ALL_Markers_ARR.push_back(Boxer_link.Head_Marker)
	ALL_Markers_ARR.push_back(Boxer_link.Body_Marker)
	ALL_Markers_ARR.push_back(Boxer_link.L_Leg_Marker)
	ALL_Markers_ARR.push_back(Boxer_link.R_Leg_Marker)
	ALL_Markers_ARR.push_back(Boxer_link.Boxer_Marker)
	
	# first run~
	var index_val:int = -1
	for Limbs_bttn:Panel_bttn_class in Limbs_bttns_ARR:
		index_val += 1
		Limbs_bttn.button_index = index_val
		Limbs_bttn.panel_button_is_pressed.connect(Button_is_selected)
		Limbs_bttn.modulate.a = hide_a # hide
	
	index_val = -1
	for Settings_bttn:Panel_bttn_class in Settings_bttns_ARR:
		index_val += 1
		Settings_bttn.button_index = index_val
		Settings_bttn.panel_button_is_pressed.connect(Settings_is_changed)
		Settings_bttn.modulate.a = hide_a # hide
	
	# clipboard buttons~
	Copy_Marker_bttn.panel_button_is_pressed.connect(Copy_data)
	Copy_ALL_bttn.panel_button_is_pressed.connect(Copy_ALL_data)
	Reset_Marker_bttn.panel_button_is_pressed.connect(Reset_Marker)
	
	# init settings~  first run~ hide all debug info from all the limbs~
	#for Marker_link:Drag_Marker_EX_class in ALL_Markers_ARR:
		#Marker_link.debug_info = false
		#Marker_link.debug_draw = false
	
	Output_Label.text = "~ click to focus ~"
	
	#Koeff_release_cross.construct(Boxer_link.jab_release_anim_speed)
	#Koeff_release_cross.slider_was_moved.connect(Move_slider.bind(Koeff_release_cross, Boxer_link.jab_release_anim_speed))

func Move_slider(param_Slider:Debug_Slider_class, param_Koeff:float) -> void:
	param_Koeff = param_Slider.Slider_link.value
	param_Slider.Label_link.text = str(param_Koeff)
	#Boxer_link.jab_release_anim_speed = param_Koeff
	

func _process(_delta: float) -> void:
	if Limb_bttn_in_focus_index == -1:
		return # no limb is selected~
	
	var Marker_link:Drag_Marker_EX_class = ALL_Markers_ARR[Limb_bttn_in_focus_index]
	Output_Label.text = Marker_link.name
	Output_Label.text += "\n magnitude: " + str(Marker_link.magnitude)
	Output_Label.text += "\n Vector_angle: " + str(Marker_link.Vector_angle)
	Output_Label.text += "\n is_interpolating: " + str(Marker_link.is_interpolating)

func Hide_ALL(param_flag:bool) -> void:
	# init settings~  first run~ hide all debug info from all the limbs~
	if param_flag: # hide = true
		ALL_switch.modulate.a = hide_a # hide
	else:
		ALL_switch.modulate.a = show_a # show
	
	for Marker_link:Drag_Marker_EX_class in ALL_Markers_ARR:
		if param_flag: # hide = true
			Marker_link.visible = false
			Marker_link.debug_info = false
			Marker_link.debug_draw = false
		else:
			Marker_link.visible = true
			Marker_link.debug_info = false
			Marker_link.debug_draw = true
		
		Marker_link.queue_redraw()

func Settings_is_changed(param_bttn_index:int) -> void:
	if Limb_bttn_in_focus_index == -1:
		return # no limb is selected~
	
	var Marker_link:Drag_Marker_EX_class = ALL_Markers_ARR[Limb_bttn_in_focus_index]
	match param_bttn_index:
		VISIBILITY:
			Marker_link.visible = !Marker_link.visible
			
			if Marker_link.visible:
				Drag_visible.modulate.a = show_a
			else:
				Drag_visible.modulate.a = hide_a
		DRAW:
			Marker_link.debug_draw = !Marker_link.debug_draw
			
			if Marker_link.debug_draw:
				Drag_draw.modulate.a = show_a
			else:
				Drag_draw.modulate.a = hide_a
			
			Marker_link.queue_redraw()
		INFO:
			if Marker_link.debug_info:
				Marker_link.debug_info = false
				Drag_info.modulate.a = show_a
			else:
				Marker_link.debug_info = true
				Drag_info.modulate.a = hide_a
			
			Output_Label.text = Marker_link.name
		ALL:
			all_is_hidden = !all_is_hidden
			if all_is_hidden:
				Hide_ALL(true)
			else:
				Hide_ALL(false)
	
func Button_is_selected(param_bttn_index:int) -> void:
	if Limb_bttn_in_focus_index == param_bttn_index:
		return
	
	#prints("param_bttn_index = ", param_bttn_index)
	
	Limb_bttn_in_focus_index = param_bttn_index
	
	var index_val:int = -1
	for Limbs_bttn:Panel_bttn_class in Limbs_bttns_ARR:
		index_val += 1
		# show~
		if Limb_bttn_in_focus_index == index_val:
			var Marker_link:Drag_Marker_EX_class = ALL_Markers_ARR[Limb_bttn_in_focus_index]
			Limbs_bttn.modulate.a = show_a
			# change~ settings buttons~
			if Marker_link.visible:
				Drag_visible.modulate.a = show_a
			else:
				Drag_visible.modulate.a = hide_a
			
			if Marker_link.debug_draw:
				Drag_draw.modulate.a = show_a
			else:
				Drag_draw.modulate.a = hide_a
			
			if Marker_link.debug_info:
				Drag_info.modulate.a = show_a
			else:
				Drag_info.modulate.a = hide_a
		else:
			Limbs_bttn.modulate.a = hide_a

func Copy_data(param_pass) -> void:
	prints("Copy_data ~ copied~")
	var get_index:int = Limb_bttn_in_focus_index
	if Limb_bttn_in_focus_index < 0:
		get_index = 0
	var Marker_link:Drag_Marker_EX_class = ALL_Markers_ARR[get_index]
	
	var output_datat_set:String = str(Marker_link.name) + ": Vector2(" + str(Marker_link.magnitude) + ", " + str(Marker_link.Vector_angle) + ")"
	DisplayServer.clipboard_set(output_datat_set)

func Copy_ALL_data(param_pass) -> void:
	prints("Copy_ALL_data ~ copied~")
	var output_datat_set:String = ""
	for Marker_link:Drag_Marker_EX_class in ALL_Markers_ARR:
		output_datat_set += str(Marker_link.name) + ": Vector2(" + str(Marker_link.magnitude) + ", " + str(Marker_link.Vector_angle) + ")\n"
	
	DisplayServer.clipboard_set(output_datat_set)

func Reset_Marker(param_pass) -> void:
	prints("Reset_Marker_bttn ~")
	var get_index:int = Limb_bttn_in_focus_index
	if Limb_bttn_in_focus_index < 0:
		get_index = ALL_Markers_ARR.size() - 1
	var Marker_link:Drag_Marker_EX_class = ALL_Markers_ARR[get_index]
	
	Marker_link._reset_Marker()
