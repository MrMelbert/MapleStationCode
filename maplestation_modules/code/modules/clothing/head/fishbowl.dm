// fishbowl
/obj/item/clothing/head/hats/fishbowl
	name = "fishbowl"
  	abstract_type = /obj/item/clothing/head/hats	
	icon = 'maplestation_modules/icons/obj/clothing/head/fishbowl.dmi'
	worn_icon = 'maplestation_modules/icons/mob/clothing/head/fishbowl.dmi'
//	icon_state = "fishbowl"
	desc = "A classic glass fishbowl, fitted with a rubber gasket and tube for use as a jury-rigged space helmet. The glass is quite thick."
//	inhand_icon_state = "fishbowl"
	armor_type = /datum/armor/hats_fishbowl
	strip_delay = 50
	flags_cover = HEADCOVERSEYES | HEADCOVERSMOUTH | PEPPERPROOF
	clothing_flags = STOPSPRESSUREDAMAGE | THICKMATERIAL | STACKABLE_HELMET_EXEMPT | HEADINTERNALS
	interaction_flags_click = NEED_DEXTERITY
	min_cold_protection_temperature = SPACE_HELM_MIN_TEMP_PROTECT
	max_heat_protection_temperature = SPACE_HELM_MAX_TEMP_PROTECT
	flash_protect = FLASH_PROTECTION_NONE
	strip_delay = 50
	equip_delay_other = 50
	resistance_flags = NONE
	dog_fashion = null
	sound_vary = TRUE
	equip_sound = 'sound/items/handling/helmet/helmet_equip1.ogg'
	pickup_sound = 'sound/items/handling/helmet/helmet_pickup1.ogg'
	drop_sound = 'sound/items/handling/helmet/helmet_drop1.ogg'

/datum/armor/hats_fishbowl
	bio = 100
