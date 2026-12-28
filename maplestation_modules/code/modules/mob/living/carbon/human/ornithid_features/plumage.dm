// ear code here
/obj/item/organ/ears/avian
	name = "avian ears"
	desc = "A pair of feathery ears belonging to an ornithid. Formerly, though."
	// yes, this uses the default icon. Yellow TODO: make an organ sprite for this
	damage_multiplier = 1.5 // felinids take 2x ear damage, ornithids have other things to worry about (pain increase) so they get 1.5x

	bodypart_overlay = /datum/bodypart_overlay/mutant/plumage
	associated_sprite_accessory = /datum/sprite_accessory/plumage
	organ_flags = parent_type::organ_flags | ORGAN_HAS_DNA

// end ear code. begin plumage code, because i made the choice to make these a seperate organ back when felinid ears were turbo janky, now everything is shifting. TODO: merge these

/datum/bodypart_overlay/mutant/plumage
	feature_key = "ears_avian"
	layers = list(
		EXTERNAL_FRONT = BODY_FRONT_LAYER,
	)
	color_source = ORGAN_COLOR_OVERRIDE

/datum/bodypart_overlay/mutant/plumage/inherit_color(obj/item/bodypart/ownerlimb, force)
	draw_color = ownerlimb?.owner?.dna?.features[FEATURE_FEATHER_COLOR] || "#FFFFFF"
	return TRUE

/datum/bodypart_overlay/mutant/plumage/can_draw_on_bodypart(obj/item/bodypart/bodypart_owner, mob/living/carbon/owner)
	return ..() && !(bodypart_owner.owner?.obscured_slots & HIDEHAIR)

/datum/sprite_accessory/plumage
	icon = 'maplestation_modules/icons/mob/ornithidfeatures.dmi'

/datum/sprite_accessory/plumage/hermes
	name = "Hermes"
	icon_state = "hermes"

/datum/sprite_accessory/plumage/arched
	name = "Arched"
	icon_state = "arched"

/* /datum/sprite_accessory/plumage/kresnik // similar to tails (originally!), this is commented out for the time being.
	name = "Kresnik"
	icon_state = "kresnik" */
