/**
 * # The code for items that Volkan or his AIs make for others or gifts. Usually this is stuff made by CaLE, but may have been designed by Volkan or others
 */

//the BIG PDA that CaLE made for Airi.
/obj/item/modular_computer/pda/big
	name = "Robust PDA"
	desc = "A heavyduty PDA with big buttons, a super thick case, and big connectors."
	// icon = 'maplestation_modules/story_content/volkan_equipment/icons/pda.dmi'
	icon_state = "/obj/item/modular_computer/pda/big"
	post_init_icon_state = "pda"
	// base_icon_state = "tablet"
	greyscale_config = /datum/greyscale_config/tablet/big

/datum/greyscale_config/tablet/big
	name = "Robust PDA"
	icon_file = 'maplestation_modules/story_content/volkan_equipment/icons/pda.dmi'
	json_config = 'code/datums/greyscale/json_configs/_pda_big.json'


//An umbrella with pockets! A useful umbrella that CaLE thought up for the beach. Volkan designed the looks.

/obj/item/umbrella/pocketed
	name = "Umbrella with pockets"
	desc = "A very thick, high quality umbrella with pockets. Yes, it has pockets. The pockets zip up so your stuff doesn't fall out! It also has a fancy dampened spring system along with sturdy metal ribs that allows it to hold objects without it bending. It has a small metallic tag on the inside that says 'MERRY CHRISTMAS BY CaLE'"
	icon = 'maplestation_modules/story_content/volkan_equipment/icons/umbrellas.dmi'
	icon_state = "umbrella_pockets"
	post_init_icon_state = null

	inhand_icon_state = "umbrella_pockets_closed"
	lefthand_file = 'maplestation_modules/story_content/volkan_equipment/icons/umbrellas_inhand_lh.dmi'
	righthand_file = 'maplestation_modules/story_content/volkan_equipment/icons/umbrellas_inhand_rh.dmi'

	on_inhand_icon_state = "umbrella_pockets_on"

	//greyscale stuff
	greyscale_config = /datum/greyscale_config/umbrella_pocketed
	greyscale_config_inhand_left = /datum/greyscale_config/umbrella_pocketed_inhand_left
	greyscale_config_inhand_right = /datum/greyscale_config/umbrella_pocketed_inhand_right
	greyscale_colors = "#dddddd"
	/// If the item should be assigned a random color
	random_color = TRUE
	/// List of possible colors, christmas edition!!
	var/static/list/christmas_umbrella_colors = list(
		COLOR_RED,
		COLOR_GREEN,
		COLOR_WHITE
	)
	flags_1 = IS_PLAYER_COLORABLE_1

//this feels hacky but its the only way I can think of to overide the default colors. yes this does mean it overides the colors twice.
/obj/item/umbrella/pocketed/Initialize(mapload)
	. = ..()
	if(random_color)
		set_greyscale(colors = list(pick(christmas_umbrella_colors)))
	create_storage(storage_type = /datum/storage/pockets/pocket_umbrella)


/datum/storage/pockets/pocket_umbrella
	max_slots = 6
	max_specific_storage = WEIGHT_CLASS_SMALL
	attack_hand_interact = FALSE

