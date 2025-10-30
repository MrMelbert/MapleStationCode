/obj/item/organ/ears/fox
	name = "fox ears"
	icon = 'icons/obj/clothing/head/costume.dmi'
	worn_icon = 'icons/mob/clothing/head/costume.dmi'
	icon_state = "kitty"
	visual = TRUE
	damage_multiplier = 2

	bodypart_overlay = /datum/bodypart_overlay/mutant/cat_ears
	associated_sprite_accessory = /datum/sprite_accessory/ears
	sprite_accessory_override = /datum/sprite_accessory/ears/fox
	organ_flags = parent_type::organ_flags | ORGAN_HAS_DNA | ORGAN_OPTIONAL
