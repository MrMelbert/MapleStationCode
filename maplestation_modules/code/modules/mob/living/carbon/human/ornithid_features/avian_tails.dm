

/obj/item/organ/tail/avian
	name = "avian tail"
	desc = "This tail belongs to an ornithid. Used to."
	bodypart_overlay = /datum/bodypart_overlay/mutant/tail/avian
	associated_sprite_accessory = /datum/sprite_accessory/tails/avian
	organ_flags = parent_type::organ_flags | ORGAN_HAS_DNA
	// I will NOT be adding wagging. for a variety of reasons, chief of which being I am NOT animating all of the sprites
	// and because with how bird tails work, this would basically just be twerking. Fuck you.

/datum/bodypart_overlay/mutant/tail/avian
	feature_key = "tail_avian"
	layers = list(
		EXTERNAL_FRONT = BODY_FRONT_LAYER,
		EXTERNAL_BEHIND = BODY_BEHIND_LAYER,
	)
	color_source = ORGAN_COLOR_OVERRIDE
	mesh_in_suits = TRUE

/datum/bodypart_overlay/mutant/tail/avian/inherit_color(obj/item/bodypart/ownerlimb, force)
	draw_color = ownerlimb?.owner?.dna?.features[FEATURE_FEATHER_COLOR] || "#FFFFFF"
	return TRUE

/datum/sprite_accessory/tails/avian
	icon = 'maplestation_modules/icons/mob/ornithidfeatures.dmi'

/datum/sprite_accessory/tails/avian/eagle
	name = "Eagle"
	icon_state = "eagle"

/datum/sprite_accessory/tails/avian/swallow
	name = "Swallow"
	icon_state = "swallow"

// continue additional tails from here
