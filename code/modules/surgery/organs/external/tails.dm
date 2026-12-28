///Tail parent, it doesn't do very much.
/obj/item/organ/tail
	name = "tail"
	desc = "A severed tail. What did you cut this off of?"
	icon_state = "severedtail"
	w_class = WEIGHT_CLASS_NORMAL

	zone = BODY_ZONE_PRECISE_GROIN
	slot = ORGAN_SLOT_EXTERNAL_TAIL

	associated_sprite_accessory = /datum/sprite_accessory/tails/cat
	restyle_flags = EXTERNAL_RESTYLE_FLESH

	// defaults to cat, but the parent type shouldn't be created regardless
	bodypart_overlay = /datum/bodypart_overlay/mutant/tail/cat

	organ_flags = parent_type::organ_flags | ORGAN_EXTERNAL | ORGAN_HAS_DNA | ORGAN_OPTIONAL

	///Does this tail have a wagging sprite, and is it currently wagging?
	var/wag_flags = NONE
	///The overlay for tail spines, if any
	var/datum/bodypart_overlay/mutant/tail_spines/tail_spines_overlay

/obj/item/organ/tail/proc/is_tailed_species(mob/living/carbon/who)
	for(var/tail_type in who.dna.species.mutant_organs)
		if(ispath(tail_type, /obj/item/organ/tail))
			return TRUE
	return FALSE

/obj/item/organ/tail/on_mob_insert(mob/living/carbon/organ_owner, special, movement_flags)
	. = ..()
	organ_owner.clear_mood_event("tail_lost")
	organ_owner.clear_mood_event("tail_balance_lost")

	if(!is_tailed_species(organ_owner))
		wag_flags &= ~WAG_ABLE
		return
	if(special)
		return

	var/moodlet_type = is_type_in_list(src, organ_owner.dna.species.mutant_organs) ? /datum/mood_event/tail_regained_right : /datum/mood_event/tail_regained_wrong
	organ_owner.add_mood_event("tail_regained", moodlet_type)

/obj/item/organ/tail/on_bodypart_insert(obj/item/bodypart/bodypart)
	var/obj/item/organ/spines/our_spines = bodypart.owner.get_organ_slot(ORGAN_SLOT_EXTERNAL_SPINES)
	if(our_spines)
		try_insert_tail_spines(bodypart)
	return ..()

/obj/item/organ/tail/on_bodypart_remove(obj/item/bodypart/bodypart)
	remove_tail_spines(bodypart)
	return ..()

/// If the owner has spines and an appropriate overlay exists, add a tail spines overlay.
/obj/item/organ/tail/proc/try_insert_tail_spines(obj/item/bodypart/bodypart)
	// Don't insert another overlay if there already is one.
	if(tail_spines_overlay)
		return
	// If this tail doesn't have a valid set of tail spines, don't insert them
	var/datum/sprite_accessory/tails/tail_sprite_datum = bodypart_overlay.sprite_datum
	if(!istype(tail_sprite_datum))
		return
	var/tail_spine_key = tail_sprite_datum.spine_key
	if(!tail_spine_key)
		return

	tail_spines_overlay = new
	tail_spines_overlay.tail_spine_key = tail_spine_key
	var/feature_name = bodypart.owner.dna.features[/datum/bodypart_overlay/mutant/spines::feature_key] //tail spines don't live in DNA, but share feature names with regular spines
	tail_spines_overlay.set_appearance_from_name(feature_name)
	bodypart.add_bodypart_overlay(tail_spines_overlay)

/// If we have a tail spines overlay, delete it
/obj/item/organ/tail/proc/remove_tail_spines(obj/item/bodypart/bodypart)
	if(!tail_spines_overlay)
		return
	bodypart.remove_bodypart_overlay(tail_spines_overlay)
	QDEL_NULL(tail_spines_overlay)

/obj/item/organ/tail/on_mob_remove(mob/living/carbon/organ_owner, special)
	. = ..()
	organ_owner.clear_mood_event("tail_regained")

	if(initial(wag_flags) & WAG_ABLE)
		wag_flags |= WAG_ABLE

	if(wag_flags & WAG_WAGGING)
		stop_wag(organ_owner)

	if(is_type_in_list(src, organ_owner.dna.species.mutant_organs))
		organ_owner.add_mood_event("tail_lost", /datum/mood_event/tail_lost)
		organ_owner.add_mood_event("tail_balance_lost", /datum/mood_event/tail_balance_lost)

///We need some special behaviour for accessories, wrapped here so we can easily add more interactions later
///Accepts an optional timeout after which we remove the tail wagging
///Returns false if the wag worked, true otherwise
/obj/item/organ/tail/proc/start_wag(mob/living/carbon/organ_owner, stop_after = INFINITY)
	if(wag_flags & WAG_WAGGING || !(wag_flags & WAG_ABLE)) // we are already wagging
		return FALSE
	if(organ_owner.stat >= SOFT_CRIT || HAS_TRAIT(organ_owner, TRAIT_KNOCKEDOUT) || organ_owner != owner) // no wagging when owner is dead or tail has been disembodied
		return FALSE

	if(stop_after != INFINITY)
		addtimer(CALLBACK(src, PROC_REF(stop_wag), organ_owner), stop_after, TIMER_STOPPABLE|TIMER_DELETE_ME)

	var/datum/bodypart_overlay/mutant/tail/accessory = bodypart_overlay
	wag_flags |= WAG_WAGGING
	accessory.wagging = TRUE
	if(tail_spines_overlay) //if there are spines, they should wag with the tail
		tail_spines_overlay.wagging = TRUE
	organ_owner.update_body_parts()
	RegisterSignals(organ_owner, list(COMSIG_MOB_STATCHANGE, SIGNAL_ADDTRAIT(TRAIT_KNOCKEDOUT)), PROC_REF(owner_stat_change))
	return TRUE

/obj/item/organ/tail/proc/owner_stat_change(mob/living/carbon/organ_owner) // Resisting the urge to replace owner with daddy
	SIGNAL_HANDLER
	if(organ_owner.stat >= SOFT_CRIT || HAS_TRAIT(organ_owner, TRAIT_KNOCKEDOUT))
		stop_wag(organ_owner)

///We need some special behaviour for accessories, wrapped here so we can easily add more interactions later
///Returns false if the wag stopping worked, true otherwise
/obj/item/organ/tail/proc/stop_wag(mob/living/carbon/organ_owner)
	if(!(wag_flags & WAG_ABLE))
		return FALSE

	var/succeeded = FALSE
	if(wag_flags & WAG_WAGGING)
		wag_flags &= ~WAG_WAGGING
		succeeded = TRUE

	var/datum/bodypart_overlay/mutant/tail/tail_overlay = bodypart_overlay
	tail_overlay.wagging = FALSE
	if(tail_spines_overlay) //if there are spines, they should stop wagging with the tail
		tail_spines_overlay.wagging = FALSE
	if(isnull(organ_owner))
		return succeeded

	organ_owner.update_body_parts()
	UnregisterSignal(organ_owner, list(COMSIG_MOB_STATCHANGE, SIGNAL_ADDTRAIT(TRAIT_KNOCKEDOUT)))
	return succeeded

/obj/item/organ/tail/proc/get_butt_sprite()
	return null

///Tail parent type, with wagging functionality
/datum/bodypart_overlay/mutant/tail
	layers = list(
		EXTERNAL_FRONT = BODY_FRONT_LAYER,
		EXTERNAL_BEHIND = BODY_BEHIND_LAYER,
	)
	dyable = TRUE
	offset_location = ENTIRE_BODY
	/// Tracks if it's currently wagging or not
	var/wagging = FALSE
	/// If TRUE the tail is shown when over supported suits like space suits
	var/mesh_in_suits = FALSE

/datum/bodypart_overlay/mutant/tail/get_base_icon_state()
	return "[wagging ? "wagging_" : ""][sprite_datum.icon_state]" //add the wagging tag if we be wagging

/datum/bodypart_overlay/mutant/tail/can_draw_on_bodypart(obj/item/bodypart/bodypart_owner, mob/living/carbon/owner)
	if(!(bodypart_owner.owner?.obscured_slots & HIDETAIL))
		return ..()
	if(!mesh_in_suits)
		return FALSE
	if(locate(/datum/bodypart_texture/mesh) in bodypart_owner.bodypart_overlays)
		return ..()
	return FALSE

/obj/item/organ/tail/cat
	name = "cat tail"

	bodypart_overlay = /datum/bodypart_overlay/mutant/tail/cat
	associated_sprite_accessory = /datum/sprite_accessory/tails/cat
	wag_flags = WAG_ABLE

/obj/item/organ/tail/cat/get_butt_sprite()
	return BUTT_SPRITE_CAT

///Cat tail bodypart overlay
/datum/bodypart_overlay/mutant/tail/cat
	feature_key = "tail_cat"
	color_source = ORGAN_COLOR_HAIR

/obj/item/organ/tail/monkey
	name = "monkey tail"

	bodypart_overlay = /datum/bodypart_overlay/mutant/tail/monkey
	associated_sprite_accessory = /datum/sprite_accessory/tails/monkey
	organ_flags = (parent_type::organ_flags | ORGAN_EXTERNAL) & ~ORGAN_HAS_DNA

///Monkey tail bodypart overlay
/datum/bodypart_overlay/mutant/tail/monkey
	color_source = NONE
	feature_key = "tail_monkey"

/obj/item/organ/tail/lizard
	name = "lizard tail"
	desc = "A severed lizard tail. Somewhere, no doubt, a lizard hater is very pleased with themselves."
	w_class = WEIGHT_CLASS_BULKY

	bodypart_overlay = /datum/bodypart_overlay/mutant/tail/lizard
	associated_sprite_accessory = /datum/sprite_accessory/tails/lizard

	wag_flags = WAG_ABLE

///Lizard tail bodypart overlay datum
/datum/bodypart_overlay/mutant/tail/lizard
	feature_key = "tail_lizard"
	mesh_in_suits = TRUE
	color_source = ORGAN_COLOR_MUTANT_OVERRIDE // NON-MODULE CHANGE
	draw_on_husks = HUSK_OVERLAY_GRAYSCALE

/obj/item/organ/tail/lizard/fake
	name = "fabricated lizard tail"
	desc = "A fabricated severed lizard tail. This one's made of synthflesh. Probably not usable for lizard wine."

///Bodypart overlay for tail spines. Handled by the tail - has no actual organ associated.
/datum/bodypart_overlay/mutant/tail_spines
	color_source = ORGAN_COLOR_MUTANT_OVERRIDE // NON-MODULE CHANGE
	layers = list(
		EXTERNAL_ADJACENT = BODY_ADJ_LAYER,
		EXTERNAL_BEHIND = BODY_BEHIND_LAYER
	)
	feature_key = "tailspines"
	draw_on_husks = HUSK_OVERLAY_GRAYSCALE
	offset_location = ENTIRE_BODY
	///Spines wag when the tail does
	var/wagging = FALSE
	/// Key for tail spine states, depends on the shape of the tail. Defined in the tail sprite datum.
	var/tail_spine_key = NONE

/datum/bodypart_overlay/mutant/tail_spines/get_base_icon_state()
	return (!isnull(tail_spine_key) ? "[tail_spine_key]_" : "") + (wagging ? "wagging_" : "") + sprite_datum.icon_state // Select the wagging state if appropriate

/datum/bodypart_overlay/mutant/tail_spines/can_draw_on_bodypart(obj/item/bodypart/bodypart_owner, mob/living/carbon/owner)
	return ..() && !(bodypart_owner.owner?.obscured_slots & HIDEJUMPSUIT)

/datum/bodypart_overlay/mutant/tail_spines/set_dye_color(new_color, obj/item/organ/organ)
	dye_color = new_color //no update_body_parts() call, tail/set_dye_color will do it.
