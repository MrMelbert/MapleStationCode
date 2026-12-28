/datum/animid_type/fox
	id = "Fox"
	components = list(
		MUTANT_ORGANS = list(/obj/item/organ/tail/fox_animid = "Fox"),
		ORGAN_SLOT_EARS = /obj/item/organ/ears/fox_animid,
		ORGAN_SLOT_TONGUE = /obj/item/organ/tongue/fox_animid,
	)

	name = "Vulpinid"
	icon = FA_ICON_FIRE_FLAME_CURVED

/obj/item/organ/ears/fox_animid
	name = "fox ears"
	desc = "A pair of large, pointed ears belonging to a fox."
	visual = TRUE
	damage_multiplier = 2

	bodypart_overlay = /datum/bodypart_overlay/mutant/ears/fox_animid
	associated_sprite_accessory = /datum/sprite_accessory/ears_fox

	eavesdrop_bonus = 2

/datum/bodypart_overlay/mutant/ears/fox_animid
	feature_key = "fox_ears"

// Fox ears sprite accessory - sprites ported from Effigy
/datum/sprite_accessory/ears_fox
	icon = 'maplestation_modules/icons/mob/ears/fox.dmi'
	em_block = TRUE

/datum/sprite_accessory/ears_fox/standard
	name = "Fox"
	icon_state = "fox"

/datum/sprite_accessory/ears_fox/dark
	name = "Fox (Dark)"
	icon_state = "dark"

/datum/sprite_accessory/ears_fox/light
	name = "Fox (Light)"
	icon_state = "light"

// https://github.com/Skyrat-SS13/Skyrat-tg/pull/17913
/datum/sprite_accessory/ears_fox/four
	name = "Four Fox"
	icon_state = "four"

/datum/sprite_accessory/ears_fox/fennec
	name = "Fennec"
	icon_state = "fennec"

/datum/preference/choiced/species_feature/fox_ears
	savefile_key = "feature_fox_ears"
	savefile_identifier = PREFERENCE_CHARACTER
	category = PREFERENCE_CATEGORY_FEATURES
	relevant_organ = /obj/item/organ/ears/fox_animid
	should_generate_icons = TRUE

/datum/preference/choiced/species_feature/fox_ears/icon_for(value)
	return GENERATE_HEAD_ICON(value)

// Fox tail organ
/obj/item/organ/tail/fox_animid
	name = "fox tail"
	desc = "A bushy tail belonging to a fox."
	visual = TRUE
	wag_flags = WAG_ABLE

	bodypart_overlay = /datum/bodypart_overlay/mutant/tail/fox_animid
	associated_sprite_accessory = /datum/sprite_accessory/fox_tail

/datum/bodypart_overlay/mutant/tail/fox_animid
	feature_key = "fox_tail"
	color_source = ORGAN_COLOR_HAIR

// Fox tail sprite accessory
/datum/sprite_accessory/fox_tail
	icon = 'maplestation_modules/icons/mob/tails/fox.dmi'
	em_block = TRUE

/datum/sprite_accessory/fox_tail/standard
	name = "Fox"
	icon_state = "fox"

/datum/sprite_accessory/fox_tail/fivefox
	name = "Five Fox"
	icon_state = "fivefox"

// Sprite ported from Effigy
/datum/sprite_accessory/fox_tail/fennec
	name = "Fennec"
	icon_state = "fennec"

/datum/sprite_accessory/fox_tail/low
	name = "Low"
	icon_state = "lower"

/datum/sprite_accessory/fox_tail/swoop
	name = "Swoop"
	icon_state = "swoop"

/datum/sprite_accessory/fox_tail/long
	name = "Long"
	icon_state = "long"

/datum/sprite_accessory/fox_tail/long/alt
	name = "Long (Alt)"
	icon_state = "long_alt"

/datum/preference/choiced/species_feature/fox_tail
	savefile_key = "feature_fox_tail"
	savefile_identifier = PREFERENCE_CHARACTER
	category = PREFERENCE_CATEGORY_FEATURES
	relevant_organ = /obj/item/organ/tail/fox_animid
	should_generate_icons = TRUE

/datum/preference/choiced/species_feature/fox_tail/icon_for(value)
	return GENERATE_TAIL_ICON(value)

/obj/item/organ/tongue/fox_animid
	name = "fox tongue"
	desc = "A long, rough tongue belonging to a fox."

	liked_foodtypes = MEAT | BUGS
	disliked_foodtypes = NUTS | CLOTH | GROSS
	toxic_foodtypes = TOXIC | SUGAR
