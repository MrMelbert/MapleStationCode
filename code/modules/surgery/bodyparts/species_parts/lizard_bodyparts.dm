#define LIZARD_ZOMBIE_COLOR "#508556" // slightly greyer than normal because lizard blood is green

/obj/item/bodypart/head/lizard
	icon_greyscale = 'icons/mob/human/species/lizard/bodyparts.dmi'
	limb_id = SPECIES_LIZARD
	is_dimorphic = FALSE
	head_flags = HEAD_LIPS|HEAD_EYESPRITES|HEAD_EYECOLOR|HEAD_EYEHOLES|HEAD_DEBRAIN
	teeth_count = 72
	zombie_color = LIZARD_ZOMBIE_COLOR

/obj/item/bodypart/chest/lizard
	icon_greyscale = 'icons/mob/human/species/lizard/bodyparts.dmi'
	limb_id = SPECIES_LIZARD
	is_dimorphic = TRUE
	wing_types = list(/obj/item/organ/wings/functional/dragon)
	acceptable_bodyshape = parent_type::acceptable_bodyshape | BODYSHAPE_DIGITIGRADE
	zombie_color = LIZARD_ZOMBIE_COLOR

/obj/item/bodypart/chest/lizard/get_butt_sprite()
	return BUTT_SPRITE_LIZARD

/obj/item/bodypart/arm/left/lizard
	icon_greyscale = 'icons/mob/human/species/lizard/bodyparts.dmi'
	limb_id = SPECIES_LIZARD
	unarmed_attack_verbs = list("slash", "scratch", "claw")
	grappled_attack_verb = "lacerate"
	unarmed_attack_effect = ATTACK_EFFECT_CLAW
	unarmed_attack_sound = 'sound/items/weapons/slash.ogg'
	unarmed_miss_sound = 'sound/items/weapons/slashmiss.ogg'
	zombie_color = LIZARD_ZOMBIE_COLOR

/obj/item/bodypart/arm/right/lizard
	icon_greyscale = 'icons/mob/human/species/lizard/bodyparts.dmi'
	limb_id = SPECIES_LIZARD
	unarmed_attack_verbs = list("slash", "scratch", "claw")
	grappled_attack_verb = "lacerate"
	unarmed_attack_effect = ATTACK_EFFECT_CLAW
	unarmed_attack_sound = 'sound/items/weapons/slash.ogg'
	unarmed_miss_sound = 'sound/items/weapons/slashmiss.ogg'
	zombie_color = LIZARD_ZOMBIE_COLOR

/obj/item/bodypart/arm/left/lizard/ashwalker
	bodypart_traits = list(TRAIT_CHUNKYFINGERS)

/obj/item/bodypart/arm/right/lizard/ashwalker
	bodypart_traits = list(TRAIT_CHUNKYFINGERS)

/obj/item/bodypart/leg/left/lizard
	icon_greyscale = 'icons/mob/human/species/lizard/bodyparts.dmi'
	limb_id = SPECIES_LIZARD
	zombie_color = LIZARD_ZOMBIE_COLOR

/obj/item/bodypart/leg/right/lizard
	icon_greyscale = 'icons/mob/human/species/lizard/bodyparts.dmi'
	limb_id = SPECIES_LIZARD
	zombie_color = LIZARD_ZOMBIE_COLOR

/// Checks if this mob is wearing anything that does not have a valid sprite set for digitigrade legs
/mob/living/carbon/proc/is_digitigrade_squished()
	var/obj/item/clothing/shoes/worn_shoes = get_item_by_slot(ITEM_SLOT_FEET)
	var/obj/item/clothing/under/worn_suit = get_item_by_slot(ITEM_SLOT_OCLOTHING)
	var/obj/item/clothing/under/worn_uniform = get_item_by_slot(ITEM_SLOT_ICLOTHING)

	var/uniform_compatible = isnull(worn_uniform) \
		|| !(worn_uniform.item_flags & IN_INVENTORY) \
		|| (worn_uniform.supports_variations_flags & DIGITIGRADE_VARIATIONS) \
		|| !(worn_uniform.body_parts_covered & LEGS) \
		|| (obscured_slots & HIDEJUMPSUIT) // If suit hides our jumpsuit, it doesn't matter if it squishes

	var/suit_compatible = isnull(worn_suit) \
		|| !(worn_suit.item_flags & IN_INVENTORY) \
		|| (worn_suit.supports_variations_flags & DIGITIGRADE_VARIATIONS) \
		|| !(worn_suit.body_parts_covered & LEGS)

	var/shoes_compatible = isnull(worn_shoes) \
		|| !(worn_shoes.item_flags & IN_INVENTORY) \
		|| (worn_shoes.supports_variations_flags & DIGITIGRADE_VARIATIONS)

	return !uniform_compatible || !suit_compatible || !shoes_compatible

/obj/item/bodypart/leg/left/digitigrade
	icon_greyscale = 'icons/mob/human/species/lizard/bodyparts.dmi'
	limb_id = BODYPART_ID_DIGITIGRADE
	bodyshape = BODYSHAPE_HUMANOID | BODYSHAPE_DIGITIGRADE
	footstep_type = FOOTSTEP_MOB_CLAW
	unarmed_damage_low = 10
	unarmed_damage_high = 15
	unarmed_effectiveness = 20
	zombie_color = LIZARD_ZOMBIE_COLOR
	var/alt_id = SPECIES_LIZARD

/obj/item/bodypart/leg/left/digitigrade/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/bodypart_sprint_buff, 5)
	AddElement(/datum/element/digitigrade_limb, alt_id, initial(limb_id))

/obj/item/bodypart/leg/right/digitigrade
	icon_greyscale = 'icons/mob/human/species/lizard/bodyparts.dmi'
	limb_id = BODYPART_ID_DIGITIGRADE
	bodyshape = BODYSHAPE_HUMANOID | BODYSHAPE_DIGITIGRADE
	footstep_type = FOOTSTEP_MOB_CLAW
	unarmed_damage_low = 10
	unarmed_damage_high = 15
	unarmed_effectiveness = 20
	zombie_color = LIZARD_ZOMBIE_COLOR
	var/alt_id = SPECIES_LIZARD

/obj/item/bodypart/leg/right/digitigrade/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/bodypart_sprint_buff, 5)
	AddElement(/datum/element/digitigrade_limb, alt_id, initial(limb_id))

#undef LIZARD_ZOMBIE_COLOR
