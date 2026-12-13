## Show debug info~
class_name Debug_HUD_class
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

# behaviour buttons
@export var Drag_visible:Panel_bttn_class
@export var Drag_draw:Panel_bttn_class
@export var Drag_info:Panel_bttn_class
@export var ALL_switch:Panel_bttn_class

# copy data
@export var Clipboard_bttn:Panel_bttn_class

# sliders
@export var Koeff_release_cross:Debug_Slider_class

var Limbs_bttns_ARR:Array = []
var Settings_bttns_ARR:Array = []

# ОБА класса маркеров имеют разный API (magnitude/Vector_angle / Vector_magnitude),
# поэтому массив нетипизированный - иначе движок не даст положить Drag_Arm_IK_EX_class.
var ALL_Markers_ARR:Array = []

enum { VISIBILITY, DRAW, INFO, ALL }
var Limb_bttn_in_focus_index:int = -1

var all_is_hidden:bool = true
var show_a:float = 1.0
var hide_a:float = 0.5

func _ready() -> void:
	# link to self~
	G.Debug_HUD = self
	
	# fill group array~
	Limbs_bttns_ARR.push_back(LA_bttn)
	Limbs_bttns_ARR.push_back(RA_bttn)
	Limbs_bttns_ARR.push_back(H_bttn)
	Limbs_bttns_ARR.push_back(B_bttn)
	Limbs_bttns_ARR.push_back(LL_bttn)
	Limbs_bttns_ARR.push_back(RL_bttn)
	
	Settings_bttns_ARR.push_back(Drag_visible)
	Settings_bttns_ARR.push_back(Drag_draw)
	Settings_bttns_ARR.push_back(Drag_info)
	Settings_bttns_ARR.push_back(ALL_switch)
	
	# all markers - links~
	ALL_Markers_ARR.push_back(Boxer_link.target_L_ARM)
	ALL_Markers_ARR.push_back(Boxer_link.target_R_ARM)
	ALL_Markers_ARR.push_back(Boxer_link.target_Head)
	ALL_Markers_ARR.push_back(Boxer_link.target_Body)
	ALL_Markers_ARR.push_back(Boxer_link.target_L_LEG)
	ALL_Markers_ARR.push_back(Boxer_link.target_R_LEG)
	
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
	
	Clipboard_bttn.panel_button_is_pressed.connect(Copy_data)
	
	# init settings~  first run~ hide all debug info from all the limbs~
	for Marker_link:Drag_Marker_class in ALL_Markers_ARR:
		Marker_link.debug_info = false
		Marker_link.debug_draw = false
	
	Output_Label.text = "~ click to focus ~"
	
	Koeff_release_cross.construct(Boxer_link.jab_release_anim_speed)
	Koeff_release_cross.slider_was_moved.connect(Move_slider.bind(Koeff_release_cross, Boxer_link.jab_release_anim_speed))

func Move_slider(param_Slider:Debug_Slider_class, param_Koeff:float) -> void:
	param_Koeff = param_Slider.Slider_link.value
	param_Slider.Label_link.text = str(param_Koeff)
	Boxer_link.jab_release_anim_speed = param_Koeff
	

func _process(_delta: float) -> void:
	if Limb_bttn_in_focus_index == -1:
		return # no limb is selected~
	
	var Marker_link = ALL_Markers_ARR[Limb_bttn_in_focus_index] # класс может быть любой~
	Output_Label.text = Marker_link.prefix_str
	Output_Label.text += "\nis_dragging: " + str(Marker_link.is_dragging)
	Output_Label.text += "\nlocal pos: " + str(Marker_link.mouse_pos)
	Output_Label.text += "\ndrag_offset: " + str(Marker_link.drag_offset)
	Output_Label.text += "\nself pos: " + str(Marker_link.position) #  + Marker_link.half_size_vec
	Output_Label.text += "\nbody_node pos: " + str(Marker_link.body_node.position)
	Output_Label.text += "\nbody_node rot: " + str(rad_to_deg(Marker_link.body_node.rotation))
	Output_Label.text += "\nv mag: " + str(Marker_link.Vector_magnitude)
	Output_Label.text += "\nv ang (deg): " + str(rad_to_deg(Marker_link.Vector_angle))
	Output_Label.text += "\nv ang (rad): " + str(Marker_link.Vector_angle)
	Output_Label.text += "\nbso ang: " + str(rad_to_deg(Marker_link.root_body_offset_angle))

func Hide_ALL(param_flag:bool) -> void:
	# init settings~  first run~ hide all debug info from all the limbs~
	if param_flag: # hide = true
		ALL_switch.modulate.a = hide_a # hide
	else:
		ALL_switch.modulate.a = show_a # show
	
	for Marker_link:Drag_Marker_class in ALL_Markers_ARR:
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
	
	var Marker_link:Drag_Marker_class = ALL_Markers_ARR[Limb_bttn_in_focus_index]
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
			
			Output_Label.text = Marker_link.prefix_str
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
			var Marker_link:Drag_Marker_class = ALL_Markers_ARR[Limb_bttn_in_focus_index]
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

func Copy_data(_param_index:int) -> void:
	var Marker_link:Drag_Marker_class = ALL_Markers_ARR[Limb_bttn_in_focus_index]
	#
	#var data: Dictionary = {
		#"self_pos": str(Marker_link.position)
	#}
	#
	#var json_string: String = JSON.stringify(data, "\t")
	DisplayServer.clipboard_set(str(Marker_link.position))
	#DisplayServer.clipboard_set(json_string)
