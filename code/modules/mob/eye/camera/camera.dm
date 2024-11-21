/**
 * Eye mob used to look around a [camera network][/datum/cameranet]. \
 * As it moves, it makes requests to the network to update what the user can and cannot see.
 */
/mob/eye/camera
	name = "Inactive Camera Eye"
	icon = 'icons/mob/eyemob.dmi'
	icon_state = "generic_camera"

	invisibility = INVISIBILITY_OBSERVER
	interaction_range = INFINITY
	/// If TRUE, the eye will cover turfs hidden to the cameranet with static.
	var/use_visibility = TRUE
	/// List of [camera chunks][/datum/camerachunk] visible to this camera.
	/// Please don't interface with this directly. Use the [cameranet][/datum/cameranet].
	var/final/list/datum/camerachunk/visibleCameraChunks = list()
	/// NxN Range of a single camera chunk.
	var/static_visibility_range = 16
	/// List of cameras within range of the camera eye. Used to toggle lights on and off as the eye moves.
	var/list/obj/machinery/camera/cameras_near_eye = list()
	/// If TRUE cameras near the eye will light up to show they're in use.
	var/telegraph_cameras = TRUE
	/// Range that which cameras can be telegraphed.
	var/telegraph_range = 5
	// This is needed for update_cameras() for our changes, and I'm not sure of a cleaner hack to make it work without rewriting things
	var/mob/living/silicon/ai/ai = null

/mob/eye/camera/Initialize(mapload)
	. = ..()
	GLOB.camera_eyes += src

/mob/eye/camera/Destroy()
	for(var/datum/camerachunk/chunk in visibleCameraChunks)
		chunk.remove(src)
	GLOB.camera_eyes -= src
	return ..()

/**
 * Getter proc for getting the current user's client.
 *
 * The base version of this proc returns null.
 * Subtypes are expected to overload this proc and make it return something meaningful.
 */
/mob/eye/camera/proc/GetViewerClient()
	RETURN_TYPE(/client)
	SHOULD_BE_PURE(TRUE)

	return null

/**
 * Use this when setting the camera eye's location directly. \
 * It will also attempt to update visible chunks.
 */
/mob/eye/camera/proc/setLoc(destination, force_update = FALSE)
	SHOULD_NOT_SLEEP(TRUE)
	SHOULD_CALL_PARENT(TRUE)

	destination = get_turf(destination)
	if(!force_update && (destination == get_turf(src)))
		return

	if(destination)
		abstract_move(destination)
	else
		moveToNullspace()

	if(use_visibility)
		update_visibility()
	update_parallax_contents()
	update_cameras()

/// Updates the list of cameras near the camera eye object, also updating lights if those are on
/mob/eye/camera/proc/update_cameras()
	var/list/obj/machinery/camera/add = list()
	var/list/obj/machinery/camera/remove = list()
	var/list/obj/machinery/camera/visible = list()
	for (var/datum/camerachunk/chunk as anything in visibleCameraChunks)
		for (var/z_key in chunk.cameras)
			for(var/obj/machinery/camera/camera in chunk.cameras[z_key]) // might have nulls in this apparently?
				if(!camera.can_use() || get_dist(camera, src) > telegraph_range)
					continue
				visible |= camera

	add = visible - cameras_near_eye
	remove = cameras_near_eye - visible

	for (var/obj/machinery/camera/cam as anything in remove)
		cameras_near_eye -= cam //Removed from list before turning off the light so that it doesn't check the AI looking away.
		camera_lost()
	for (var/obj/machinery/camera/cam as anything in add)
		cameras_near_eye += cam
		camera_found()

/mob/eye/camera/proc/camera_lost(obj/machinery/camera/cam)
    if(telegraph_cameras)
        cam.in_use_lights--
        cam.update_appearance()

/mob/eye/camera/proc/camera_found(obj/machinery/camera/cam)
    if(telegraph_cameras)
        cam.in_use_lights++
        cam.update_appearance()

/mob/eye/camera/proc/set_telegraph(state)
	if(telegraph_cameras == state)
		return

	telegraph_cameras = state
	if(telegraph_cameras)
		for(var/obj/machinery/camera/cam as anything in cameras_near_eye)
			cam.in_use_lights++
			cam.update_appearance()
	else
		for(var/obj/machinery/camera/cam as anything in cameras_near_eye)
			cam.in_use_lights--
			cam.update_appearance()

/// Sends a visibility query to the cameranet.
/// Can be used as a signal handler.
/mob/eye/camera/proc/update_visibility()
	SIGNAL_HANDLER
	PROTECTED_PROC(TRUE)
	SHOULD_CALL_PARENT(TRUE)

	if(use_visibility)
		GLOB.cameranet.visibility(src)

/mob/eye/camera/zMove(dir, turf/target, z_move_flags = NONE, recursions_left = 1, list/falling_movs)
	. = ..()
	if(.)
		setLoc(loc, force_update = TRUE)

/mob/eye/camera/Move()
	SHOULD_NOT_OVERRIDE(TRUE)
	return
