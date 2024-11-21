/mob/eye/camera/ai
	name = "Inactive AI Eye"
	icon_state = "ai_camera"

	see_invisible = SEE_INVISIBLE_LEVEL_TWO
	hud_possible = list(ANTAG_HUD, AI_DETECT_HUD = HUD_LIST_LIST)
	/// The AI who owns this eye.
//	var/mob/living/silicon/ai/ai = null // Non-Module Change: refer to parent
	/// Whether this eye will transmit speech near it to the AI.
	var/relay_speech = FALSE
	/// Whether this eye can be found with AI detectors.
	var/ai_detector_visible = TRUE
	/// The color of the area if the eye is detectable.
	var/ai_detector_color = COLOR_RED
	/// Z level we are on, only set on changing multi-z
	var/current_z

/mob/eye/camera/ai/Initialize(mapload)
	. = ..()

/mob/eye/camera/ai/Destroy()
	for(var/obj/machinery/camera/cam as anything in cameras_near_eye)
		if(ai?.camera_light_on && cam.internal_light)
			cam.toggle_ai_light(ai, FALSE)
		if(telegraph_cameras)
			cam.in_use_lights--
			cam.update_appearance()
		cameras_near_eye -= cam
	ai?.all_eyes -= src
	ai = null
	for(var/datum/camerachunk/chunk as anything in visibleCameraChunks)
		chunk.remove(src)
	GLOB.camera_eyes -= src
	if(ai_detector_visible)
		var/datum/atom_hud/ai_detector/hud = GLOB.huds[DATA_HUD_AI_DETECT]
		hud.remove_atom_from_hud(src)
		var/list/L = hud_list[AI_DETECT_HUD]
		QDEL_LIST(L)
	return ..()

///Called when the AI shiftclicks on something to examinate it.
/mob/eye/camera/ai/proc/examinate_check(mob/user, atom/source)
	SIGNAL_HANDLER
	if(user.client.eye == src)
		return COMPONENT_ALLOW_EXAMINATE

/**
 * Returns a list of turfs visible to the client's viewsize. \
 * Note that this will return an empty list if the camera's loc is not a turf.
 */
/mob/eye/camera/ai/proc/get_visible_turfs()
	RETURN_TYPE(/list/turf)
	SHOULD_BE_PURE(TRUE)
	SHOULD_CALL_PARENT(TRUE)

	if(!isturf(loc))
		return list()
	var/client/C = GetViewerClient()
	var/view = C ? getviewsize(C.view) : getviewsize(world.view)
	var/turf/lowerleft = locate(max(1, x - (view[1] - 1)/2), max(1, y - (view[2] - 1)/2), z)
	var/turf/upperright = locate(min(world.maxx, lowerleft.x + (view[1] - 1)), min(world.maxy, lowerleft.y + (view[2] - 1)), lowerleft.z)
	return block(lowerleft, upperright)


/mob/eye/camera/ai/proc/update_ai_detect_hud()
	var/datum/atom_hud/ai_detector/hud = GLOB.huds[DATA_HUD_AI_DETECT]
	var/list/old_images = hud_list[AI_DETECT_HUD]
	if(!ai_detector_visible)
		hud.remove_atom_from_hud(src)
		QDEL_LIST(old_images)
		return

	if(!length(hud.hud_users_all_z_levels))
		return //no one is watching, do not bother updating anything

	hud.remove_atom_from_hud(src)

	var/static/list/vis_contents_opaque = list()
	var/turf/our_turf = get_turf(src)
	var/our_z_offset = GET_TURF_PLANE_OFFSET(our_turf)
	var/key = "[our_z_offset]-[ai_detector_color]"

	var/obj/effect/overlay/ai_detect_hud/hud_obj = vis_contents_opaque[key]
	if(!hud_obj)
		hud_obj = new /obj/effect/overlay/ai_detect_hud()
		SET_PLANE_W_SCALAR(hud_obj, PLANE_TO_TRUE(hud_obj.plane), our_z_offset)
		hud_obj.color = ai_detector_color
		vis_contents_opaque[key] = hud_obj

	var/list/new_images = list()
	var/list/turfs = get_visible_turfs()
	for(var/turf/seen_turf as anything in turfs)
		var/image/img = (old_images.len > new_images.len) ? old_images[new_images.len + 1] : image(loc = seen_turf, layer = ABOVE_ALL_MOB_LAYER)
		img.vis_contents += hud_obj
		SET_PLANE(img, GAME_PLANE, seen_turf)
		new_images += img
	for(var/i in (new_images.len + 1) to old_images.len)
		qdel(old_images[i])

	active_hud_list[AI_DETECT_HUD] = new_images
	hud.add_atom_to_hud(src)

/mob/eye/camera/ai/setLoc(destination, force_update = FALSE)
	if(!ai)
		return
	if(!isturf(ai.loc))
		return

	. = ..()

	if(ai.client && !ai.multicam_on)
		ai.client.set_eye(src)
	update_ai_detect_hud()
	//Holopad
	if(istype(ai.current, /obj/machinery/holopad))
		var/obj/machinery/holopad/H = ai.current
		if(!H.move_hologram(ai, destination))
			H.clear_holo(ai)

	update_cameras()
	if(ai.master_multicam)
		ai.master_multicam.refresh_view()

/mob/eye/camera/ai/camera_lost(obj/machinery/camera/cam)
    . = ..()
    if(ai?.camera_light_on)
        cam.toggle_ai_light(ai, FALSE)

/mob/eye/camera/ai/camera_found(obj/machinery/camera/cam)
    . = ..()
    if(ai?.camera_light_on)
        cam.toggle_ai_light(ai, TRUE)

/mob/eye/camera/ai/update_visibility()
	if(ai)
		ai.camera_visibility(src)
	else
		..()

/mob/eye/camera/ai/GetViewerClient()
	if(ai)
		return ai.client
	return null

/mob/eye/camera/ai/examine(mob/user) //Displays a silicon's laws to ghosts
	. = ..()
	if(istype(ai) && ai.laws && isobserver(user))
		. += "<b>[ai] has the following laws:</b>"
		for(var/law in ai.laws.get_law_list(include_zeroth = TRUE))
			. += law

/mob/eye/camera/ai/on_changed_z_level(turf/old_turf, turf/new_turf, same_z_layer, notify_contents)
	. = ..()
	if(same_z_layer)
		return
	update_ai_detect_hud()

	// if our ai has a client, we add the ai's *eye* to the clients_by_zlevel list in addition to the ai mob itself
	// this is, currently, solely so sounds can be heard by the ai eye when on a different z-level to the ai itself
	// also we don't need to worry about adding the eye to the list as soon as the ai takes control of it
	// because the ai eye is always initialized on the same z-level as the ai (ie: it don't matter till it goes up or down)
	if(current_z)
		SSmobs.clients_by_zlevel[current_z] -= src
	current_z = new_turf?.z
	if(ai?.client && current_z)
		SSmobs.clients_by_zlevel[current_z] += src

	update_ai_detect_hud()

/*----------------------------------------------------*/

/atom/proc/move_camera_by_click()
	if(!isAI(usr))
		return
	var/mob/living/silicon/ai/AI = usr
	if(AI.eyeobj && (AI.multicam_on || (AI.client.eye == AI.eyeobj)) && (AI.eyeobj.z == z))
		AI.ai_tracking_tool.reset_tracking()
		if (isturf(loc) || isturf(src))
			AI.eyeobj.setLoc(src)

// This will move the AIEye. It will also cause lights near the eye to light up, if toggled.
// This is handled in the proc below this one.
#define SPRINT_PER_TICK 0.5
#define MAX_SPRINT 50
#define SPRINT_PER_STEP 20
/mob/living/silicon/ai/proc/AIMove(direction)
	if(last_moved && last_moved + 1 < world.timeofday)
		// Decay sprint based off how long it took us to input this next move
		var/missed_sprint = max((world.timeofday + 1) - last_moved, 0) * SPRINT_PER_TICK
		sprint = max(sprint - missed_sprint * 7, initial(sprint))

	// We move a full step, at least. Can't glide more with our current movement mode, so this is how I have to live
	var/step_count = 0
	for(var/i = 0; i < max(sprint, initial(sprint)); i += SPRINT_PER_STEP)
		step_count += 1
		var/turf/step = get_turf(get_step(eyeobj, direction))
		if(step)
			eyeobj.setLoc(step)

	// I'd like to make this scale with the steps we take, but it like, just can't
	// So we're doin this instead
	eyeobj.glide_size = world.icon_size

	last_moved = world.timeofday
	if(acceleration)
		sprint = min(sprint + SPRINT_PER_TICK, MAX_SPRINT)
	else
		sprint = initial(sprint)

	ai_tracking_tool.reset_tracking()
#undef SPRINT_PER_STEP
#undef MAX_SPRINT
#undef SPRINT_PER_TICK

// Return to the Core.
/mob/living/silicon/ai/proc/view_core()
	if(istype(current,/obj/machinery/holopad))
		var/obj/machinery/holopad/H = current
		H.clear_holo(src)
	else
		current = null
	if(ai_tracking_tool)
		ai_tracking_tool.reset_tracking()
	unset_machine()

	if(isturf(loc) && (QDELETED(eyeobj) || !eyeobj.loc))
		to_chat(src, "ERROR: Eyeobj not found. Creating new eye...")
		stack_trace("AI eye object wasn't found! Location: [loc] / Eyeobj: [eyeobj] / QDELETED: [QDELETED(eyeobj)] / Eye loc: [eyeobj?.loc]")
		QDEL_NULL(eyeobj)
		create_eye()

	eyeobj?.setLoc(loc)

/mob/living/silicon/ai/proc/create_eye()
	if(eyeobj)
		return
	eyeobj = new /mob/eye/camera/ai()
	all_eyes += eyeobj
	eyeobj.ai = src
	eyeobj.RegisterSignal(src, COMSIG_CLICK_SHIFT, TYPE_PROC_REF(/mob/eye/camera/ai, examinate_check))
	eyeobj.name = "[name] (AI Eye)"
	eyeobj.setLoc(loc, TRUE)

	// humans can't see the eye
	var/image/invis_to_humans = image(null, eyeobj)
	invis_to_humans.override = TRUE
	eyeobj.add_alt_appearance(/datum/atom_hud/alternate_appearance/basic/one_person/reversed, "invis_to_humans", invis_to_humans, src)

	var/image/ghost_hud = image('icons/mob/eyemob.dmi', eyeobj, "ai_camera")
	ghost_hud.override = TRUE
	eyeobj.add_alt_appearance(/datum/atom_hud/alternate_appearance/basic/observers, "show_to_ghosts", ghost_hud, NONE)

	refresh_eyeobj_appearance()

	set_eyeobj_visible(TRUE)

/mob/living/silicon/ai/proc/set_eyeobj_visible(state = TRUE)
	if(!eyeobj)
		return
	eyeobj.mouse_opacity = state ? MOUSE_OPACITY_ICON : initial(eyeobj.mouse_opacity)
	if(state)
		eyeobj.SetInvisibility(INVISIBILITY_LEVEL_TWO, "ai_eye_invisible")
	else
		eyeobj.SetInvisibility(INVISIBILITY_MAXIMUM, "ai_eye_invisible")

/mob/living/silicon/ai/proc/refresh_eyeobj_appearance()
	eyeobj.remove_alt_appearance("show_to_ai")

	var/image/ai_icon = image(hologram_appearance, eyeobj)
	ai_icon.override = TRUE
	ai_icon.alpha = 125
	SET_PLANE(ai_icon, HIGH_GAME_PLANE, eyeobj)

	var/datum/atom_hud/alternate_appearance/eye_app = eyeobj.add_alt_appearance(/datum/atom_hud/alternate_appearance/basic/one_person, "show_to_ai", ai_icon, src)
	eye_app.skip_z_level_check = TRUE
	eye_app.show_to(src)

/mob/living/silicon/ai/verb/toggle_acceleration()
	set category = "AI Commands"
	set name = "Toggle Camera Acceleration"

	if(incapacitated())
		return
	acceleration = !acceleration
	to_chat(usr, "Camera acceleration has been toggled [acceleration ? "on" : "off"].")

/mob/eye/camera/ai/Hear(atom/movable/speaker, datum/language/message_language, raw_message, radio_freq, list/spans, list/message_mods = list(), message_range)
	. = ..()
	if(relay_speech && speaker && ai && !radio_freq && speaker != ai && GLOB.cameranet.checkCameraVis(speaker))
		ai.relay_speech(speaker, message_language, raw_message, radio_freq, spans, message_mods)

/obj/effect/overlay/ai_detect_hud
	name = ""
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	icon = 'icons/effects/alphacolors.dmi'
	icon_state = ""
	alpha = 100
	layer = ABOVE_ALL_MOB_LAYER
	plane = ABOVE_GAME_PLANE

/obj/effect/overlay/ai_detect_hud/camera_unseen
	icon = 'icons/effects/cameravis.dmi'
