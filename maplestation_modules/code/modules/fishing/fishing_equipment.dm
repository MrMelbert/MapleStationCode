/obj/item/storage/bag/fishing
	name = "fishing bag"
	desc = "A vibrant bag for storing caught fish."
	icon = 'maplestation_modules/icons/obj/storage/fishbag.dmi'
	icon_state = "fishing_bag"
	worn_icon_state = "fishing_bag"
	resistance_flags = FLAMMABLE
	custom_price = PAYCHECK_CREW * 3
	///How much holding this affects fishing difficulty
	var/fishing_modifier = -2

/obj/item/storage/bag/fishing/Initialize(mapload)
	. = ..()
	atom_storage.max_specific_storage = WEIGHT_CLASS_NORMAL
	atom_storage.max_total_storage = 24 // Up to 8 normal fish
	atom_storage.max_slots = 21
	atom_storage.set_holdable(/obj/item/fish)
	AddComponent(/datum/component/adjust_fishing_difficulty, fishing_modifier, ITEM_SLOT_HANDS)

/obj/item/storage/bag/fishing/carpskin
	name = "carpskin fishing bag"
	desc = "A dapper fishing bag made from carpskin. You can store quite a lot of fishing gear in the small pockets formed by larger scales."
	icon_state = "fishing_bag_carpskin"
	worn_icon_state = "fishing_bag_carpskin"
	resistance_flags = ACID_PROOF
	storage_type = /datum/storage/carpskin_bag
	fishing_modifier = -4

/obj/item/storage/bag/fishing/carpskin/Initialize(mapload)
	. = ..()
	atom_storage.max_total_storage = 42 // Up to 14 normal fish, but we're assuming that you'll be storing a bunch of gear as well
	atom_storage.set_holdable(list(
		/obj/item/fish,
		/obj/item/fishing_line,
		/obj/item/fishing_hook,
		/obj/item/fishing_lure,
		/obj/item/fish_analyzer,
		/obj/item/bait_can,
	))

/obj/item/fishing_line/reinforced
	line_color = "#2aae34"

/obj/item/fishing_line/bouncy
	line_color = "#af221f"
