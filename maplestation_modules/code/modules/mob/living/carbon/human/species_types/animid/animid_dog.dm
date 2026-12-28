/datum/animid_type/dog
	id = "Dog"
	components = list(
		ORGAN_SLOT_TONGUE = /obj/item/organ/tongue/dog,
		MUTANT_ORGANS = list(/obj/item/organ/tail/dog = "Straight"),
		ORGAN_SLOT_EARS = /obj/item/organ/ears/dog,
	)

	name = "Canid"
	icon = FA_ICON_DOG

/datum/animid_type/dog/get_extra_perks()
	var/list/to_add = list()

	to_add += list(
		list(
			SPECIES_PERK_TYPE = SPECIES_NEUTRAL_PERK,
			SPECIES_PERK_ICON = FA_ICON_GRIN_TONGUE_SQUINT,
			SPECIES_PERK_NAME = "Sensitive Sniffer",
			SPECIES_PERK_DESC = "[name]s have a strong sense of smell. \
				Pleasant and unpleasant odors alike are more potent to them.",
		),
	)

	return to_add

/obj/item/organ/tongue/dog
	name = "dog tongue"
	desc = "A long, rough tongue belonging to a dog."

	liked_foodtypes = MEAT | JUNKFOOD | DAIRY  // they don't mind gore / raw / gross but they also don't like it
	disliked_foodtypes = VEGETABLES | FRUIT | NUTS // most of them don't like their veggies tho
	toxic_foodtypes = TOXIC | SUGAR // chocolate

	smell_sensitivity = SMELL_INTENSITY_MODERATE // ups all smells a bit

/obj/item/organ/ears/dog
	name = "dog ears"
	desc = "A pair of furry ears belonging to a dog."
	visual = TRUE
	damage_multiplier = 1.5

	bodypart_overlay = /datum/bodypart_overlay/mutant/ears/dog
	associated_sprite_accessory = /datum/sprite_accessory/ears_dog
	eavesdrop_bonus = 2

/datum/bodypart_overlay/mutant/ears/dog
	feature_key = "dog_ears"
	color_source = ORGAN_COLOR_HAIR

// Dog ears sprite accessory - sprites ported from Effigy
/datum/sprite_accessory/ears_dog
	icon = 'maplestation_modules/icons/mob/ears/dog.dmi'
	em_block = TRUE

/datum/sprite_accessory/ears_dog/fold
	name = "Fold"
	icon_state = "fold"

/datum/sprite_accessory/ears_dog/husky
	name = "Husky"
	icon_state = "husky"

/datum/sprite_accessory/ears_dog/lab
	name = "Labrador"
	icon_state = "lab"

/datum/sprite_accessory/ears_dog/pointed
	name = "Pointed"
	icon_state = "pointed"

/datum/sprite_accessory/ears_dog/perky
	name = "Perky"
	icon_state = "perky"

/datum/sprite_accessory/ears_dog/wolf
	name = "Wolf (Light)"
	icon_state = "wolf"

/datum/sprite_accessory/ears_dog/wolf/dark
	name = "Wolf (Dark)"
	icon_state = "dark_wolf"

/datum/preference/choiced/species_feature/dog_ears
	savefile_key = "feature_dog_ears"
	savefile_identifier = PREFERENCE_CHARACTER
	category = PREFERENCE_CATEGORY_FEATURES
	relevant_organ = /obj/item/organ/ears/dog
	should_generate_icons = TRUE

/datum/preference/choiced/species_feature/dog_ears/icon_for(value)
	return GENERATE_HEAD_ICON(value)

/obj/item/organ/tail/dog
	name = "dog tail"
	desc = "A furry tail belonging to a dog."
	visual = TRUE

	bodypart_overlay = /datum/bodypart_overlay/mutant/tail/dog
	associated_sprite_accessory = /datum/sprite_accessory/dog_tail

/datum/bodypart_overlay/mutant/tail/dog
	feature_key = "dog_tail"
	color_source = ORGAN_COLOR_HAIR

// Dog tail sprite accessory - sprites ported from Effigy
/datum/sprite_accessory/dog_tail
	icon = 'maplestation_modules/icons/mob/tails/dog.dmi'
	em_block = TRUE

/datum/sprite_accessory/dog_tail/husky
	name = "Husky"
	icon_state = "husky"

/datum/sprite_accessory/dog_tail/lab
	name = "Labrador"
	icon_state = "lab"

/datum/sprite_accessory/dog_tail/drop
	name = "Droplet"
	icon_state = "drop"

/datum/sprite_accessory/dog_tail/straight
	name = "Straight"
	icon_state = "straight"

/datum/sprite_accessory/dog_tail/wolf
	name = "Wolf"
	icon_state = "wolf"

/datum/preference/choiced/species_feature/dog_tail
	savefile_key = "feature_dog_tail"
	savefile_identifier = PREFERENCE_CHARACTER
	category = PREFERENCE_CATEGORY_FEATURES
	relevant_organ = /obj/item/organ/tail/dog
	should_generate_icons = TRUE

/datum/preference/choiced/species_feature/dog_tail/icon_for(value)
	return GENERATE_TAIL_ICON(value)
