/datum/loadout_item/pocket_items/enchanted_tarot
	name = "Deck of Enchanted Tarot Cards"
	item_path = /obj/item/toy/cards/deck/enchanted_tarot

/datum/loadout_item/pocket_items/enchanted_tarot/get_item_information()
	. = ..()
	.[FA_ICON_MASKS_THEATER] = "Character item"
