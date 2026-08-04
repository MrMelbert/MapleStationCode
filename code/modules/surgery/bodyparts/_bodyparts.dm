/obj/item/bodypart
	name = "limb"
	desc = "Why is it detached..."
	abstract_type = /obj/item/bodypart
	force = 3
	throwforce = 3
	w_class = WEIGHT_CLASS_SMALL
	icon = 'icons/mob/human/bodyparts.dmi'
	icon_state = "" //Leave this blank! Bodyparts are built using overlays
	flags_1 = PREVENT_CONTENTS_EXPLOSION_1 //actually mindblowing
	/// The icon for Organic limbs using greyscale
	VAR_PROTECTED/icon_greyscale = DEFAULT_BODYPART_ICON_ORGANIC
	///The icon for non-greyscale limbs
	VAR_PROTECTED/icon_static = 'icons/mob/human/bodyparts.dmi'
	///The icon for husked limbs
	VAR_PROTECTED/icon_husk = 'icons/mob/human/bodyparts.dmi'
	///The icon for invisible limbs
	VAR_PROTECTED/icon_invisible = 'icons/mob/human/bodyparts.dmi'
	///The type of husk for building an iconstate
	var/husk_type = "humanoid"
	///The color to multiply the greyscaled husk sprites by. Can be null. Old husk sprite chest color is #A6A6A6
	var/husk_color = "#A6A6A6"
	/// The color to multiply the zombie husk sprites by.
	var/zombie_color = "#006009"

	layer = BELOW_MOB_LAYER //so it isn't hidden behind objects when on the floor
	grind_results = list(/datum/reagent/bone_dust = 10, /datum/reagent/consumable/liquidgibs = 5) // robotic bodyparts and chests/heads cannot be ground
	/// The mob that "owns" this limb
	/// DO NOT MODIFY DIRECTLY. Use update_owner()
	var/mob/living/carbon/owner

	/// If this limb can be scarred.
	var/scarrable = TRUE

	/**
	 * A bitfield of biological states, exclusively used to determine which wounds this limb will get,
	 * as well as how easily it will happen.
	 * Set to BIO_STANDARD_UNJOINTED because most species have both flesh bone and blood in their limbs.
	 */
	var/biological_state = BIO_STANDARD_UNJOINTED
	///A bitfield of bodytypes for surgery, and misc information
	var/bodytype = BODYTYPE_ORGANIC
	///A bitfield of bodyshapes for clothing and other sprite information
	var/bodyshape = BODYSHAPE_HUMANOID
	///Defines when a bodypart should not be changed. Example: BP_BLOCK_CHANGE_SPECIES prevents the limb from being overwritten on species gain
	var/change_exempt_flags = NONE
	///Random flags that describe this bodypart
	var/bodypart_flags = NONE

	///Whether the bodypart (and the owner) is husked.
	var/is_husked = NONE
	///Whether the bodypart (and the owner) is invisible through invisibleman trait.
	var/is_invisible = FALSE
	///The ID of a species used to generate the icon. Needs to match the icon_state portion in the limbs file!
	var/limb_id = SPECIES_HUMAN
	//Defines what sprite the limb should use if it is also sexually dimorphic.
	var/limb_gender = "m"
	///Is there a sprite difference between male and female?
	var/is_dimorphic = FALSE
	///The actual color a limb is drawn as, set by /proc/update_limb()
	var/draw_color //NEVER. EVER. EDIT THIS VALUE OUTSIDE OF UPDATE_LIMB. I WILL FIND YOU. It ruins the limb icon pipeline.
	///If this limb should have emissive overlays
	var/is_emissive = FALSE

	/// BODY_ZONE_CHEST, BODY_ZONE_L_ARM, etc , used for def_zone
	var/body_zone
	/// The body zone of this part in english ("chest", "left arm", etc) without the species attached to it
	var/plaintext_zone
	var/aux_zone // used for hands
	var/aux_layer
	/// bitflag used to check which clothes cover this bodypart
	var/body_part
	/// List of obj/item's embedded inside us. Managed by embedded components, do not modify directly
	var/list/embedded_objects = list()
	/// are we a hand? if so, which one!
	var/held_index = 0

	// Limb disabling variables
	///Whether it is possible for the limb to be disabled whatsoever. TRUE means that it is possible.
	var/can_be_disabled = FALSE //Defaults to FALSE, as only human limbs can be disabled, and only the appendages.
	///Controls if the limb is disabled. TRUE means it is disabled (similar to being removed, but still present for the sake of targeted interactions).
	var/bodypart_disabled = FALSE
	///Handles limb disabling by damage. If 0 (0%), a limb can't be disabled via damage. If 1 (100%), it is disabled at max limb damage. Anything between is the percentage of damage against maximum limb damage needed to disable the limb.
	var/disabling_threshold_percentage = 0

	// Damage variables
	///The current amount of brute damage the limb has
	var/brute_dam = 0
	///The current amount of burn damage the limb has
	var/burn_dam = 0
	///The maximum brute OR burn damage a bodypart can take. Once we hit this cap, no more damage of either type!
	var/max_damage = 0

	//Used in determining overlays for limb damage states. As the mob receives more burn/brute damage, their limbs update to reflect.
	var/brutestate = 0
	var/burnstate = 0

	//Multiplicative damage modifiers
	/// Brute damage gets multiplied by this on receive_damage()
	var/brute_modifier = 1
	/// Burn damage gets multiplied by this on receive_damage()
	var/burn_modifier = 1

	//Coloring and proper item icon update
	var/skin_tone = ""
	var/species_color = ""
	///Limbs need this information as a back-up incase they are generated outside of a carbon (limbgrower)
	var/should_draw_greyscale = TRUE
	///An "override" color that can be applied to ANY limb, greyscale or not.
	var/variable_color = ""
	/// Color of the damage overlay
	var/damage_color = COLOR_BLOOD

	var/px_x = 0
	var/px_y = 0

	///the type of damage overlay (if any) to use when this bodypart is bruised/burned.
	var/dmg_overlay_type = "human"
	/// If we're bleeding, which icon are we displaying on this part
	var/bleed_overlay_icon

	//Damage messages used by help_shake_act()
	var/light_brute_msg = "bruised and feels sore"
	var/medium_brute_msg = "battered"
	var/heavy_brute_msg = "mangled"

	var/light_burn_msg = "red and feels numb"
	var/medium_burn_msg = "blistered"
	var/heavy_burn_msg = "like its peeling away"

	//Damage messages used by examine(). the desc that is most common accross all bodyparts gets shown
	var/list/damage_examines = list(
		BRUTE = DEFAULT_BRUTE_EXAMINE_TEXT,
		BURN = DEFAULT_BURN_EXAMINE_TEXT,
	)

	// Wounds related variables
	/// The wounds currently afflicting this body part
	var/list/wounds

	/// The scars currently afflicting this body part
	var/list/scars
	/// Our current stored wound damage multiplier
	var/wound_damage_multiplier = 1

	/// This number is subtracted from all wound rolls on this bodypart, higher numbers mean more defense, negative means easier to wound
	var/wound_resistance = 0
	/// This number is a multiplier applied on incoming "effective damage" for wound calculations.
	var/wound_modifier = 1
	/// When this bodypart hits max damage, this number is added to all wound rolls. Obviously only relevant for bodyparts that have damage caps.
	var/disabled_wound_penalty = 15

	/// A hat won't cover your face, but a shirt covering your chest will cover your... you know, chest
	var/scars_covered_by_clothes = TRUE
	/// So we know if we need to scream if this limb hits max damage
	var/last_maxed
	/// Our current bleed rate. Cached, update with refresh_bleed_rate()
	var/cached_bleed_rate = 0
	/// How much generic bleedstacks we have on this bodypart
	var/generic_bleedstacks = 0
	/// If something is currently grasping this bodypart and trying to staunch bleeding (see [/obj/item/hand_item/self_grasp])
	var/obj/item/hand_item/self_grasp/grasped_by
	/// Lazylist of category to item applied to this limb
	var/list/applied_items

	///A list of all bodypart overlays to draw
	var/list/bodypart_overlays
	///A list of all bodypart textures to apply
	var/list/bodypart_textures

	/// Type of an attack from this limb does. Arms will do punches, Legs for kicks, and head for bites. (TO ADD: tactical chestbumps)
	var/attack_type = BRUTE
	/// the verbs used for an unarmed attack when using this limb, such as arm.unarmed_attack_verbs = list("punch")
	var/list/unarmed_attack_verbs = list("bump")
	/// if we have a special attack verb for hitting someone who is grappled by us, it goes here.
	var/grappled_attack_verb
	/// what visual effect is used when this limb is used to strike someone.
	var/unarmed_attack_effect = ATTACK_EFFECT_PUNCH
	/// Sounds when this bodypart is used in an umarmed attack
	var/sound/unarmed_attack_sound = 'sound/weapons/punch1.ogg'
	var/sound/unarmed_miss_sound = 'sound/weapons/punchmiss.ogg'
	///Lowest possible punch damage this bodypart can give. If this is set to 0, unarmed attacks will always miss.
	var/unarmed_damage_low = 1
	///Highest possible punch damage this bodypart can ive.
	var/unarmed_damage_high = 1
	///Determines the accuracy bonus, armor penetration and knockdown probability.
	var/unarmed_effectiveness = 10

	/// Traits that are given to the holder of the part. This does not update automatically on life(), only when the organs are initially generated or inserted!
	var/list/bodypart_traits
	/// The name of the trait source that the organ gives. Should not be altered during the events of gameplay, and will cause problems if it is.
	var/bodypart_trait_source = BODYPART_TRAIT
	/// List of the above datums which have actually been instantiated, managed automatically
	var/list/feature_offsets = list()

	/// In the case we dont have dismemberable features, or literally cant get wounds, we will use this percent to determine when we can be dismembered.
	/// Compared to our ABSOLUTE maximum. Stored in decimal; 0.8 = 80%.
	var/hp_percent_to_dismemberable = 0.66
	/// If true, we will use [hp_percent_to_dismemberable] even if we are dismemberable via wounds. Useful for things with extreme wound resistance.
	var/dismember_by_hp = FALSE
	/// get_damage() / total_damage must surpass this to allow our limb to be disabled, even temporarily, by an EMP.
	var/robotic_emp_paralyze_damage_percent_threshold = 0.3
	/// A potential texturing overlay to put on the limb
	var/datum/bodypart_texture/texture_bodypart_overlay
	/// What state is the bodypart in for determining surgery availability
	VAR_FINAL/surgery_state = NONE
	/// Typepath of this limb as a stump
	var/stump_typepath

/obj/item/bodypart/apply_fantasy_bonuses(bonus)
	. = ..()
	unarmed_damage_low = modify_fantasy_variable("unarmed_damage_low", unarmed_damage_low, bonus, minimum = 1)
	unarmed_damage_high = modify_fantasy_variable("unarmed_damage_high", unarmed_damage_high, bonus, minimum = 1)
	brute_modifier = modify_fantasy_variable("brute_modifier", brute_modifier, bonus * 0.02, minimum = 0.7)
	burn_modifier = modify_fantasy_variable("burn_modifier", burn_modifier, bonus * 0.02, minimum = 0.7)
	wound_resistance = modify_fantasy_variable("wound_resistance", wound_resistance, bonus)

/obj/item/bodypart/remove_fantasy_bonuses(bonus)
	unarmed_damage_low = reset_fantasy_variable("unarmed_damage_low", unarmed_damage_low)
	unarmed_damage_high = reset_fantasy_variable("unarmed_damage_high", unarmed_damage_high)
	brute_modifier = reset_fantasy_variable("brute_modifier", brute_modifier)
	burn_modifier = reset_fantasy_variable("burn_modifier", burn_modifier)
	wound_resistance = reset_fantasy_variable("wound_resistance", wound_resistance)
	return ..()

/obj/item/bodypart/Initialize(mapload)
	. = ..()
	if(can_be_disabled)
		RegisterSignal(src, SIGNAL_ADDTRAIT(TRAIT_PARALYSIS), PROC_REF(on_paralysis_trait_gain))
		RegisterSignal(src, SIGNAL_REMOVETRAIT(TRAIT_PARALYSIS), PROC_REF(on_paralysis_trait_loss))

	RegisterSignal(src, COMSIG_ATOM_RESTYLE, PROC_REF(on_attempt_feature_restyle))

	if(texture_bodypart_overlay)
		texture_bodypart_overlay = new texture_bodypart_overlay()
		add_bodypart_overlay(texture_bodypart_overlay, update = FALSE)

	if(!IS_ORGANIC_LIMB(src))
		grind_results = null

	var/innate_state = NONE
	if(!LIMB_HAS_SKIN(src))
		innate_state |= SKINLESS_SURGERY_STATES
	if(!LIMB_HAS_BONES(src))
		innate_state |= BONELESS_SURGERY_STATES
	if(!LIMB_HAS_VESSELS(src))
		innate_state |= VESSELLESS_SURGERY_STATES
	if(innate_state)
		add_surgical_state(innate_state)

	name = "[limb_id] [parse_zone(body_zone)]"
	update_limb(TRUE)
	update_icon_dropped()
	refresh_bleed_rate()

/obj/item/bodypart/Destroy()
	if(!QDELETED(owner))
		forced_removal(special = FALSE, dismembered = TRUE, move_to_floor = FALSE)
		update_owner(null)
	for(var/wound in wounds)
		qdel(wound) // wounds is a lazylist, and each wound removes itself from it on deletion.
	if(length(wounds))
		stack_trace("[type] qdeleted with [length(wounds)] uncleared wounds")
		wounds.Cut()

	owner = null

	QDEL_LIST_ASSOC_VAL(applied_items)
	QDEL_LAZYLIST(scars)

	// Overlays and textures may be owned by something else like a status effect,
	// so we'll just remove them all rather than delete them
	// Worst case scenario they'll just get swept up by GC and which is fine
	for(var/datum/bodypart_overlay/remaining_overlay in bodypart_overlays)
		remove_bodypart_overlay(remaining_overlay, update = FALSE)
	for(var/datum/bodypart_texture/remaining_texture in bodypart_textures)
		remove_bodypart_texture(remaining_texture, update = FALSE)

	for(var/atom/movable/movable in contents)
		qdel(movable)

	QDEL_LIST_ASSOC_VAL(feature_offsets)

	return ..()

/obj/item/bodypart/dump_harddel_info()
	var/list/all_part_info = list()
	for(var/obj/item/organ/organ in src)
		all_part_info += "| [organ]: [organ.dump_harddel_info()]"

	return "Owner: [owner || "null"] [jointext(all_part_info, "")]"

/obj/item/bodypart/ex_act(severity, target)
	if(owner) //trust me bro you dont want this
		return FALSE
	return  ..()

/obj/item/bodypart/proc/on_forced_removal(atom/old_loc, dir, forced, list/old_locs)
	SIGNAL_HANDLER

	forced_removal(special = FALSE, dismembered = TRUE, move_to_floor = FALSE)

/// In-case someone, somehow only teleports someones limb
/obj/item/bodypart/proc/forced_removal(special, dismembered, move_to_floor)
	drop_limb(special, dismembered, move_to_floor)

	update_icon_dropped()

/obj/item/bodypart/examine(mob/user)
	SHOULD_CALL_PARENT(TRUE)

	. = ..()
	if(brute_dam > DAMAGE_PRECISION)
		. += span_warning("This limb has [brute_dam > 30 ? "severe" : "minor"] bruising.")
	if(burn_dam > DAMAGE_PRECISION)
		. += span_warning("This limb has [burn_dam > 30 ? "severe" : "minor"] burns.")

	for(var/datum/wound/wound as anything in wounds)
		var/wound_desc = wound.get_limb_examine_description()
		if(wound_desc)
			. += wound_desc

/**
 * Called when a bodypart is checked for injuries.
 */
/obj/item/bodypart/proc/check_for_injuries(mob/living/carbon/human/examiner)

	var/list/check_list = list()
	var/list/limb_damage = list(BRUTE = brute_dam, BURN = burn_dam)

	SEND_SIGNAL(src, COMSIG_BODYPART_CHECKED_FOR_INJURY, examiner, check_list, limb_damage)
	SEND_SIGNAL(examiner, COMSIG_CARBON_CHECKING_BODYPART, src, check_list, limb_damage)

	var/shown_brute = limb_damage[BRUTE]
	var/shown_burn = limb_damage[BURN]
	var/status = ""
	var/self_aware = owner == examiner && HAS_TRAIT(examiner, TRAIT_SELF_AWARE)

	if(self_aware)
		if(!shown_brute && !shown_burn)
			status = "no damage"
		else
			status = "[shown_brute] brute damage and [shown_burn] burn damage"

	else
		if(shown_brute > (max_damage * 0.8))
			status += heavy_brute_msg
		else if(shown_brute > (max_damage * 0.4))
			status += medium_brute_msg
		else if(shown_brute > DAMAGE_PRECISION)
			status += light_brute_msg

		if(shown_brute > DAMAGE_PRECISION && shown_burn > DAMAGE_PRECISION)
			status += " and "

		if(shown_burn > (max_damage * 0.8))
			status += heavy_burn_msg
		else if(shown_burn > (max_damage * 0.2))
			status += medium_burn_msg
		else if(shown_burn > DAMAGE_PRECISION)
			status += light_burn_msg

		if(status == "")
			status = "OK"

	var/no_damage
	if(status == "OK" || status == "no damage")
		no_damage = TRUE

	var/is_disabled = ""
	if(bodypart_disabled)
		is_disabled = " is disabled"
		if(no_damage)
			is_disabled += " but otherwise"
		else
			is_disabled += " and"

	check_list += "<span class='[no_damage ? "notice" : "warning"]'>Your [plaintext_zone][is_disabled][self_aware ? " has " : " looks "][status].</span>"

	var/list/covering = owner.get_clothing_on_part(src)
	// if we have multiple clothing items covering the part,
	// ensure jumpsuits are index 1 so that they are prioritized in wound descriptions
	for(var/obj/item/clothing/under/clothing in covering)
		if(clothing != covering[1])
			covering.Remove(clothing)
			covering.Insert(1, clothing)

	var/medical_skill = examiner.get_highest_skill_level(list(/datum/skill/first_aid, /datum/skill/surgery))
	for(var/obj/item/organ/organ in src)
		if(organ.organ_flags & ORGAN_HIDDEN)
			continue
		var/feeling = organ.feel_for_damage(self_aware, medical_skill)
		if(feeling)
			check_list += "\t[feeling]"

	for(var/datum/wound/wound as anything in wounds)
		var/wound_desc = wound.get_self_check_description(self_aware, medical_skill, covering)
		if(wound_desc)
			check_list += "\t[wound_desc]"

	var/surgery_check = get_surgery_self_check()
	if(surgery_check)
		check_list += "\t[surgery_check]"

	for(var/obj/item/embedded_thing as anything in embedded_objects)
		if(embedded_thing.get_embed().stealthy_embed)
			continue
		var/harmless = embedded_thing.is_embed_harmless()
		var/stuck_wordage = harmless ? "stuck to" : "embedded in"
		var/span_to_use = harmless ? "notice" : "boldwarning"
		check_list += "\t<span class='[span_to_use]'><a href='byond://?src=[REF(examiner)];embedded_object=[REF(embedded_thing)];embedded_limb=[REF(src)]'>There is [icon2html(embedded_thing, examiner)] \a [embedded_thing] [stuck_wordage] your [plaintext_zone]!</a></span>"

	var/obj/item/stack/medical/wrap/current_gauze = LAZYACCESS(applied_items, LIMB_ITEM_GAUZE)
	var/obj/item/tourniquet/current_tourniquet = LAZYACCESS(applied_items, LIMB_ITEM_TOURNIQUET)
	if(current_tourniquet || current_gauze)
		if(current_tourniquet)
			var/tourniquet_href = "<a href='byond://?src=[REF(owner)];remove_tourniquet=[REF(src)]'>[icon2html(current_tourniquet, examiner)] \a [current_tourniquet]</a>"
			var/tourniquet_text = "\tThere is [tourniquet_href] tightly secured around [body_zone == BODY_ZONE_HEAD ? "your neck!" : "it."]"
			if(body_zone == BODY_ZONE_HEAD)
				check_list += span_boldwarning(tourniquet_text)
			else
				check_list += span_warning(tourniquet_text)
		if(current_gauze)
			check_list += span_notice("\tThere is some <a href='byond://?src=[REF(examiner)];gauze_limb=[REF(src)]'>[current_gauze.name]</a> wrapped around it.")

	else if(can_bleed())
		var/bleed_text = ""
		switch(cached_bleed_rate)
			if(0.2 to 1)
				bleed_text = span_warning("It's lightly bleeding.")
			if(1 to 2)
				bleed_text = span_warning("It's bleeding.")
			if(3 to 4)
				bleed_text = span_warning("It's bleeding heavily!")
			if(4 to INFINITY)
				bleed_text = span_warning("It's bleeding profusely!")

		if(bleed_text)
			check_list += "\t[span_tooltip("You are loosing blood. You should wrap your limb in gauze \
				or apply pressure to it by grabbing yourself (while targeting the limb) to stem the flow.", bleed_text)]"

	// NON-MODULE CHANGE
	if(CAN_FEEL_PAIN(owner)) // haha you thought
		switch(get_modified_pain())
			if(10 to 40)
				check_list += "\t[span_danger("It's experiencing mild pain \
					and [last_received_pain_type == BURN ? "burns" : "hurts"] to the touch.")]"

			if(40 to 100)
				check_list += "\t[span_warning("It's experiencing moderate pain \
					and [last_received_pain_type == BURN ? "burns" : "hurts"] to the touch!")]"

			if(100 to INFINITY)
				check_list += "\t[span_boldwarning("It's experiencing severe pain \
					and [last_received_pain_type == BURN ? "burns" : "hurts"] to the touch!")]"

	return jointext(check_list, "<br>")

/// Returns surgery self-check information for this bodypart
/obj/item/bodypart/proc/get_surgery_self_check()
	var/list/surgery_message = list()
	var/reported_state = surgery_state
	if(!LIMB_HAS_SKIN(src))
		reported_state &= ~SKINLESS_SURGERY_STATES
	if(!LIMB_HAS_BONES(src))
		reported_state &= ~BONELESS_SURGERY_STATES
	if(!LIMB_HAS_VESSELS(src))
		reported_state &= ~VESSELLESS_SURGERY_STATES

	if(HAS_SURGERY_STATE(reported_state, SURGERY_SKIN_CUT))
		surgery_message += "skin has been incised"
	if(HAS_SURGERY_STATE(reported_state, SURGERY_SKIN_OPEN))
		surgery_message += "skin is opened"

	// We can only see these if the skin is open
	// And we check the real state rather than reported_state
	if(LIMB_HAS_ANY_SURGERY_STATE(src, ALL_SURGERY_SKIN_STATES))
		if(HAS_SURGERY_STATE(reported_state, SURGERY_VESSELS_UNCLAMPED))
			surgery_message += "blood vessels are unclamped and bleeding"
		if(HAS_SURGERY_STATE(reported_state, SURGERY_VESSELS_CLAMPED))
			surgery_message += "blood vessels are clamped shut"
		if(HAS_SURGERY_STATE(reported_state, SURGERY_ORGANS_CUT))
			surgery_message += "organs have been incised"
		if(HAS_SURGERY_STATE(reported_state, SURGERY_BONE_SAWED))
			surgery_message += "bones have been sawed apart"
		if(HAS_SURGERY_STATE(reported_state, SURGERY_BONE_DRILLED))
			surgery_message += "bones have been drilled through"

	if(HAS_SURGERY_STATE(reported_state, SURGERY_PROSTHETIC_UNSECURED))
		surgery_message += "prosthetic item is unsecured"
	if(HAS_SURGERY_STATE(reported_state, SURGERY_PLASTIC_APPLIED))
		surgery_message += "got a layer of plastic applied to it"
	if(HAS_SURGERY_STATE(reported_state, SURGERY_CAVITY_WIDENED))
		surgery_message += "chest cavity is wide open"

	if(length(surgery_message))
		return span_tooltip("Your limb is undergoing surgery. If no doctors are around, \
			you could suture or cauterize yourself to cancel it.", span_warning("Its [english_list(surgery_message)]!"))
	return ""

/// Returns surgery examine information for this bodypart
/obj/item/bodypart/proc/get_surgery_examine()
	var/t_his = owner.p_their()
	var/t_His = owner.p_Their()
	var/single_message = ""
	var/list/sub_messages = list()
	var/reported_state = surgery_state
	if(!LIMB_HAS_SKIN(src))
		reported_state &= ~SKINLESS_SURGERY_STATES
	if(!LIMB_HAS_BONES(src))
		reported_state &= ~BONELESS_SURGERY_STATES
	if(!LIMB_HAS_VESSELS(src))
		reported_state &= ~VESSELLESS_SURGERY_STATES

	if(HAS_SURGERY_STATE(reported_state, SURGERY_SKIN_CUT))
		sub_messages += "skin has been incised"
		single_message = "The skin on [t_his] [plaintext_zone] has been incised."
	if(HAS_SURGERY_STATE(reported_state, SURGERY_SKIN_OPEN))
		sub_messages += "skin is opened"
		single_message = "The skin on [t_his] [plaintext_zone] is opened."

	// We can only see these if the skin is open
	// And we check the real state rather than reported_state
	if(LIMB_HAS_ANY_SURGERY_STATE(src, ALL_SURGERY_SKIN_STATES))
		if(HAS_SURGERY_STATE(reported_state, SURGERY_VESSELS_UNCLAMPED))
			sub_messages += "blood vessels are unclamped[cached_bleed_rate ? " and bleeding" : ""]"
			single_message = "The blood vessels in [t_his] [plaintext_zone] are unclamped[cached_bleed_rate ? " and bleeding!" : "."]"
		if(HAS_SURGERY_STATE(reported_state, SURGERY_VESSELS_CLAMPED))
			sub_messages += "blood vessels are clamped shut"
			single_message = "The blood vessels in [t_his] [plaintext_zone] are clamped shut."
		if(HAS_SURGERY_STATE(reported_state, SURGERY_ORGANS_CUT))
			sub_messages += "the organs within have been incised"
			single_message = "The organs in [t_his] [plaintext_zone] have been incised."
		if(HAS_SURGERY_STATE(reported_state, SURGERY_BONE_SAWED))
			sub_messages += "the bones within have been sawed apart"
			single_message = "The bones in [t_his] [plaintext_zone] have been sawed apart."
		if(HAS_SURGERY_STATE(reported_state, SURGERY_BONE_DRILLED))
			sub_messages += "the bones within have been drilled through"
			single_message = "The bones in [t_his] [plaintext_zone] have been drilled through."

	if(HAS_SURGERY_STATE(reported_state, SURGERY_PROSTHETIC_UNSECURED))
		sub_messages += "prosthetic item is unsecured"
		single_message = "[t_His] [plaintext_zone] is unsecured and loose!"
	if(HAS_SURGERY_STATE(reported_state, SURGERY_PLASTIC_APPLIED))
		sub_messages += "got a layer of plastic applied to it"
		single_message = "A layer of plastic has been applied to [t_his] [plaintext_zone]."
	if(HAS_SURGERY_STATE(reported_state, SURGERY_CAVITY_WIDENED))
		sub_messages += "the chest cavity is wide open"
		single_message = "[t_His] chest cavity is wide open!"

	if(length(sub_messages) >= 2)
		return span_danger("[t_His] [plaintext_zone]'s [english_list(sub_messages)].")
	if(single_message)
		return span_danger(single_message)
	return ""

/obj/item/bodypart/blob_act()
	receive_damage(max_damage, wound_bonus = CANT_WOUND)

/obj/item/bodypart/proc/can_manually_attach(mob/living/carbon/attach_to)
	if(attach_to.get_bodypart(body_zone))
		return FALSE
	if(HAS_TRAIT(attach_to, TRAIT_LIMBATTACHMENT))
		return TRUE
	if(HAS_TRAIT(src, TRAIT_EASY_ATTACH))
		return TRUE
	if(HAS_TRAIT(attach_to, TRAIT_ROBOTIC_LIMBATTACHMENT) && (bodytype & BODYTYPE_ROBOTIC))
		return TRUE
	return FALSE

/obj/item/bodypart/attack(mob/living/carbon/victim, mob/user)
	SHOULD_CALL_PARENT(TRUE)
	// NON-MODULE CHANGE START
	if(can_manually_attach(victim))
		user.temporarilyRemoveItemFromInventory(src, TRUE)
		if(!try_attach_limb(victim))
			to_chat(user, span_warning("[victim]'s body rejects [src]!"))
			forceMove(victim.loc)
			return
		if(check_for_frankenstein(victim))
			bodypart_flags |= BODYPART_IMPLANTED
		if(victim == user)
			victim.visible_message(span_warning("[victim] jams [src] into [victim.p_their()] empty socket!"),\
			span_notice("You force [src] into your empty socket, and it locks into place!"))
		else
			victim.visible_message(span_warning("[user] jams [src] into [victim]'s empty socket!"),\
			span_notice("[user] forces [src] into your empty socket, and it locks into place!"))
		return
	// NON-MODULE CHANGE END
	return ..()

/obj/item/bodypart/attackby(obj/item/weapon, mob/user, list/modifiers, list/attack_modifiers)
	SHOULD_CALL_PARENT(TRUE)

	if(weapon.get_sharpness())
		add_fingerprint(user)
		if(!contents.len)
			to_chat(user, span_warning("There is nothing left inside [src]!"))
			return
		playsound(loc, 'sound/weapons/slice.ogg', 50, TRUE, -1)
		user.visible_message(span_warning("[user] begins to cut open [src]."),\
			span_notice("You begin to cut open [src]..."))
		if(do_after(user, 5.4 SECONDS, target = src))
			drop_organs(user, TRUE)
	else
		return ..()

/obj/item/bodypart/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum)
	SHOULD_CALL_PARENT(TRUE)

	..()
	if(IS_ORGANIC_LIMB(src))
		playsound(get_turf(src), 'sound/misc/splort.ogg', 50, TRUE, -1)
	pixel_x = rand(-3, 3)
	pixel_y = rand(-3, 3)

//empties the bodypart from its organs and other things inside it
/obj/item/bodypart/proc/drop_organs(mob/user, violent_removal)
	SHOULD_CALL_PARENT(TRUE)

	var/atom/drop_loc = drop_location()
	var/play_sfx = FALSE

	for(var/obj/item/organ/bodypart_organ in contents)
		if(bodypart_organ.organ_flags & ORGAN_UNREMOVABLE)
			continue
		if(violent_removal)
			bodypart_organ.apply_organ_damage(bodypart_organ.maxHealth * 0.5)
		if(owner)
			bodypart_organ.Remove(bodypart_organ.owner)
		else if(!bodypart_organ.bodypart_remove(src))
			continue

		if(drop_loc) //can be null if being deleted
			bodypart_organ.forceMove(get_turf(drop_loc))
			play_sfx = TRUE

	if(drop_loc) //can be null during deletion
		for(var/atom/movable/movable as anything in src)
			movable.forceMove(drop_loc)
			play_sfx = TRUE

	if(play_sfx && IS_ORGANIC_LIMB(src))
		playsound(drop_loc, 'sound/misc/splort.ogg', 50, TRUE, -1)

	update_icon_dropped()

//Return TRUE to get whatever mob this is in to update health.
/obj/item/bodypart/proc/on_life(seconds_per_tick, times_fired)
	SHOULD_CALL_PARENT(TRUE)

	if((biological_state & BIOSTATE_HAS_VESSELS) && (HAS_SURGERY_STATE(surgery_state, SURGERY_VESSELS_CLAMPED|SURGERY_VESSELS_UNCLAMPED)))
		seep_gauze((HAS_SURGERY_STATE(surgery_state, SURGERY_VESSELS_UNCLAMPED) ? UNCLAMPED_VESSELS_BLEEDING : CLAMPED_VESSELS_BLEEDING) * 0.33 * seconds_per_tick)

/**
 * #receive_damage
 *
 * called when a bodypart is taking damage
 * Damage will not exceed max_damage using this proc, and negative damage cannot be used to heal
 * Returns TRUE if damage icon states changes
 *
 * Args:
 * * brute - The amount of brute damage dealt.
 * * burn - The amount of burn damage dealt.
 * * blocked - The amount of damage blocked by armor.
 * * update_health - Whether to update the owner's health from receiving the hit.
 * * required_bodytype - A bodytype flag requirement to get this damage (ex: BODYTYPE_ORGANIC)
 * * wound_bonus - Additional bonus chance to get a wound.
 * * bare_wound_bonus - Additional bonus chance to get a wound if the bodypart is naked.
 * * sharpness - Flag on whether the attack is edged or pointy
 * * attack_direction - The direction the bodypart is attacked from, used to send blood flying in the opposite direction.
 * * damage_source - The source of damage, typically a weapon.
 */
/obj/item/bodypart/proc/receive_damage(brute = 0, burn = 0, blocked = 0, updating_health = TRUE, forced = FALSE, required_bodytype = null, wound_bonus = 0, bare_wound_bonus = 0, sharpness = NONE, attack_direction = null, damage_source)
	SHOULD_CALL_PARENT(TRUE)

	var/hit_percent = forced ? 1 : (100-blocked)/100
	if((brute <= 0 && burn <= 0) || hit_percent <= 0)
		return FALSE
	if (!forced)
		if(!isnull(owner))
			if (owner.status_flags & GODMODE)
				return FALSE
			if (SEND_SIGNAL(owner, COMSIG_CARBON_LIMB_DAMAGED, src, brute, burn) & COMPONENT_PREVENT_LIMB_DAMAGE)
				return FALSE
		if(required_bodytype && !(bodytype & required_bodytype))
			return FALSE

	brute = round(max(brute * hit_percent * brute_modifier, 0), DAMAGE_PRECISION)
	burn = round(max(burn * hit_percent * burn_modifier, 0), DAMAGE_PRECISION)

	if(brute <= 0 && burn <= 0)
		return FALSE

	brute *= wound_damage_multiplier
	burn *= wound_damage_multiplier

	// START WOUND HANDLING

	// what kind of wounds we're gonna roll for, take the greater between brute and burn, then if it's brute, we subdivide based on sharpness
	var/wounding_type = (brute > burn ? WOUND_BLUNT : WOUND_BURN)
	var/wounding_dmg = max(brute, burn) * wound_modifier

	check_wounding(wounding_type, wounding_dmg, wound_bonus, bare_wound_bonus, attack_direction, damage_source, sharpness)

	for(var/datum/wound/iter_wound as anything in wounds)
		iter_wound.receive_damage(wounding_type, wounding_dmg, wound_bonus, attack_direction, damage_source)

	// END WOUND HANDLING

	//back to our regularly scheduled program, we now actually apply damage if there's room below limb damage cap
	var/can_inflict = max_damage - get_damage()
	var/total_damage = brute + burn
	if(total_damage > can_inflict && total_damage > 0) // TODO: the second part of this check should be removed once disabling is all done
		var/new_brute = round(brute * (can_inflict / total_damage), DAMAGE_PRECISION)
		var/new_burn = round(burn * (can_inflict / total_damage), DAMAGE_PRECISION)
		// going over the limb limit causes direct shock
		owner?.adjust_traumatic_shock(max(0.5, (brute + burn - new_brute - new_burn) * 0.5))
		// and now update these values to reflect the new damage
		brute = new_brute
		burn = new_burn
		total_damage = brute + burn

	// if we're not doing any damage (now), we don't need to do anything else
	if(total_damage <= 0)
		return FALSE
	if(brute)
		set_brute_dam(brute_dam + brute)
	if(burn)
		set_burn_dam(burn_dam + burn)
	if(can_be_disabled)
		update_disabled()
	if(updating_health)
		owner?.updatehealth()
	return update_bodypart_damage_state()

/// Returns a bitflag using ANATOMY_EXTERIOR or ANATOMY_INTERIOR. Used to determine if we as a whole have a interior or exterior biostate, or both.
/obj/item/bodypart/proc/get_bio_state_status()
	SHOULD_BE_PURE(TRUE)

	var/bio_status = NONE

	for (var/state as anything in GLOB.bio_state_anatomy)
		var/flag = text2num(state)
		if (!(biological_state & flag))
			continue

		var/value = GLOB.bio_state_anatomy[state]
		if (value & ANATOMY_EXTERIOR)
			bio_status |= ANATOMY_EXTERIOR
		if (value & ANATOMY_INTERIOR)
			bio_status |= ANATOMY_INTERIOR

		if ((bio_status & ANATOMY_EXTERIOR_AND_INTERIOR) == ANATOMY_EXTERIOR_AND_INTERIOR)
			break

	return bio_status

/// Returns if our current mangling status allows us to be dismembered. Requires both no exterior/mangled exterior and no interior/mangled interior.
/**
 * Checks if the bodypart is in a state ready to be dismembered
 *
 * Differs from can_dismember in that this says "we can be dismembered, just not right now"
 */
/obj/item/bodypart/proc/in_dismemberable_state()
	SHOULD_BE_PURE(TRUE)

	var/mangled_state = get_mangled_state()
	var/bio_status = get_bio_state_status()

	var/has_exterior = (bio_status & ANATOMY_EXTERIOR)
	var/has_interior = (bio_status & ANATOMY_INTERIOR)

	var/exterior_ready_to_dismember = (!has_exterior || (mangled_state & BODYPART_MANGLED_EXTERIOR))
	var/interior_ready_to_dismember = (!has_interior || (mangled_state & BODYPART_MANGLED_INTERIOR))
	if(exterior_ready_to_dismember && interior_ready_to_dismember)
		return TRUE
	if(!dismember_by_hp)
		return FALSE

	// beyond this point, basically we're checking
	// "we aren't currently wounded, but theoretically if we were... would we be dismembered by this point?"
	var/interior_mangleable = FALSE
	var/exterior_mangleable = FALSE
	// we need to check if gaining any wound would cause us to be dismembered
	for(var/datum/wound/wound_type as anything in GLOB.all_wound_pregen_data)
		var/datum/wound_pregen_data/pregen_data = GLOB.all_wound_pregen_data[wound_type]
		if(!pregen_data.can_be_applied_to(src, random_roll = TRUE)) // we only consider randoms because non-randoms are usually really specific
			continue
		if(initial(pregen_data.wound_path_to_generate.wound_flags) & MANGLES_EXTERIOR)
			interior_mangleable = TRUE
		if(initial(pregen_data.wound_path_to_generate.wound_flags) & MANGLES_INTERIOR)
			exterior_mangleable = TRUE

		if(exterior_mangleable && interior_mangleable)
			break

	if(interior_mangleable || (exterior_mangleable && has_interior))
		return (get_damage() / max_damage) >= hp_percent_to_dismemberable

	return FALSE

//Heals brute and burn damage for the organ. Returns 1 if the damage-icon states changed at all.
//Damage cannot go below zero.
//Cannot remove negative damage (i.e. apply damage)
/obj/item/bodypart/proc/heal_damage(brute, burn, updating_health = TRUE, forced = FALSE, required_bodytype)
	SHOULD_CALL_PARENT(TRUE)

	if(!forced && required_bodytype && !(bodytype & required_bodytype)) //So we can only heal certain kinds of limbs, ie robotic vs organic.
		return

	if(brute)
		set_brute_dam(round(max(brute_dam - brute, 0), DAMAGE_PRECISION))
	if(burn)
		set_burn_dam(round(max(burn_dam - burn, 0), DAMAGE_PRECISION))

	if(owner)
		if(can_be_disabled)
			update_disabled()
		if(updating_health)
			owner.updatehealth()
	return update_bodypart_damage_state()

///Sets the damage of a bodypart when it is created.
/obj/item/bodypart/proc/set_initial_damage(brute_damage, burn_damage)
	set_brute_dam(brute_damage)
	set_burn_dam(burn_damage)

///Proc to hook behavior associated to the change of the brute_dam variable's value.
/obj/item/bodypart/proc/set_brute_dam(new_value)
	PROTECTED_PROC(TRUE)

	if(brute_dam == new_value)
		return
	. = brute_dam
	brute_dam = new_value

///Proc to hook behavior associated to the change of the burn_dam variable's value.
/obj/item/bodypart/proc/set_burn_dam(new_value)
	PROTECTED_PROC(TRUE)

	if(burn_dam == new_value)
		return
	. = burn_dam
	burn_dam = new_value

//Returns total damage.
/obj/item/bodypart/proc/get_damage()
	return brute_dam + burn_dam

//Checks disabled status thresholds
/obj/item/bodypart/proc/update_disabled()
	SHOULD_CALL_PARENT(TRUE)

	if(!owner)
		return

	if(!can_be_disabled)
		set_disabled(FALSE)
		CRASH("update_disabled called with can_be_disabled false")

	if(HAS_TRAIT(src, TRAIT_PARALYSIS))
		set_disabled(TRUE)
		return

	var/total_damage = brute_dam + burn_dam

	// this block of checks is for limbs that can be disabled, but not through pure damage (AKA limbs that suffer wounds, human/monkey parts and such)
	if(!disabling_threshold_percentage)
		if(total_damage < max_damage)
			last_maxed = FALSE
		else
			if(!last_maxed && owner.stat < UNCONSCIOUS)
				INVOKE_ASYNC(owner, TYPE_PROC_REF(/mob, emote), "scream")
			last_maxed = TRUE
		set_disabled(FALSE) // we only care about the paralysis trait
		return

	// we're now dealing solely with limbs that can be disabled through pure damage, AKA robot parts
	if(total_damage >= max_damage * disabling_threshold_percentage)
		if(!last_maxed)
			if(owner.stat < UNCONSCIOUS)
				INVOKE_ASYNC(owner, TYPE_PROC_REF(/mob, emote), "scream")
			last_maxed = TRUE
		set_disabled(TRUE)
		return

	if(bodypart_disabled && total_damage <= max_damage * 0.5) // reenable the limb at 50% health
		last_maxed = FALSE
		set_disabled(FALSE)

///Proc to change the value of the `disabled` variable and react to the event of its change.
/obj/item/bodypart/proc/set_disabled(new_disabled)
	SHOULD_CALL_PARENT(TRUE)
	PROTECTED_PROC(TRUE)

	if(bodypart_disabled == new_disabled)
		return
	. = bodypart_disabled
	bodypart_disabled = new_disabled

	if(!owner)
		return
	owner.update_health_hud() //update the healthdoll
	owner.update_body()

/// Proc to change the value of the `owner` variable and react to the event of its change.
/obj/item/bodypart/proc/update_owner(new_owner)
	SHOULD_NOT_OVERRIDE(TRUE)

	if(owner == new_owner)
		return FALSE //`null` is a valid option, so we need to use a num var to make it clear no change was made.

	SEND_SIGNAL(src, COMSIG_BODYPART_CHANGED_OWNER, new_owner, owner)

	if(owner)
		. = owner //return value is old owner
		clear_ownership(owner)
	if(new_owner)
		apply_ownership(new_owner)

	refresh_bleed_rate()
	return .

/// Run all necessary procs to remove a limbs ownership and remove the appropriate signals and traits
/obj/item/bodypart/proc/clear_ownership(mob/living/carbon/old_owner)
	SHOULD_CALL_PARENT(TRUE)

	owner = null

	if(LAZYLEN(bodypart_traits))
		old_owner.remove_traits(bodypart_traits, bodypart_trait_source)

	UnregisterSignal(old_owner, list(
		SIGNAL_REMOVETRAIT(TRAIT_NOLIMBDISABLE),
		SIGNAL_ADDTRAIT(TRAIT_NOLIMBDISABLE),
		SIGNAL_REMOVETRAIT(TRAIT_NOBLOOD),
		SIGNAL_ADDTRAIT(TRAIT_NOBLOOD),
	))

	UnregisterSignal(old_owner, COMSIG_ATOM_RESTYLE)
	UnregisterSignal(old_owner, COMSIG_LIVING_SET_BODY_POSITION)

	if(LIMB_HAS_SURGERY_STATE(src, ALL_SURGERY_FISH_STATES(body_zone)))
		qdel(old_owner.GetComponent(/datum/component/fishing_spot))

/// Apply ownership of a limb to someone, giving the appropriate traits, updates and signals
/obj/item/bodypart/proc/apply_ownership(mob/living/carbon/new_owner)
	SHOULD_CALL_PARENT(TRUE)

	owner = new_owner

	if(LAZYLEN(bodypart_traits))
		owner.add_traits(bodypart_traits, bodypart_trait_source)

	if(initial(can_be_disabled))
		if(HAS_TRAIT(owner, TRAIT_NOLIMBDISABLE))
			set_can_be_disabled(FALSE)


		// Listen to disable traits being added
		RegisterSignal(owner, SIGNAL_REMOVETRAIT(TRAIT_NOLIMBDISABLE), PROC_REF(on_owner_nolimbdisable_trait_loss))
		RegisterSignal(owner, SIGNAL_ADDTRAIT(TRAIT_NOLIMBDISABLE), PROC_REF(on_owner_nolimbdisable_trait_gain))

		RegisterSignals(owner, list(SIGNAL_REMOVETRAIT(TRAIT_NOBLOOD), SIGNAL_ADDTRAIT(TRAIT_NOBLOOD)), PROC_REF(refresh_bleed_rate))

	if(can_be_disabled)
		update_disabled()

	RegisterSignal(owner, COMSIG_ATOM_RESTYLE, PROC_REF(on_attempt_feature_restyle_mob))
	RegisterSignal(owner, COMSIG_LIVING_SET_BODY_POSITION, PROC_REF(refresh_bleed_rate))

	forceMove(owner)
	RegisterSignal(src, COMSIG_MOVABLE_MOVED, PROC_REF(on_forced_removal)) //this must be set after we moved, or we insta gib

	// if(LIMB_HAS_SURGERY_STATE(src, ALL_SURGERY_FISH_STATES(body_zone)))
	// 	owner.AddComponent(/datum/component/fishing_spot, /datum/fish_source/surgery)

/// Called on addition of a bodypart
/obj/item/bodypart/proc/on_adding(mob/living/carbon/new_owner)
	SHOULD_CALL_PARENT(TRUE)

	item_flags |= ABSTRACT
	ADD_TRAIT(src, TRAIT_NODROP, ORGAN_INSIDE_BODY_TRAIT)
	damage_color ||= new_owner.blood_type?.color || COLOR_BLOOD

/// Called on removal of a bodypart.
/obj/item/bodypart/proc/on_removal(mob/living/carbon/old_owner)
	SHOULD_CALL_PARENT(TRUE)

	UnregisterSignal(src, COMSIG_MOVABLE_MOVED)

	item_flags &= ~ABSTRACT
	REMOVE_TRAIT(src, TRAIT_NODROP, ORGAN_INSIDE_BODY_TRAIT)

	if(!LAZYLEN(bodypart_traits))
		return

	owner.remove_traits(bodypart_traits, bodypart_trait_source)

///Proc to change the value of the `can_be_disabled` variable and react to the event of its change.
/obj/item/bodypart/proc/set_can_be_disabled(new_can_be_disabled)
	PROTECTED_PROC(TRUE)
	SHOULD_CALL_PARENT(TRUE)

	if(can_be_disabled == new_can_be_disabled)
		return
	. = can_be_disabled
	can_be_disabled = new_can_be_disabled
	if(can_be_disabled)
		if(owner)
			if(HAS_TRAIT(owner, TRAIT_NOLIMBDISABLE))
				CRASH("set_can_be_disabled to TRUE with for limb whose owner has TRAIT_NOLIMBDISABLE")
			RegisterSignal(owner, SIGNAL_ADDTRAIT(TRAIT_PARALYSIS), PROC_REF(on_paralysis_trait_gain))
			RegisterSignal(owner, SIGNAL_REMOVETRAIT(TRAIT_PARALYSIS), PROC_REF(on_paralysis_trait_loss))
		update_disabled()
	else if(.)
		if(owner)
			UnregisterSignal(owner, list(
				SIGNAL_ADDTRAIT(TRAIT_PARALYSIS),
				SIGNAL_REMOVETRAIT(TRAIT_PARALYSIS),
				))
		set_disabled(FALSE)

///Called when TRAIT_PARALYSIS is added to the limb.
/obj/item/bodypart/proc/on_paralysis_trait_gain(obj/item/bodypart/source)
	PROTECTED_PROC(TRUE)
	SIGNAL_HANDLER

	if(can_be_disabled)
		set_disabled(TRUE)

///Called when TRAIT_PARALYSIS is removed from the limb.
/obj/item/bodypart/proc/on_paralysis_trait_loss(obj/item/bodypart/source)
	PROTECTED_PROC(TRUE)
	SIGNAL_HANDLER

	if(can_be_disabled)
		update_disabled()

///Called when TRAIT_NOLIMBDISABLE is added to the owner.
/obj/item/bodypart/proc/on_owner_nolimbdisable_trait_gain(mob/living/carbon/source)
	PROTECTED_PROC(TRUE)
	SIGNAL_HANDLER

	set_can_be_disabled(FALSE)

///Called when TRAIT_NOLIMBDISABLE is removed from the owner.
/obj/item/bodypart/proc/on_owner_nolimbdisable_trait_loss(mob/living/carbon/source)
	PROTECTED_PROC(TRUE)
	SIGNAL_HANDLER

	set_can_be_disabled(initial(can_be_disabled))

/// Updates an organ's brute/burn states for use by update_damage_overlays().
/// Returns TRUE if state changed (IE, an update is needed)
/obj/item/bodypart/proc/update_bodypart_damage_state()
	SHOULD_CALL_PARENT(TRUE)

	var/tbrute = round( (brute_dam/max_damage)*3, 1 )
	var/tburn = round( (burn_dam/max_damage)*3, 1 )
	if((tbrute != brutestate) || (tburn != burnstate))
		brutestate = tbrute
		burnstate = tburn
		return TRUE
	return FALSE

/// Gets overlays to apply to the mob when damaged.
/obj/item/bodypart/proc/get_bodypart_damage_state()
	if(!dmg_overlay_type)
		return

	var/list/overlays
	if(brutestate)
		var/mutable_appearance/brute_overlay = mutable_appearance(
			icon = 'icons/mob/effects/dam_mob.dmi',
			icon_state = "[dmg_overlay_type]_[body_zone]_[brutestate]0",
			layer = -DAMAGE_LAYER,
		)
		brute_overlay.color = damage_color
		LAZYADD(overlays, brute_overlay)
	if(burnstate)
		var/mutable_appearance/burn_overlay = mutable_appearance(
			icon = 'icons/mob/effects/dam_mob.dmi',
			icon_state = "[dmg_overlay_type]_[body_zone]_0[burnstate]",
			layer = -DAMAGE_LAYER,
		)
		LAZYADD(overlays, burn_overlay)
	var/obj/item/current_gauze = LAZYACCESS(applied_items, LIMB_ITEM_GAUZE)
	if(current_gauze?.worn_icon_state)
		var/mutable_appearance/gauze_overlay = current_gauze.build_worn_icon(
			default_layer = DAMAGE_LAYER - 0.1, // proc inverts it for us
			override_file = 'maplestation_modules/icons/mob/bandage.dmi',
			override_state = current_gauze.worn_icon_state, // future todo : icon states for dirty bandages as well
		)
		gauze_overlay.color = current_gauze.color
		LAZYADD(overlays, gauze_overlay)
	return overlays

/obj/item/bodypart/leg/get_bodypart_damage_state()
	if(!(bodyshape & BODYSHAPE_DIGITIGRADE) || isnull(owner) || (owner.is_digitigrade_squished()))
		return ..()

	. = ..()
	for(var/mutable_appearance/appearance in .)
		apply_digitigrade_filters(appearance, owner)
	return .

//we inform the bodypart of the changes that happened to the owner, or give it the informations from a source mob.
//set is_creating to true if you want to change the appearance of the limb outside of mutation changes or forced changes.
/obj/item/bodypart/proc/update_limb(dropping_limb = FALSE, is_creating = FALSE)
	SHOULD_CALL_PARENT(TRUE)

	SEND_SIGNAL(src, COMSIG_BODYPART_UPDATED, dropping_limb, is_creating)

	if(IS_ORGANIC_LIMB(src))
		if(!(bodypart_flags & BODYPART_UNHUSKABLE) && owner && HAS_TRAIT(owner, TRAIT_HUSK))
			dmg_overlay_type = "" //no damage overlay shown when husked
			is_husked = HAS_TRAIT_FROM_ONLY(owner, TRAIT_HUSK, /datum/status_effect/zombie::id) ? HUSKED_ZOMBIE : HUSKED_BURN
		else if(owner && HAS_TRAIT(owner, TRAIT_INVISIBLE_MAN))
			dmg_overlay_type = "" //no damage overlay shown when invisible since the wounds themselves are invisible.
			is_invisible = TRUE
		else
			dmg_overlay_type = initial(dmg_overlay_type)
			is_husked = NONE
			is_invisible = FALSE

	if(variable_color)
		draw_color = variable_color
	else if(should_draw_greyscale)
		draw_color = species_color || (skin_tone ? skintone2hex(skin_tone) : null)
	else
		draw_color = null

	if(!is_creating || !owner)
		return FALSE

	// There should technically to be an ishuman(owner) check here, but it is absent because no basetype carbons use bodyparts
	// No, xenos don't actually use bodyparts. Don't ask.
	var/mob/living/carbon/human/human_owner = owner

	limb_gender = (human_owner.physique == MALE) ? "m" : "f"
	if(HAS_TRAIT(human_owner, TRAIT_USES_SKINTONES) || HAS_TRAIT(src, TRAIT_USES_SKINTONES))
		skin_tone = human_owner.skin_tone
	else if(HAS_TRAIT(human_owner, TRAIT_MUTANT_COLORS) || HAS_TRAIT(src, TRAIT_MUTANT_COLORS))
		skin_tone = ""
		var/datum/species/owner_species = human_owner.dna.species
		if(owner_species.fixed_mut_color)
			species_color = owner_species.fixed_mut_color
		else
			species_color = human_owner.dna.features[FEATURE_MUTANT_COLOR]
	else
		skin_tone = ""
		species_color = ""

	draw_color = variable_color
	if(should_draw_greyscale) //Should the limb be colored?
		draw_color ||= species_color || (skin_tone ? skintone2hex(skin_tone) : null)

	// Recolors mutant overlays to match new mutant colors
	for(var/datum/bodypart_overlay/mutant/overlay in bodypart_overlays)
		overlay.inherit_color(src, force = TRUE)
	// Ensures marking overlays are updated accordingly as well
	for(var/datum/bodypart_overlay/simple/body_marking/marking in bodypart_overlays)
		marking.set_appearance(human_owner.dna.features[marking.dna_feature_key], species_color)

	return TRUE

//to update the bodypart's icon when not attached to a mob
/obj/item/bodypart/proc/update_icon_dropped()
	SHOULD_CALL_PARENT(TRUE)

	cut_overlays()
	var/list/standing = get_limb_icon(dropped = TRUE)
	if(!length(standing))
		icon_state = initial(icon_state)//no overlays found, we default back to initial icon.
		return

	for(var/image/img as anything in standing)
		img.pixel_w += px_x
		img.pixel_z += px_y
	add_overlay(standing)

///Generates an /image for the limb to be used as an overlay
/obj/item/bodypart/proc/get_limb_icon(dropped)
	SHOULD_CALL_PARENT(TRUE)
	RETURN_TYPE(/list)

	icon_state = "" //to erase the default sprite, we're building the visual aspects of the bodypart through overlays alone.

	. = list()
	// Stumps are FAKE limbs that hold the spot for REAL limbs. thusly no sprite of their own, so early return!
	if(IS_STUMP(src))
		SEND_SIGNAL(src, COMSIG_BODYPART_GET_LIMB_ICON, ., dropped)
		return .

	var/image/limb = image(layer = -BODYPARTS_LAYER)
	var/image/aux

	var/image_dir = dropped ? SOUTH : null
	// Handles invisibility (not alpha or actual invisibility but invisibility)
	if(is_invisible)
		.[image(icon_invisible, "invisible_[body_zone]", -BODYPARTS_LAYER, dir = image_dir)] = NONE
		SEND_SIGNAL(src, COMSIG_BODYPART_GET_LIMB_ICON, ., dropped)
		return .

	// Normal non-husk handling
	// This is the MEAT of limb icon code
	var/used_icon = (should_draw_greyscale && icon_greyscale) || icon_static
	var/used_state = "[limb_id]_[body_zone][is_dimorphic ? "_[limb_gender]" : ""]"

	var/image/limb = image(used_icon, used_state, -BODYPARTS_LAYER, dir = image_dir)
	var/image/aux = null

	icon_exists_or_scream(limb.icon, limb.icon_state) //Prints a stack trace on the first failure of a given iconstate.

	.[limb] = LIMB_OVERLAY_TEXTURED|LIMB_OVERLAY_CORE

	if(aux_zone) //Hand shit
		aux = image(limb.icon, "[limb_id]_[aux_zone]", -aux_layer, dir = image_dir)
		.[aux] = LIMB_OVERLAY_TEXTURED|LIMB_OVERLAY_CORE

	if(dropped && dmg_overlay_type)
		if(brutestate)
			// divided into two overlays: one that gets colored and one that doesn't.
			var/image/brute_damage_overlay = mutable_appearance('icons/mob/effects/dam_mob.dmi', "[dmg_overlay_type]_[body_zone]_[brutestate]0_overlay", -DAMAGE_LAYER)
			brute_damage_overlay.appearance_flags |= RESET_COLOR
			var/image/brute_blood_overlay = mutable_appearance('icons/mob/effects/dam_mob.dmi', "[dmg_overlay_type]_[body_zone]_[brutestate]0", -DAMAGE_LAYER, dir = SOUTH)
			brute_blood_overlay.color = damage_color
			brute_blood_overlay.overlays += brute_damage_overlay
			.[brute_blood_overlay] = NONE
		if(burnstate)
			var/image/burn_damage_overlay = image('icons/mob/effects/dam_mob.dmi', "[dmg_overlay_type]_[body_zone]_0[burnstate]", -DAMAGE_LAYER, dir = SOUTH)
			.[burn_damage_overlay] = NONE

	var/atom/location = loc || owner || src
	if(blocks_emissive != EMISSIVE_BLOCK_NONE)
		var/mutable_appearance/limb_em_block = emissive_blocker(limb.icon, limb.icon_state, location, layer = limb.layer, alpha = limb.alpha)
		if (dropped)
			limb_em_block = image(limb_em_block, dir = SOUTH)
		.[limb_em_block] = LIMB_OVERLAY_META

		if(aux_zone)
			var/mutable_appearance/aux_em_block = emissive_blocker(aux.icon, aux.icon_state, location, layer = aux.layer, alpha = aux.alpha)
			if (dropped)
				aux_em_block = image(aux_em_block, dir = SOUTH)
			.[aux_em_block] = LIMB_OVERLAY_META

	if(!is_husked && is_emissive)
		var/mutable_appearance/limb_em = emissive_appearance(limb.icon, "[limb.icon_state]_e", location, layer = limb.layer, alpha = limb.alpha)
		if (dropped)
			limb_em = image(limb_em, dir = SOUTH)
		.[limb_em] = LIMB_OVERLAY_META

		if(aux_zone)
			var/mutable_appearance/aux_em = emissive_appearance(aux.icon, "[aux.icon_state]_e", location, layer = aux.layer, alpha = aux.alpha)
			if (dropped)
				aux_em = image(aux_em, dir = SOUTH)
			.[aux_em] = LIMB_OVERLAY_META

	if(is_husked)
		for(var/image/husk_image as anything in huskify_image(limb))
			.[husk_image] = LIMB_OVERLAY_TEXTURED|LIMB_OVERLAY_CORE
		if(aux)
			for(var/image/husk_image as anything in huskify_image(aux))
				.[husk_image] = LIMB_OVERLAY_TEXTURED|LIMB_OVERLAY_CORE
		draw_color = /*is_husked == HUSKED_ZOMBIE ? zombie_color :*/ husk_color
	else
		update_draw_color()

	if(draw_color)
		limb.color = "[draw_color]"
		if(aux_zone)
			aux.color = "[draw_color]"

	if(is_husked)
		. += huskify_image(thing_to_husk = limb)
		if(aux)
			. += huskify_image(thing_to_husk = aux)
		draw_color = is_husked == HUSKED_ZOMBIE ? zombie_color : husk_color
	else
		update_draw_color()

	if(draw_color)
		limb.color = "[draw_color]"
		if(aux_zone)
			aux.color = "[draw_color]"

	// No need to handle leg layering if dropped, we only face south anyways
	if(!dropped)
		// Legs are a bit goofy in regards to layering, and we will need two images instead of one to fix that
		for(var/generated_overlay, generated_overlay_flags in .)
			var/list/maked_generated_overlays = handle_masking(generated_overlay)
			if(!length(maked_generated_overlays))
				continue
			// Remove the old, unmasked image
			. -= generated_overlay
			// Add in the new, masked images (with the same flags)
			for(var/masked_image in maked_generated_overlays)
				.[masked_image] = generated_overlay_flags

		// Apply height to the overlays we generated so far
		// This is done before collecting bodypart overlays so we don't apply height twice to the same overlays
		if(!isnull(owner))
			for(var/generated_overlay, generated_overlay_flags in .)
				// While you may think that heads could be applied with UPPER_BODY instead of ENTIRE_BODY to save us one filter,
				// it's more important to keep it consistent for things like getflaticon
				owner.apply_height(generated_overlay, ENTIRE_BODY)

	// Draw external organs like horns and frills
	// Height is applied again in here so we can specify where the overlay is set (ie offset_location)
	for(var/datum/bodypart_overlay/overlay as anything in bodypart_overlays)
		if(!overlay.can_draw_on_bodypart(src, owner))
			continue

		for (var/actual_overlay, actual_overlay_flags in overlay.get_all_overlays(src))
			if(dropped || isnull(owner))
				.[image(actual_overlay, dir = SOUTH)] = overlay.overlay_flags
				continue

			owner.apply_height(actual_overlay, overlay.offset_location)
			.[actual_overlay] = actual_overlay_flags

	// Then texture everything at once, including bodypart overlays
	for(var/datum/bodypart_texture/texture as anything in bodypart_textures)
		if(!texture.can_texture_bodypart(src))
			continue
		for(var/generated_overlay, generated_overlay_flags in .)
			if(!(generated_overlay_flags & LIMB_OVERLAY_TEXTURED))
				continue

			texture.modify_bodypart_appearance(generated_overlay, generated_overlay_flags)

#ifndef UNIT_TESTS
	if(PERFORM_ALL_TESTS(focus_only/bodypart_overlay_flags))
		for(var/generated_overlay, generated_overlay_flags in .)
			var/image/generated_overlay_real = generated_overlay
			if(PLANE_TO_TRUE(generated_overlay_real.plane) == EMISSIVE_PLANE && !(generated_overlay_flags & LIMB_OVERLAY_META))
				stack_trace("Emissive overlay without meta tag (icon state: [generated_overlay_real.icon_state])")
#endif

	SEND_SIGNAL(src, COMSIG_BODYPART_GET_LIMB_ICON, ., dropped)
	return assoc_to_keys(.)

/**
 * Takes in an image and greyscales it to later be recolored to look like a husk
 *
 * Then returns a separate image/MA that is the blood overlay for the husk
 * May return multiple if the blood overlay has an emissive associated
 */
/obj/item/bodypart/proc/huskify_image(image/thing_to_husk)
	var/icon/husk_icon = new(thing_to_husk.icon)
	husk_icon.ColorTone(HUSK_COLOR_TONE)
	thing_to_husk.icon = husk_icon

	var/mutable_appearance/husk_blood = mutable_appearance(icon_husk, "[husk_type]_husk_[body_zone]", thing_to_husk.layer, appearance_flags = RESET_COLOR)
	. = list(husk_blood)

	// BLEND_INSET_OVERLAY on KEEP_TOGETHER atoms masks itself with the atom,
	// so we cannot add this as an overlay to our limb to have it automatically mask
	husk_blood.blend_mode = BLEND_INSET_OVERLAY
	husk_blood.dir = thing_to_husk.dir

	if(!LAZYLEN(blood_dna_info))
		husk_blood.color = BLOOD_COLOR_RED
		return .

	husk_blood.color = damage_color

	var/average_emissive_alpha = 0
	for(var/dna, blood_type in blood_dna_info)
		average_emissive_alpha += astype(blood_type, /datum/blood_type)?.get_emissive_alpha(src)

	if(!average_emissive_alpha)
		return .

	average_emissive_alpha /= LAZYLEN(blood_dna_info)
	var/mutable_appearance/husk_blood_em = emissive_appearance(husk_blood.icon, husk_blood.icon_state, loc || owner || src, husk_blood.layer, average_emissive_alpha)
	husk_blood_em.blend_mode = BLEND_INSET_OVERLAY
	husk_blood_em.dir = husk_blood.dir
	. += husk_blood_em
	return .

/**
 * Adds a bodypart overlay to the limb
 *
 * * overlay: The overlay to add. Either an instance of a bodypart overlay or a typepath of a bodypart overlay.
 * If you pass a typepath, the proc will avoid creating duplicates.
 * * update: Whether to call update procs after adding the overlay.
 * Set this to FALSE if you are adding multiple overlays at once.
 */
/obj/item/bodypart/proc/add_bodypart_overlay(datum/bodypart_overlay/overlay, update = TRUE)
	if(ispath(overlay, /datum/bodypart_overlay))
		if(locate(overlay) in bodypart_overlays)
			return
		overlay = new overlay()

	LAZYADD(bodypart_overlays, overlay)
	overlay.added_to_limb(src)
	if(!update)
		return
	if(isnull(owner))
		update_icon_dropped()
	else
		owner.update_body_parts()

/**
 * Removes a bodypart overlay from the limb
 *
 * * overlay: The overlay to remove. Either an instance of a bodypart overlay or a typepath of a bodypart overlay.
 * If you pass a typepath, the first overlay of that typepath found will be removed.
 * * update: Whether to call update procs after removing the overlay.
 * Set this to FALSE if you are removing multiple overlays at once.
 */
/obj/item/bodypart/proc/remove_bodypart_overlay(datum/bodypart_overlay/overlay, update = TRUE)
	if(ispath(overlay, /datum/bodypart_overlay))
		overlay = locate(overlay) in bodypart_overlays
		if(isnull(overlay))
			return

	LAZYREMOVE(bodypart_overlays, overlay)
	overlay.removed_from_limb(src)
	if(!update)
		return
	if(isnull(owner))
		update_icon_dropped()
	else if(!(owner.living_flags & STOP_OVERLAY_UPDATE_BODY_PARTS))
		owner.update_body_parts()

/**
 * Adds a bodypart texture to the limb
 *
 * * texture: The texture to add. Either an instance of a bodypart texture or a typepath of a bodypart texture.
 * If you pass a typepath, the proc will avoid creating duplicates.
 * * update: Whether to call update procs after adding the texture.
 * Set this to FALSE if you are adding multiple textures at once.
 */
/obj/item/bodypart/proc/add_bodypart_texture(datum/bodypart_texture/texture, update = TRUE)
	if(ispath(texture, /datum/bodypart_texture))
		if(locate(texture) in bodypart_textures)
			return
		texture = new texture()

	LAZYADD(bodypart_textures, texture)
	if(!update)
		return
	if(isnull(owner))
		update_icon_dropped()
	else if(!(owner.living_flags & STOP_OVERLAY_UPDATE_BODY_PARTS))
		owner.update_body_parts()

/**
 * Removes a bodypart texture from the limb
 *
 * * texture: The texture to remove. Either an instance of a bodypart texture or a typepath of a bodypart texture.
 * If you pass a typepath, the first texture of that typepath found will be removed.
 * * update: Whether to call update procs after removing the texture.
 * Set this to FALSE if you are removing multiple textures at once.
 */
/obj/item/bodypart/proc/remove_bodypart_texture(datum/bodypart_texture/texture, update = TRUE)
	if(ispath(texture, /datum/bodypart_texture))
		texture = locate(texture) in bodypart_textures
		if(isnull(texture))
			return

	LAZYREMOVE(bodypart_textures, texture)
	if(!update)
		return
	if(isnull(owner))
		update_icon_dropped()
	else
		owner.update_body_parts()

/obj/item/bodypart/atom_deconstruct(disassembled = TRUE)
	SHOULD_CALL_PARENT(TRUE)

	drop_organs()

	return ..()

/// INTERNAL PROC, DO NOT USE
/// Properly sets us up to manage an inserted embeded object
/obj/item/bodypart/proc/_embed_object(obj/item/embed)
	if(embed in embedded_objects) // go away
		return
	// We don't need to do anything with projectile embedding, because it will never reach this point
	embedded_objects += embed
	RegisterSignal(embed, COMSIG_ITEM_EMBEDDING_UPDATE, PROC_REF(refresh_bleed_rate))
	refresh_bleed_rate()

/// INTERNAL PROC, DO NOT USE
/// Cleans up any attachment we have to the embedded object, removes it from our list
/obj/item/bodypart/proc/_unembed_object(obj/item/unembed)
	embedded_objects -= unembed
	UnregisterSignal(unembed, COMSIG_ITEM_EMBEDDING_UPDATE)
	refresh_bleed_rate()

/// Sets our generic bleedstacks
/obj/item/bodypart/proc/set_bleed_stacks(set_to)
	adjust_bleed_stacks(set_to - generic_bleedstacks)

/// Modifies our generic bleedstacks. You must use this to change the variable
/// Takes the amount to adjust by, and the lowest amount we're allowed to have post adjust
/obj/item/bodypart/proc/adjust_bleed_stacks(adjust_by, minimum = 0)
	if(!adjust_by)
		return

	var/old_bleedstacks = generic_bleedstacks
	generic_bleedstacks = max(generic_bleedstacks + adjust_by, minimum)

	// If we've started or stopped bleeding, we need to refresh our bleed rate
	if((old_bleedstacks <= 0 && generic_bleedstacks > 0) || old_bleedstacks > 0 && generic_bleedstacks <= 0)
		refresh_bleed_rate()

/// Refresh the cache of our rate of bleeding sans any modifiers
/// ANYTHING ADDED TO THIS PROC NEEDS TO CALL IT WHEN IT'S EFFECT CHANGES
/obj/item/bodypart/proc/refresh_bleed_rate()
	SIGNAL_HANDLER
	SHOULD_NOT_OVERRIDE(TRUE)

	var/old_bleed_rate = cached_bleed_rate
	cached_bleed_rate = 0
	if(isnull(owner))
		return

	if(!can_bleed())
		if(cached_bleed_rate != old_bleed_rate)
			update_part_wound_overlay()
		return

	if(generic_bleedstacks > 0)
		cached_bleed_rate += 1

	// In 99% of situations we won't get to this point if we aren't wired or blooded
	// But I'm covering my ass in case someone adds some weird new species
	if(biological_state & BIOSTATE_HAS_VESSELS)
		var/surgery_bloodloss = 0
		// better clamp those up quick
		if(HAS_ANY_SURGERY_STATE(surgery_state, SURGERY_VESSELS_UNCLAMPED))
			surgery_bloodloss += UNCLAMPED_VESSELS_BLEEDING
		// better, but still not exactly ideal
		else if(HAS_ANY_SURGERY_STATE(surgery_state, SURGERY_VESSELS_CLAMPED|SURGERY_ORGANS_CUT))
			surgery_bloodloss += CLAMPED_VESSELS_BLEEDING

		// modify rate so cutting everything open won't nuke people
		if(body_zone == BODY_ZONE_HEAD)
			surgery_bloodloss *= (bodypart_flags & BODYPART_STUMP) ? 1 : 0.5
		else if(body_zone != BODY_ZONE_CHEST)
			surgery_bloodloss *= (bodypart_flags & BODYPART_STUMP) ? 0.75 : 0.25

		// bonus for being gauzed up
		if(!HAS_SURGERY_STATE(surgery_state, SURGERY_ORGANS_CUT))
			var/obj/item/stack/medical/wrap/gauze = LAZYACCESS(applied_items, LIMB_ITEM_GAUZE)
			if(gauze?.absorption_capacity > 0)
				surgery_bloodloss *= 0.5

		cached_bleed_rate += surgery_bloodloss

	for(var/obj/item/embeddies as anything in embedded_objects)
		if(embeddies.is_embed_harmless())
			continue
		cached_bleed_rate += embeddies.embed_data.blood_loss

	for(var/datum/wound/iter_wound as anything in wounds)
		cached_bleed_rate += iter_wound.blood_flow

	if(owner.body_position == LYING_DOWN)
		cached_bleed_rate *= 0.75

	if(grasped_by)
		cached_bleed_rate *= 0.7

	if(LAZYACCESS(applied_items, LIMB_ITEM_TOURNIQUET))
		cached_bleed_rate *= 0.1

	// Our bleed overlay is based directly off bleed_rate, so go aheead and update that would you?
	if(cached_bleed_rate != old_bleed_rate)
		update_part_wound_overlay()
		addtimer(CALLBACK(owner, TYPE_PROC_REF(/mob/living/carbon, bleed_rate_changed)), 1, TIMER_UNIQUE|TIMER_DELETE_ME)

	return cached_bleed_rate

// how much blood the limb needs to be losing per tick (not counting laying down/self grasping modifiers) to get the different bleed icons
#define BLEED_OVERLAY_LOW 0.5
#define BLEED_OVERLAY_MED 1.5
#define BLEED_OVERLAY_GUSH 3.25

/obj/item/bodypart/proc/update_part_wound_overlay()
	if(!owner)
		return FALSE
	if(!can_bleed())
		if(bleed_overlay_icon)
			bleed_overlay_icon = null
			owner.update_wound_overlays()
		return FALSE

	var/bleed_rate = cached_bleed_rate
	var/new_bleed_icon = null

	switch(bleed_rate)
		if(-INFINITY to BLEED_OVERLAY_LOW)
			new_bleed_icon = null
		if(BLEED_OVERLAY_LOW to BLEED_OVERLAY_MED)
			new_bleed_icon = "[body_zone]_1"
		if(BLEED_OVERLAY_MED to BLEED_OVERLAY_GUSH)
			if(owner.body_position == LYING_DOWN || HAS_TRAIT(owner, TRAIT_STASIS) || owner.stat == DEAD)
				new_bleed_icon = "[body_zone]_2s"
			else
				new_bleed_icon = "[body_zone]_2"
		if(BLEED_OVERLAY_GUSH to INFINITY)
			if(owner.body_position == LYING_DOWN || HAS_TRAIT(owner, TRAIT_STASIS) || owner.stat == DEAD)
				new_bleed_icon = "[body_zone]_2s"
			else
				new_bleed_icon = "[body_zone]_3"

	if(new_bleed_icon != bleed_overlay_icon)
		bleed_overlay_icon = new_bleed_icon
		owner.update_wound_overlays()

#undef BLEED_OVERLAY_LOW
#undef BLEED_OVERLAY_MED
#undef BLEED_OVERLAY_GUSH

/obj/item/bodypart/proc/can_bleed()
	SHOULD_BE_PURE(TRUE)

	return ((biological_state & BIO_BLOODED) && (isnull(owner) || !HAS_TRAIT(owner, TRAIT_NOBLOOD)))

/**
 * Inserts an item into the applied items list for this bodypart
 *
 * Note: Forcemoves the item to the bodypart's contents when called!
 *
 * Arguments:
 * * applying_item - The item to apply
 * * category - The category of item being applied (e.g. LIMB_ITEM_GAUZE). If null, defaults to the REF of the applying_item
 * * override - If TRUE, will force the application of the item even if an item of the same category is already applied
 *
 * Returns TRUE if the item was successfully applied
 * Returns FALSE if the item was not applied (e.g. an item of the same category is already applied and override is FALSE)
 */
/obj/item/bodypart/proc/apply_item(obj/item/applying_item, category, override = FALSE)
	if(isnull(category))
		category = REF(applying_item)

	if(!override && LAZYACCESS(applied_items, category))
		return FALSE

	applying_item.forceMove(src)
	LAZYSET(applied_items, category, applying_item)
	SEND_SIGNAL(applying_item, COMSIG_ITEM_APPLIED_TO_LIMB, src)
	return TRUE

/obj/item/bodypart/Exited(atom/movable/gone, direction)
	. = ..()
	for(var/category, item in applied_items)
		if(item != gone)
			continue
		LAZYREMOVE(applied_items, category)
		SEND_SIGNAL(gone, COMSIG_ITEM_UNAPPLIED_FROM_LIMB, src)

/**
 * Get how splinted this bodypart is based on applied items
 *
 * Multiplier applied to maluses, so lower = better
 */
/obj/item/bodypart/proc/get_splint_factor()
	var/factor = 1
	var/obj/item/stack/medical/wrap/current_gauze = LAZYACCESS(applied_items, LIMB_ITEM_GAUZE)
	if(current_gauze)
		factor *= current_gauze.splint_factor
	return factor

/**
 * Attempts to use up some of gauze applied
 * If we use up all of the gauze, it is deleted
 *
 * Arguments:
 * * seep_amt - How much absorption capacity we're removing from our current bandages (think, how much blood or pus are we soaking up this tick?)
 *
 * Return TRUE if we successfully used up some gauze
 * Return FALSE if we had no gauze to use up
 */
/obj/item/bodypart/proc/seep_gauze(seep_amt = 0)
	var/obj/item/stack/medical/wrap/current_gauze = LAZYACCESS(applied_items, LIMB_ITEM_GAUZE)
	if(!current_gauze || current_gauze.absorption_capacity <= 0)
		return FALSE
	current_gauze.absorption_capacity = max(current_gauze.absorption_capacity - seep_amt, 0)
	if(current_gauze.absorption_capacity <= 0)
		refresh_bleed_rate()
	current_gauze.update_appearance()
	owner.update_damage_overlays()
	return TRUE

///A multi-purpose setter for all things immediately important to the icon and iconstate of the limb.
/obj/item/bodypart/proc/change_appearance(icon, id, greyscale, dimorphic)
	var/icon_holder
	if(greyscale)
		icon_greyscale = icon
		icon_holder = icon
		should_draw_greyscale = TRUE
	else
		icon_static = icon
		icon_holder = icon
		should_draw_greyscale = FALSE

	if(id) //limb_id should never be falsey
		limb_id = id

	if(!isnull(dimorphic))
		is_dimorphic = dimorphic

	if(owner)
		owner.update_body_parts()
	else
		update_icon_dropped()

	//This foot gun needs a safety
	var/resulting_icon = "[limb_id]_[body_zone][is_dimorphic ? "_[limb_gender]" : ""]"
	if(!icon_exists(icon_holder, resulting_icon))
		reset_appearance()
		stack_trace("change_appearance([icon], [id], [greyscale], [dimorphic]) generated null icon ([resulting_icon])")

///Resets the base appearance of a limb to it's default values.
/obj/item/bodypart/proc/reset_appearance()
	icon_static = initial(icon_static)
	icon_greyscale = initial(icon_greyscale)
	limb_id = initial(limb_id)
	is_dimorphic = initial(is_dimorphic)
	should_draw_greyscale = initial(should_draw_greyscale)

	if(owner)
		owner.update_body_parts()
	else
		update_icon_dropped()

// Note: Does NOT return EMP protection value from parent call or pass it on to subtypes
/obj/item/bodypart/emp_act(severity)
	var/protection = ..()
	if((protection & EMP_PROTECT_WIRES) || !IS_ROBOTIC_LIMB(src))
		return FALSE

	// with defines at the time of writing, this is 2 brute and 1.5 burn
	// 2 + 1.5 = 3,5, with 6 limbs thats 21, on a heavy 42
	// 42 * 0.8 = 33.6
	// 3 hits to crit with an ion rifle on someone fully augged at a total of 100.8 damage, although im p sure mood can boost max hp above 100
	// dont forget emps pierce armor, debilitate augs, and usually comes with splash damage e.g. ion rifles or grenades
	var/time_needed = AUGGED_LIMB_EMP_PARALYZE_TIME
	var/brute_damage = AUGGED_LIMB_EMP_BRUTE_DAMAGE
	var/burn_damage = AUGGED_LIMB_EMP_BURN_DAMAGE
	if(severity == EMP_HEAVY)
		time_needed *= 2
		brute_damage *= 2
		burn_damage *= 2

	receive_damage(brute_damage, burn_damage)
	do_sparks(number = 1, cardinal_only = FALSE, source = owner || src)

	if(can_be_disabled && (get_damage() / max_damage) >= robotic_emp_paralyze_damage_percent_threshold)
		ADD_TRAIT(src, TRAIT_PARALYSIS, EMP_TRAIT)
		addtimer(TRAIT_CALLBACK_REMOVE(src, TRAIT_PARALYSIS, EMP_TRAIT), time_needed)
		owner?.visible_message(span_danger("[owner]'s [plaintext_zone] seems to malfunction!"))

	return TRUE

/// Returns the generic description of our BIO_EXTERNAL feature(s), prioritizing certain ones over others. Returns error on failure.
/obj/item/bodypart/proc/get_external_description()
	if (biological_state & BIO_FLESH)
		return "flesh"
	if (biological_state & BIO_WIRED)
		return "wiring"
	if (biological_state & BIO_CHITIN)
		return "chitin"

	return "error"

/// Returns the generic description of our BIO_INTERNAL feature(s), prioritizing certain ones over others. Returns error on failure.
/obj/item/bodypart/proc/get_internal_description()
	if (biological_state & BIO_BONE)
		return "bone"
	if (biological_state & BIO_METAL)
		return "metal"
	if (biological_state & BIO_FLESH)
		return "shreds of ligaments"
	if (biological_state & BIO_WOOD)
		return "splinters of poorly manufactured wood"
	if (biological_state & BIO_CHITIN)
		return "fragments of chitin"

	return "error"

/// Returns what message is displayed when the bodypart is on the cusp of being dismembered.
/obj/item/bodypart/proc/get_soon_dismember_message()
	return ", threatening to sever it entirely"

/obj/item/bodypart/chest/get_soon_dismember_message()
	return ", threatening to split it open" // we don't sever, we dump organs when "dismembered"

/obj/item/bodypart/head/get_soon_dismember_message()
	return ", threatening to split it open" // we don't sever, we cranial fissure when "dismembered" // we also don't dismember i think

/// Add a trait to the bodypart traits list, then applies the trait if necessary
/obj/item/bodypart/proc/add_bodypart_trait(new_trait)
	LAZYOR(bodypart_traits, new_trait)
	if(isnull(owner))
		return
	ADD_TRAIT(owner, new_trait, bodypart_trait_source)

/// Remove a trait from the bodypart traits list, then removes the trait if necessary
/obj/item/bodypart/proc/remove_bodypart_trait(old_trait)
	LAZYREMOVE(bodypart_traits, old_trait)
	if(isnull(owner))
		return
	REMOVE_TRAIT(owner, old_trait, bodypart_trait_source)

/// Add one or multiple surgical states to the bodypart
/obj/item/bodypart/proc/add_surgical_state(new_states)
	if(!new_states)
		CRASH("add_surgical_state called with no new states to add")
	if((surgery_state & new_states) == new_states)
		return

	var/old_states = surgery_state
	surgery_state |= new_states
	update_surgical_state(old_states, new_states)

/// Remove one or multiple surgical states from the bodypart
/obj/item/bodypart/proc/remove_surgical_state(removing_states)
	if(!removing_states)
		CRASH("remove_surgical_state called with no states to remove")
	if(!(surgery_state & removing_states))
		return

	// inherent to the biostate, don't remove them
	if(!LIMB_HAS_SKIN(src))
		removing_states &= ~SKINLESS_SURGERY_STATES
	if(!LIMB_HAS_BONES(src))
		removing_states &= ~BONELESS_SURGERY_STATES
	if(!LIMB_HAS_VESSELS(src))
		removing_states &= ~VESSELLESS_SURGERY_STATES
	if(!removing_states)
		return

	var/old_states = surgery_state
	surgery_state &= ~removing_states
	update_surgical_state(old_states, removing_states)

/// Called when surgical state changes so we can react to it
/obj/item/bodypart/proc/update_surgical_state(old_state, changed_states)
	if(HAS_ANY_SURGERY_STATE(changed_states, SURGERY_ORGANS_CUT|ALL_SURGERY_VESSEL_STATES))
		refresh_bleed_rate()

	if(isnull(owner))
		return
	SEND_SIGNAL(owner, COMSIG_LIVING_UPDATING_SURGERY_STATE, old_state, surgery_state, changed_states)
	// if(HAS_SURGERY_STATE(surgery_state, ALL_SURGERY_FISH_STATES(body_zone)))
	// 	owner.AddComponent(/datum/component/fishing_spot, /datum/fish_source/surgery) // no-op if they already have one
	// else if(HAS_SURGERY_STATE(old_state, ALL_SURGERY_FISH_STATES(body_zone)))
	// 	qdel(owner.GetComponent(/datum/component/fishing_spot))

/obj/item/bodypart/vv_edit_var(vname, vval)
	if(vname != NAMEOF(src, surgery_state))
		return ..()

	var/old_state = surgery_state
	. = ..()
	update_surgical_state(old_state, surgery_state ^ old_state)

/// Adds biostate to the limb and ensures surgical states are updated accordingly
/obj/item/bodypart/proc/add_biostate(new_biostate)
	if(biological_state & new_biostate)
		return

	var/had_skin = LIMB_HAS_SKIN(src)
	var/had_bones = LIMB_HAS_BONES(src)
	var/had_vessels = LIMB_HAS_VESSELS(src)

	biological_state |= new_biostate

	if(!had_skin && LIMB_HAS_SKIN(src))
		remove_surgical_state(SKINLESS_SURGERY_STATES)
	if(!had_bones && LIMB_HAS_BONES(src))
		remove_surgical_state(BONELESS_SURGERY_STATES)
	if(!had_vessels && LIMB_HAS_VESSELS(src))
		remove_surgical_state(VESSELLESS_SURGERY_STATES)
	if(new_biostate & BIO_BLOODED)
		refresh_bleed_rate()

/// Removes biostate from the limb and ensures surgical states are updated accordingly
/obj/item/bodypart/proc/remove_biostate(old_biostate)
	if(!(biological_state & old_biostate))
		return

	biological_state &= ~old_biostate
	if(!LIMB_HAS_SKIN(src))
		add_surgical_state(SKINLESS_SURGERY_STATES)
	if(!LIMB_HAS_BONES(src))
		add_surgical_state(BONELESS_SURGERY_STATES)
	if(!LIMB_HAS_VESSELS(src))
		add_surgical_state(VESSELLESS_SURGERY_STATES)
	if(old_biostate & BIO_BLOODED)
		refresh_bleed_rate()
