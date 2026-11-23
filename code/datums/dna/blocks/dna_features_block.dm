/datum/dna_block/feature/mutant_color
	block_length = DNA_BLOCK_SIZE_COLOR
	feature_key = FEATURE_MUTANT_COLOR

/datum/dna_block/feature/mutant_color/create_unique_block(mob/living/carbon/human/target)
	return sanitize_hexcolor(target.dna.features[feature_key], include_crunch = FALSE)

/datum/dna_block/feature/mutant_color/apply_to_mob(mob/living/carbon/human/target, dna_hash)
	target.dna.features[feature_key] = sanitize_hexcolor(get_block(dna_hash))

/datum/dna_block/feature/ethereal_color
	block_length = DNA_BLOCK_SIZE_COLOR
	feature_key = FEATURE_ETHEREAL_COLOR

/datum/dna_block/feature/ethereal_color/create_unique_block(mob/living/carbon/human/target)
	return sanitize_hexcolor(target.dna.features[FEATURE_ETHEREAL_COLOR], include_crunch = FALSE)

/datum/dna_block/feature/ethereal_color/apply_to_mob(mob/living/carbon/human/target, dna_hash)
	target.dna.features[feature_key] = sanitize_hexcolor(get_block(dna_hash))

/// Features tied to a sprite accessory
/datum/dna_block/feature/accessory
	abstract_type = /datum/dna_block/feature/accessory

/datum/dna_block/feature/accessory/New(obj/item/organ/base_type)
	. = ..()
	feature_key = base_type::bodypart_overlay::feature_key
	key = base_type

/datum/dna_block/feature/accessory/create_unique_block(mob/living/carbon/human/target)
	var/block_value = SSaccessories.feature_list[feature_key].Find(target.dna.features[feature_key])
	var/max_value = length(SSaccessories.feature_list[feature_key])
	return construct_block(block_value, max_value)

/datum/dna_block/feature/accessory/apply_to_mob(mob/living/carbon/human/target, dna_hash)
	var/block_value = get_block(dna_hash)
	var/max_value = length(SSaccessories.feature_list[feature_key])
	var/deconstructed = deconstruct_block(block_value, max_value)
	target.dna.features[feature_key] = SSaccessories.feature_list[feature_key][deconstructed]

/datum/dna_block/feature/accessory/moth
	feature_key = FEATURE_MOTH_WINGS

/datum/dna_block/feature/accessory/moth/create_unique_block(mob/living/carbon/human/target)
	if(target.dna.features[feature_key] == "Burnt Off")
		return random_string(block_length, GLOB.hex_characters)
	return ..()
