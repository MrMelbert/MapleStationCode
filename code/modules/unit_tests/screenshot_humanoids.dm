/// A screenshot test for every humanoid species with a handful of jobs.
/datum/unit_test/screenshot_humanoids

/datum/unit_test/screenshot_humanoids/Run()
	var/list/testable_species = subtypesof(/datum/species)

	// Test lizards as their own thing so we can get more coverage on their features
	var/mob/living/carbon/human/lizard = allocate(/mob/living/carbon/human/dummy/consistent)
	lizard.dna.set_species_features(list(
		/obj/item/organ/frills = /datum/sprite_accessory/frills/aquatic,
		/obj/item/organ/horns = /datum/sprite_accessory/horns/simple,
		/obj/item/organ/snout = /datum/sprite_accessory/snouts/sharplight,
		/obj/item/organ/tail/lizard = /datum/sprite_accessory/tails/lizard/ltiger,
		FEATURE_LEGS = NORMAL_LEGS,
		FEATURE_MUTANT_COLOR = "#099",
	))
	lizard.set_species(/datum/species/lizard)
	lizard.equipOutfit(/datum/outfit/job/engineer)
	test_screenshot("[/datum/species/lizard]", get_flat_icon_for_all_directions(lizard))
	testable_species -= /datum/species/lizard

	// let me have this
	var/mob/living/carbon/human/moth = allocate(/mob/living/carbon/human/dummy/consistent)
	moth.dna.set_species_features(list(
		/obj/item/organ/antennae = /datum/sprite_accessory/moth_antennae/firewatch,
		/obj/item/organ/wings/moth = /datum/sprite_accessory/moth_wings/firewatch,
		FEATURE_MOTH_MARKINGS = /datum/sprite_accessory/moth_markings/firewatch,
	))
	moth.set_species(/datum/species/moth)
	moth.equipOutfit(/datum/outfit/job/cmo, visualsOnly = TRUE)
	test_screenshot("[/datum/species/moth]", get_flat_icon_for_all_directions(moth))
	testable_species -= /datum/species/moth

	// More in depth test for slimes since they have a lot going on
	for (var/datum/species/slime_type as anything in typesof(/datum/species/jelly))
		var/mob/living/carbon/human/slime = allocate(/mob/living/carbon/human/dummy/consistent)
		slime.dna.features[FEATURE_MUTANT_COLOR] = COLOR_PINK
		slime.hairstyle = "Bob Hair 2"
		slime.hair_color = COLOR_RED // Should be forced to pink
		slime.set_species(slime_type)
		slime.equipOutfit(/datum/outfit/job/scientist/consistent)
		test_screenshot("[slime_type]", get_flat_icon_for_all_directions(slime))
		testable_species -= slime_type

	// Now we need to test all the animid types
	testable_species -= /datum/species/human/animid
	for(var/datum/animid_type/animid_type as anything in subtypesof(/datum/animid_type))
		var/mob/living/carbon/human/animid = allocate(/mob/living/carbon/human/dummy/consistent)
		animid.dna.features[FEATURE_ANIMID_TYPE] = animid_type::id
		animid.set_species(/datum/species/human/animid)
		animid.equipOutfit(/datum/outfit/job/cook/consistent)
		test_screenshot("[/datum/species/human/animid]_[animid_type::id]", get_flat_icon_for_all_directions(animid))

	// The rest of the species
	for (var/datum/species/species_type as anything in testable_species)
		test_screenshot("[species_type]", get_flat_icon_for_all_directions(make_dummy(species_type, /datum/outfit/job/assistant/consistent)))

/datum/unit_test/screenshot_humanoids/proc/make_dummy(species, job_outfit)
	var/mob/living/carbon/human/dummy/consistent/dummy = allocate(/mob/living/carbon/human/dummy/consistent)
	dummy.set_species(species)
	dummy.equipOutfit(job_outfit, visualsOnly = TRUE)
	return dummy
