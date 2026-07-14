/obj/vehicle/sealed/mecha/durand
	desc = "An aging combat exosuit utilized by the Nanotrasen corporation. Originally developed to combat hostile alien lifeforms."
	name = "\improper Durand"
	icon_state = "durand"
	base_icon_state = "durand"
	movedelay = 4
	max_integrity = 400
	accesses = list(ACCESS_MECH_SCIENCE, ACCESS_MECH_SECURITY)
	armor_type = /datum/armor/mecha_durand
	max_temperature = 30000
	force = 40
	destruction_sleep_duration = 40
	exit_delay = 40
	wreckage = /obj/structure/mecha_wreckage/durand
	mech_type = EXOSUIT_MODULE_DURAND
	max_equip_by_category = list(
		MECHA_L_ARM = 1,
		MECHA_R_ARM = 1,
		MECHA_UTILITY = 3,
		MECHA_POWER = 1,
		MECHA_ARMOR = 3,
	)

	/// Bool for energy shield on/off
	VAR_FINAL/defense_mode = FALSE
	/// Fake shield object we use as a way to redirect attacks off ourselves
	VAR_FINAL/obj/durand_shield/shield = null
	/// Is the shield currently switching modes?
	VAR_FINAL/switching = FALSE
	/// How much damage is converted to cell drain by active shielding?
	var/damage_to_charge_ratio = 0.067 * STANDARD_CELL_CHARGE // NON-MODULE CHANGE : Ratio increased by 10x
	/// Energy used to maintain active shielding passively
	var/passive_shield_drain = 0.01 * STANDARD_CELL_CHARGE

/datum/armor/mecha_durand
	melee = 40
	bullet = 35
	laser = 15
	energy = 10
	bomb = 20
	fire = 100
	acid = 100

/obj/vehicle/sealed/mecha/durand/Initialize(mapload)
	. = ..()
	shield = new /obj/durand_shield(loc, src, plane, layer, dir)
	RegisterSignal(src, COMSIG_MECHA_ACTION_TRIGGER, PROC_REF(relay))
	RegisterSignal(src, COMSIG_PROJECTILE_PREHIT, PROC_REF(prehit))


/obj/vehicle/sealed/mecha/durand/Destroy()
	if(shield)
		QDEL_NULL(shield)
	return ..()

/obj/vehicle/sealed/mecha/durand/generate_actions()
	. = ..()
	initialize_passenger_action_type(/datum/action/vehicle/sealed/mecha/mech_defense_mode)

/obj/vehicle/sealed/mecha/durand/process()
	. = ..()
	// Defence mode can only be on with a occupant so we check if one of them can toggle it and toggle
	if(defense_mode && !use_energy(passive_shield_drain))
		toggle_defense()

/obj/vehicle/sealed/mecha/durand/mob_exit(mob/M, silent = FALSE, randomstep = FALSE, forced = FALSE)
	if(defense_mode)
		var/datum/action/action = LAZYACCESSASSOC(occupant_actions, M, /datum/action/vehicle/sealed/mecha/mech_defense_mode)
		if(action)
			INVOKE_ASYNC(action, TYPE_PROC_REF(/datum/action, Trigger), FALSE)
	return ..()

//Redirects projectiles to the shield if defense_check decides they should be blocked and returns true.
/obj/vehicle/sealed/mecha/durand/proc/prehit(obj/projectile/source, list/signal_args)
	SIGNAL_HANDLER
	if(defense_check(source.loc) && shield)
		signal_args[2] = shield

/**Checks if defense mode is enabled, and if the attacker is standing in an area covered by the shield.
Expects a turf. Returns true if the attack should be blocked, false if not.*/
/obj/vehicle/sealed/mecha/durand/proc/defense_check(turf/aloc)
	if (!defense_mode || !shield || switching)
		return FALSE

	switch(dir)
		if (NORTH)
			return abs(x - aloc.x) <= (y - aloc.y) * -2
		if (SOUTH)
			return abs(x - aloc.x) <= (y - aloc.y) * 2
		if (EAST)
			return abs(y - aloc.y) <= (x - aloc.x) * -2
		if (WEST)
			return abs(y - aloc.y) <= (x - aloc.x) * 2

/obj/vehicle/sealed/mecha/durand/proc/toggle_defense(mob/living/user)
	if(!LAZYLEN(occupants))
		return

	if(switching && (user || !defense_mode)) // Allow force shutdowns during animation
		return

	if(!defense_mode && cell?.charge < 100) // If it's off, and we have less than 100 units of power
		if (user)
			balloon_alert(user, "insufficient power")
		return

	switching = TRUE
	defense_mode = !defense_mode

	if(user)
		balloon_alert(user, "shield [defense_mode ? "enabled" : "disabled"]")
		log_message("User has toggled defense mode -- now [defense_mode ? "enabled" : "disabled"].", LOG_MECHA)
	else
		log_message("defense mode state changed -- now [defense_mode ? "enabled" : "disabled"].", LOG_MECHA)

	for(var/mob/living/occupant as anything in occupants)
		var/datum/action/button = occupant_actions[occupant][/datum/action/vehicle/sealed/mecha/mech_defense_mode]
		button.button_icon_state = "mech_defense_mode_[defense_mode ? "on" : "off"]"
		button.build_all_button_icons()

	shield.set_light_on(defense_mode)

	if(defense_mode)
		shield.icon_state = "shield"
		flick("shield_raise", shield)
		playsound(src, 'sound/vehicles/mecha/mech_shield_raise.ogg', 50, FALSE)
	else
		shield.icon_state = "shield_null"
		flick("shield_drop", shield)
		playsound(src, 'sound/vehicles/mecha/mech_shield_drop.ogg', 50, FALSE)

	addtimer(VARSET_CALLBACK(src, switching, FALSE), 0.7 SECONDS) // Shield animation length

/obj/vehicle/sealed/mecha/durand/attack_generic(mob/user, damage_amount = 0, damage_type = BRUTE, damage_flag = 0, sound_effect = 1, armor_penetration = 0)
	if(defense_check(get_turf(user)))
		log_message("Attack absorbed by defense field. Attacker - [user].", LOG_MECHA, color="orange")
		return shield.attack_generic(user, damage_amount, damage_type, damage_flag, sound_effect, armor_penetration)
	return ..()

/obj/vehicle/sealed/mecha/durand/blob_act(obj/structure/blob/blob)
	if(!defense_check(get_turf(blob)))
		return ..()
	log_message("Attack by blob. Attacker - [blob].", LOG_MECHA, color="red")
	log_message("Attack absorbed by defense field.", LOG_MECHA, color="orange")
	return shield.blob_act(blob)

/obj/vehicle/sealed/mecha/durand/attackby(obj/item/weapon, mob/user as mob, list/modifiers, list/attack_modifiers)
	if(defense_check(get_turf(user)))
		log_message("Attack absorbed by defense field. Attacker - [user], with [weapon]", LOG_MECHA, color="orange")
		return shield.attackby(weapon, user, modifiers)
	return ..()

/obj/vehicle/sealed/mecha/durand/hitby(atom/movable/AM, skipcatch, hitpush, blocked, datum/thrownthing/throwingdatum)
	if(defense_check(get_turf(AM)))
		log_message("Impact with [AM] absorbed by defense field.", LOG_MECHA, color="orange")
		return shield.hitby(AM, skipcatch, hitpush, blocked, throwingdatum)
	return ..()

/datum/action/vehicle/sealed/mecha/mech_defense_mode
	name = "Toggle Shield"
	desc = "Toggle an energy shield that blocks all attacks from the faced direction at a heavy power cost."
	button_icon_state = "mech_defense_mode_off"

/datum/action/vehicle/sealed/mecha/mech_defense_mode/Trigger(trigger_flags, forced_state = FALSE)
	if(!owner || !chassis || !(owner in chassis.occupants))
		return
	SEND_SIGNAL(chassis, COMSIG_MECHA_ACTION_TRIGGER, owner, args) //Signal sent to the mech, to be handed to the shield. See durand.dm for more details

////////////////////////////
///// Shield processing ////
////////////////////////////

/**An object to take the hit for us when using the Durand's defense mode.
It is spawned in during the durand's initilization, and always stays on the same tile.
Normally invisible, until defense mode is actvated. When the durand detects an attack that should be blocked, the
attack is passed to the shield. The shield takes the damage, uses it to calculate charge cost, and then sets its
own integrity back to max. Shield is automatically dropped if we run out of power or the user gets out.*/

/obj/durand_shield //projectiles get passed to this when defense mode is enabled
	name = "defense grid"
	icon = 'icons/mob/effects/durand_shield.dmi'
	icon_state = "shield_null"
	pixel_z = 4
	max_integrity = 10000
	anchored = TRUE
	light_system = OVERLAY_LIGHT
	light_range = 2.8
	light_power = 1
	light_color = LIGHT_COLOR_FAINT_CYAN
	light_on = FALSE
	light_flags = LIGHT_ATTACHED
	vis_flags = VIS_INHERIT_DIR | VIS_INHERIT_LAYER | VIS_INHERIT_PLANE | VIS_INHERIT_ID
	resistance_flags = LAVA_PROOF | FIRE_PROOF | ACID_PROOF // The shield should not take damage from fire, lava, or acid; that's the mech's job.
	/// Our link back to the durand
	var/obj/vehicle/sealed/mecha/durand/chassis

/obj/durand_shield/Initialize(mapload, obj/vehicle/sealed/mecha/durand/chassis)
	. = ..()
	src.chassis = chassis

/obj/durand_shield/Destroy()
	if(chassis)
		chassis.shield = null
		chassis = null
	return ..()

/obj/durand_shield/proc/shield_glide_size_update(datum/source, target)
	SIGNAL_HANDLER
	glide_size = target

/**
 * Handles activating and deactivating the shield.
 *
 * This proc is called by a signal sent from the mech's action button and
 * relayed by the mech itself. The "forced" variable, `signal_args[1]`, will
 * skip the to-pilot text and is meant for when the shield is disabled by
 * means other than the action button (like running out of power).
 *
 * Arguments:
 * * source: the shield
 * * owner: mob that activated the shield
 * * signal_args: whether it's forced
 */
/obj/durand_shield/proc/activate(datum/source, mob/owner, list/signal_args)
	SIGNAL_HANDLER
	if(!LAZYLEN(chassis?.occupants))
		return
	if(switching && !signal_args[1])
		return
	if(!chassis.defense_mode && (!chassis.cell || chassis.cell.charge < 100)) //If it's off, and we have less than 100 units of power
		chassis.balloon_alert(owner, "insufficient power")
		return
	switching = TRUE
	chassis.defense_mode = !chassis.defense_mode
	if(!signal_args[1])
		chassis.balloon_alert(owner, "shield [chassis.defense_mode?"enabled":"disabled"]")
		chassis.log_message("User has toggled defense mode -- now [chassis.defense_mode?"enabled":"disabled"].", LOG_MECHA)
	else
		chassis.log_message("defense mode state changed -- now [chassis.defense_mode?"enabled":"disabled"].", LOG_MECHA)
	for(var/occupant in chassis.occupants)
		var/datum/action/button = chassis.occupant_actions[occupant][/datum/action/vehicle/sealed/mecha/mech_defense_mode]
		button.button_icon_state = "mech_defense_mode_[chassis.defense_mode ? "on" : "off"]"
		button.build_all_button_icons()

	set_light_on(chassis.defense_mode)

	if(chassis.defense_mode)
		SetInvisibility(INVISIBILITY_NONE, id=type)
		flick("shield_raise", src)
		playsound(src, 'sound/mecha/mech_shield_raise.ogg', 50, FALSE)
		icon_state = "shield"
		resetdir(chassis, dir, dir) // to set the plane for the shield properly when it's turned on
		RegisterSignal(chassis, COMSIG_ATOM_DIR_CHANGE, PROC_REF(resetdir))
	else
		flick("shield_drop", src)
		playsound(src, 'sound/mecha/mech_shield_drop.ogg', 50, FALSE)
		icon_state = "shield_null"
		addtimer(CALLBACK(src, PROC_REF(make_invisible)), 1 SECONDS, TIMER_UNIQUE|TIMER_OVERRIDE)
		UnregisterSignal(chassis, COMSIG_ATOM_DIR_CHANGE)
	switching = FALSE

/**
 * Sets invisibility to INVISIBILITY_MAXIMUM if defense mode is disabled
 *
 * We need invisibility set to higher than 25 for the shield to not appear
 * in the right-click context menu, but if we do it too early, we miss the
 * deactivate animation. Hense, timer and this proc.
 */
/obj/durand_shield/proc/make_invisible()
	if(!chassis.defense_mode)
		RemoveInvisibility(type)

/obj/durand_shield/proc/resetdir(datum/source, olddir, newdir)
	SIGNAL_HANDLER

	setDir(newdir)

/obj/durand_shield/take_damage(damage_amount, damage_type = BRUTE, damage_flag = "", sound_effect = TRUE, attack_dir, armour_penetration = 0)
	if(!chassis)
		qdel(src)
		return
	if(!chassis.defense_mode) //if defense mode is disabled, we're taking damage that we shouldn't be taking
		return
	. = ..()
	if(!.)
		return
	flick("shield_impact", src)
	if(!chassis.use_energy(. * chassis.damage_to_charge_ratio))
		chassis.cell?.charge = 0
		chassis.toggle_defense()
	atom_integrity = 10000

/obj/durand_shield/play_attack_sound()
	playsound(src, 'sound/mecha/mech_shield_deflect.ogg', 100, TRUE)

/obj/durand_shield/bullet_act()
	play_attack_sound()
	. = ..()
