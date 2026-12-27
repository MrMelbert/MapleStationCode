// Wondertech plastic, doesn't use regular plastic as a basetype though

/obj/item/stack/sheet/thermoplast
	name = "thermoplast"
	desc = "A plastic nano-composite with many veins of heat-conducting and strengthening material."
	singular_name = "thermoplast block"
	icon = 'maplestation_modules/story_content/crit_equipment/icons/wondertech/thermoplast_stack.dmi'
	icon_state = "sheet-thermoplast"
	lefthand_file = 'maplestation_modules/story_content/crit_equipment/icons/wondertech/sheets_lefthand.dmi'
	righthand_file = 'maplestation_modules/story_content/crit_equipment/icons/wondertech/sheets_righthand.dmi'
	inhand_icon_state = "sheet-thermoplast"
	material_type = /datum/material/thermoplast
	merge_type = /obj/item/stack/sheet/thermoplast
	drop_sound = 'maplestation_modules/sound/items/drop/food.ogg'
	pickup_sound = 'maplestation_modules/sound/items/pickup/food.ogg'
	walltype = /turf/closed/wall/mineral/thermoplast

/obj/item/stack/sheet/thermoplast/five
	amount = 5

/obj/item/stack/sheet/thermoplast/twenty
	amount = 20

/obj/item/stack/sheet/thermoplast/fifty
	amount = 50

///Mix of the best stats of plastic and titanium
/datum/material/thermoplast
	name = "thermoplast"
	desc = "Thermoplast"
	color = "#c88219"
	greyscale_colors = "#c88219"
	strength_modifier = 1.3
	sheet_type = /obj/item/stack/sheet/thermoplast
	categories = list(MAT_CATEGORY_RIGID = TRUE, MAT_CATEGORY_BASE_RECIPES = TRUE, MAT_CATEGORY_ITEM_MATERIAL=TRUE)
	value_per_unit = 2000 / SHEET_MATERIAL_AMOUNT
	beauty_modifier = -0.0075 // it's still plastic
	armor_modifiers = list(MELEE = 1.5, BULLET = 1.3, LASER = 1.3, ENERGY = 1.25, BOMB = 1.25, BIO = 1, FIRE = 1.1, ACID = 1)

/datum/material/plastic/on_accidental_mat_consumption(mob/living/carbon/eater, obj/item/food)
	eater.apply_damage(15, BRUTE, BODY_ZONE_HEAD, wound_bonus = 7)
	eater.reagents.add_reagent(/datum/reagent/plastic_polymers, rand(6, 8))
	food?.reagents?.add_reagent(/datum/reagent/plastic_polymers, food.reagents.total_volume*(2/5))
	return TRUE

/turf/closed/wall/mineral/thermoplast
	name = "thermoplast wall"
	desc = "A wall made of highly sophisticated plastic nano-composite. It's cold to the touch."
	icon = 'icons/maplestation_modular/thermoplast_wall.dmi'
	icon_state = "thermoplast_wall-0"
	base_icon_state = "thermoplast_wall"
	sheet_type = /obj/item/stack/sheet/thermoplast
	hardness = 8 // better than r-walls
	slicing_duration = 300   // three times as long to slice through
	explosive_resistance = 2.5
	rad_insulation = RAD_HEAVY_INSULATION
	heat_capacity = 800000
	smoothing_flags = SMOOTH_BITMASK
	smoothing_groups = SMOOTH_GROUP_WALLS + SMOOTH_GROUP_CLOSED_TURFS
	canSmoothWith = SMOOTH_GROUP_WALLS
	custom_materials = list(/datum/material/thermoplast = SHEET_MATERIAL_AMOUNT*2)

