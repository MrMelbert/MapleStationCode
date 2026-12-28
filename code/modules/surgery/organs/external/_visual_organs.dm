/*
System for drawing organs with overlays. These overlays are drawn directly on the bodypart, attached to a person or not
Works in tandem with the /datum/sprite_accessory datum to generate sprites
Unlike normal organs, we're actually inside a persons limbs at all times
*/
/obj/item/organ
	/// The overlay datum that actually draws stuff on the limb
	var/datum/bodypart_overlay/mutant/bodypart_overlay
	/// Typepath of what sprite accessory this organ is associated with - tied to bodypart overlay usually and DNA optionally
	var/datum/sprite_accessory/associated_sprite_accessory

	/// If the organ has DNA associated (see [ORGAN_HAS_DNA]), this is what kind of DNA
	/// This pertains to that; what kind of DNA block we have if we have a bodypart overlay
	var/dna_block_type = /datum/dna_block/feature/accessory

	///Set to EXTERNAL_BEHIND, EXTERNAL_FRONT or EXTERNAL_ADJACENT if you want to draw one of those layers as the object sprite. FALSE to use your own
	///This will not work if it doesn't have a limb to generate it's icon with
	var/use_mob_sprite_as_obj_sprite = FALSE
	///Does this organ have any bodytypes to pass to it's bodypart_owner?
	var/external_bodytypes = NONE
	///Does this organ have any bodyshapes to pass to it's bodypart_owner?
	var/external_bodyshapes = NONE

	///Which flags does a 'modification tool' need to have to restyle us, if it all possible (located in code/_DEFINES/mobs)
	var/restyle_flags = NONE

	///If not null, overrides the appearance with this sprite accessory datum
	var/datum/sprite_accessory/sprite_accessory_override

/**accessory_type is optional if you havent set sprite_datums for the object, and is used mostly to generate sprite_datums from a persons DNA
* For _mob_sprite we make a distinction between "Round Snout" and "round". Round Snout is the name of the sprite datum, while "round" would be part of the sprite
* I'm sorry
*/
/obj/item/organ/proc/setup_bodypart_overlay(accessory_type)
	bodypart_overlay = new bodypart_overlay(src)

	accessory_type ||= sprite_accessory_override
	var/update_overlays = TRUE
	if(accessory_type)
		bodypart_overlay.set_appearance(accessory_type)
		bodypart_overlay.imprint_on_next_insertion = FALSE
	else if(loc) //we've been spawned into the world, and not in nullspace to be added to a limb (yes its fucking scuffed)
		bodypart_overlay.randomize_appearance()
	else
		update_overlays = FALSE

	if(use_mob_sprite_as_obj_sprite && update_overlays)
		update_appearance(UPDATE_OVERLAYS)

	if(restyle_flags)
		RegisterSignal(src, COMSIG_ATOM_RESTYLE, PROC_REF(on_attempt_feature_restyle))

/// Some sanity checks, but mostly to check if the person has their preference/dna set to load
/proc/should_visual_organ_apply_to(obj/item/organ/organpath, mob/living/carbon/target)
	if(isnull(organpath) || isnull(target))
		stack_trace("passed a null path or mob to 'should_visual_organ_apply_to'")
		return FALSE

	if(!initial(organpath.bodypart_overlay) || initial(organpath.sprite_accessory_override))
		return TRUE

	var/datum/bodypart_overlay/mutant/bodypart_overlay = initial(organpath.bodypart_overlay)
	var/feature_key = !isnull(bodypart_overlay) && initial(bodypart_overlay.feature_key)
	if(isnull(feature_key))
		return TRUE

	if(target.dna.features[feature_key] != SPRITE_ACCESSORY_NONE)
		return TRUE
	return FALSE

///Update our features after something changed our appearance
/obj/item/organ/proc/mutate_feature(features, mob/living/carbon/human/human)
	if(!(organ_flags & ORGAN_HAS_DNA))
		return

	var/list/feature_list = bodypart_overlay.get_global_feature_list()
	var/datum/dna_block/feature/feature_block = GLOB.dna_feature_blocks[bodypart_overlay.type]
	bodypart_overlay.set_appearance_from_name(feature_list[deconstruct_block(feature_block.get_block(features), feature_list.len)])

///If you need to change an external_organ for simple one-offs, use this. Pass the accessory type : /datum/accessory/something
/obj/item/organ/proc/simple_change_sprite(accessory_type)
	var/datum/sprite_accessory/typed_accessory = accessory_type //we only take types for maintainability

	bodypart_overlay.set_appearance(typed_accessory)

	if(owner) //are we in a person?
		owner.update_body_parts()
	else if(bodypart_owner) //are we in a limb?
		bodypart_owner.update_icon_dropped()
	//else if(use_mob_sprite_as_obj_sprite) //are we out in the world, unprotected by flesh?

/obj/item/organ/update_overlays()
	. = ..()

	if(!use_mob_sprite_as_obj_sprite || isnull(bodypart_owner) || isnull(bodypart_overlay))
		return

	. += bodypart_overlay.get_all_overlays(bodypart_owner)

/obj/item/organ/exit_wardrobe()
	bodypart_overlay?.imprint_on_next_insertion = TRUE

///The horns of a lizard!
/obj/item/organ/horns
	name = "horns"
	desc = "Why do lizards even have horns? Well, this one obviously doesn't."
	icon_state = "horns"

	zone = BODY_ZONE_HEAD
	slot = ORGAN_SLOT_EXTERNAL_HORNS

	associated_sprite_accessory = /datum/sprite_accessory/horns
	restyle_flags = EXTERNAL_RESTYLE_ENAMEL

	bodypart_overlay = /datum/bodypart_overlay/mutant/horns
	organ_flags = parent_type::organ_flags | ORGAN_EXTERNAL | ORGAN_HAS_DNA | ORGAN_OPTIONAL

/datum/bodypart_overlay/mutant/horns
	layers = list(EXTERNAL_ADJACENT = BODY_ADJ_LAYER)
	feature_key = "horns"
	dyable = TRUE
	color_source = ORGAN_COLOR_OVERRIDE
	draw_on_husks = HUSK_OVERLAY_NORMAL
	offset_location = UPPER_BODY

/datum/bodypart_overlay/mutant/horns/override_color(obj/item/bodypart/bodypart_owner)
	return bodypart_owner?.owner?.dna?.features["lizard_horn_color"]

/datum/bodypart_overlay/mutant/horns/can_draw_on_bodypart(obj/item/bodypart/bodypart_owner, mob/living/carbon/owner)
	return ..() && !(bodypart_owner.owner?.obscured_slots & HIDEHAIR)

///The frills of a lizard (like weird fin ears)
/obj/item/organ/frills
	name = "frills"
	desc = "Ear-like external organs often seen on aquatic reptillians."
	icon_state = "frills"

	zone = BODY_ZONE_HEAD
	slot = ORGAN_SLOT_EXTERNAL_FRILLS

	associated_sprite_accessory = /datum/sprite_accessory/frills
	restyle_flags = EXTERNAL_RESTYLE_FLESH

	bodypart_overlay = /datum/bodypart_overlay/mutant/frills
	organ_flags = parent_type::organ_flags | ORGAN_EXTERNAL | ORGAN_HAS_DNA | ORGAN_OPTIONAL

/datum/bodypart_overlay/mutant/frills
	layers = list(EXTERNAL_ADJACENT = BODY_ADJ_LAYER)
	feature_key = "frills"
	color_source = ORGAN_COLOR_MUTANT_OVERRIDE // NON-MODULE CHANGE
	offset_location = UPPER_BODY

/datum/bodypart_overlay/mutant/frills/can_draw_on_bodypart(obj/item/bodypart/bodypart_owner, mob/living/carbon/owner)
	return ..() && !(bodypart_owner.owner?.obscured_slots & HIDEHAIR)

// BEGIN NON-MODULE CHANGE
/datum/bodypart_overlay/mutant/frills/mutant_override_color(obj/item/bodypart/bodypart_owner) // NOTE: this was originally in the slot of "override_color" but was changed to this.
	// prioritize a specific color they have set
	return bodypart_owner?.owner?.dna?.features["lizard_frill_color"] || ..()
// END NON-MODULE CHANGE

/datum/bodypart_overlay/mutant/frills/icon_render_key(obj/item/bodypart/limb)
	. = ..()
	if(LAZYLEN(limb?.owner?.hair_masks))
		. += jointext(limb.owner.hair_masks, ",")

/datum/bodypart_overlay/mutant/frills/get_image(obj/item/bodypart/limb, layer_index, layer_real)
	if(!LAZYLEN(limb?.owner?.hair_masks))
		return ..()

	var/list/hair_masks_to_use = limb.owner.hair_masks
	var/icon_state_to_use = build_icon_state(layer_index, limb)
	var/frill_cache_key = "[sprite_datum.type]-[icon_state_to_use]-[jointext(hair_masks_to_use, ",")]"
	var/static/list/cached_frill_icons
	var/icon/cached_icon = LAZYACCESS(cached_frill_icons, frill_cache_key)
	if(isnull(cached_icon))
		cached_icon = icon(sprite_datum.icon, build_icon_state(layer_index, limb))
		for(var/datum/hair_mask/mask as anything in hair_masks_to_use)
			cached_icon.Blend(icon(mask::icon, mask::icon_state), ICON_ADD)
		LAZYSET(cached_frill_icons, frill_cache_key, cached_icon)

	var/mutable_appearance/uncached_appearance = mutable_appearance(cached_icon, layer = layer_real)
	if(sprite_datum.center)
		center_image(uncached_appearance, sprite_datum.dimension_x, sprite_datum.dimension_y)
	return uncached_appearance

///Guess what part of the lizard this is?
/obj/item/organ/snout
	name = "lizard snout"
	desc = "Take a closer look at that snout!"
	icon_state = "snout"

	zone = BODY_ZONE_HEAD
	slot = ORGAN_SLOT_EXTERNAL_SNOUT

	external_bodyshapes = BODYSHAPE_SNOUTED

	associated_sprite_accessory = /datum/sprite_accessory/snouts
	restyle_flags = EXTERNAL_RESTYLE_FLESH

	bodypart_overlay = /datum/bodypart_overlay/mutant/snout
	organ_flags = parent_type::organ_flags | ORGAN_EXTERNAL | ORGAN_HAS_DNA

	/// Offset to apply to equipment worn on the mouth we give to the head.
	var/datum/worn_feature_offset/worn_mask_offset

/obj/item/organ/snout/on_bodypart_insert(obj/item/bodypart/head/limb)
	. = ..()
	if(isnull(limb.worn_mask_offset))
		worn_mask_offset = limb.worn_mask_offset = new(
			attached_part = limb,
			feature_key = OFFSET_FACEMASK,
			offset_x = list("east" = 1, "west" = -1),
		)

/obj/item/organ/snout/on_bodypart_remove(obj/item/bodypart/head/limb, movement_flags)
	if(worn_mask_offset)
		QDEL_NULL(worn_mask_offset)
		limb.worn_mask_offset = null
	return ..()

/datum/bodypart_overlay/mutant/snout
	layers = list(EXTERNAL_ADJACENT = BODY_ADJ_LAYER)
	feature_key = "snout"
	draw_on_husks = HUSK_OVERLAY_GRAYSCALE
	offset_location = UPPER_BODY

/datum/bodypart_overlay/mutant/snout/can_draw_on_bodypart(obj/item/bodypart/bodypart_owner, mob/living/carbon/owner)
	return ..() && !(bodypart_owner.owner?.obscured_slots & HIDESNOUT)

///A moth's antennae
/obj/item/organ/antennae
	name = "moth antennae"
	desc = "A moths antennae. What is it telling them? What are they sensing?"
	icon_state = "antennae"

	zone = BODY_ZONE_HEAD
	slot = ORGAN_SLOT_EXTERNAL_ANTENNAE

	restyle_flags = EXTERNAL_RESTYLE_FLESH

	bodypart_overlay = /datum/bodypart_overlay/mutant/antennae
	associated_sprite_accessory = /datum/sprite_accessory/moth_antennae
	organ_flags = parent_type::organ_flags | ORGAN_EXTERNAL | ORGAN_HAS_DNA
	dna_block_type = /datum/dna_block/feature/accessory/moth

	///Are we burned?
	var/burnt = FALSE

/obj/item/organ/antennae/on_mob_insert(mob/living/carbon/organ_owner, special, movement_flags)
	. = ..()
	RegisterSignal(organ_owner, COMSIG_HUMAN_BURNING, PROC_REF(try_burn_antennae))
	RegisterSignal(organ_owner, COMSIG_LIVING_POST_FULLY_HEAL, PROC_REF(heal_antennae))

/obj/item/organ/antennae/on_mob_remove(mob/living/carbon/organ_owner, special)
	. = ..()
	UnregisterSignal(organ_owner, list(COMSIG_HUMAN_BURNING, COMSIG_LIVING_POST_FULLY_HEAL))

///check if our antennae can burn off ;_;
/obj/item/organ/antennae/proc/try_burn_antennae(mob/living/carbon/human/human)
	SIGNAL_HANDLER
	if(!burnt && human.get_skin_temperature() >= CELCIUS_TO_KELVIN(175 CELCIUS) && human.fire_stacks > 0) //do not go into the extremely hot light. you will not survive
		to_chat(human, span_danger("Your precious antennae burn to a crisp!"))

		burn_antennae()
		human.update_body_parts()

///Burn our antennae off ;_;
/obj/item/organ/antennae/proc/burn_antennae()
	var/datum/bodypart_overlay/mutant/antennae/antennae = bodypart_overlay
	antennae.burnt = TRUE
	burnt = TRUE

///heal our antennae back up!!
/obj/item/organ/antennae/proc/heal_antennae(datum/source, heal_flags)
	SIGNAL_HANDLER

	if(!burnt)
		return

	if(heal_flags & (HEAL_LIMBS|HEAL_ORGANS))
		var/datum/bodypart_overlay/mutant/antennae/antennae = bodypart_overlay
		antennae.burnt = FALSE
		burnt = FALSE

///Moth antennae datum, with full burning functionality
/datum/bodypart_overlay/mutant/antennae
	layers = list(
		EXTERNAL_FRONT = BODY_FRONT_LAYER,
		EXTERNAL_BEHIND = BODY_BEHIND_LAYER
	)
	feature_key = "moth_antennae"
	dyable = TRUE
	offset_location = UPPER_BODY
	///Accessory datum of the burn sprite
	var/datum/sprite_accessory/burn_datum = /datum/sprite_accessory/moth_antennae/burnt_off
	///Are we burned? If so we draw differently
	var/burnt = FALSE

/datum/bodypart_overlay/mutant/antennae/New()
	. = ..()

	burn_datum = fetch_sprite_datum(burn_datum) //turn the path into the singleton instance

/datum/bodypart_overlay/mutant/antennae/get_base_icon_state()
	return burnt ? burn_datum.icon_state : sprite_datum.icon_state

/datum/bodypart_overlay/mutant/antennae/can_draw_on_bodypart(obj/item/bodypart/bodypart_owner, mob/living/carbon/owner)
	return ..() && !(bodypart_owner.owner?.obscured_slots & HIDEANTENNAE)

///The leafy hair of a podperson
/obj/item/organ/pod_hair
	name = "podperson hair"
	desc = "Base for many-o-salads."

	zone = BODY_ZONE_HEAD
	slot = ORGAN_SLOT_EXTERNAL_POD_HAIR

	use_mob_sprite_as_obj_sprite = TRUE

	associated_sprite_accessory = /datum/sprite_accessory/pod_hair
	restyle_flags = EXTERNAL_RESTYLE_PLANT

	bodypart_overlay = /datum/bodypart_overlay/mutant/pod_hair
	organ_flags = parent_type::organ_flags | ORGAN_EXTERNAL | ORGAN_HAS_DNA

///Podperson bodypart overlay, with special coloring functionality to render the flowers in the inverse color
/datum/bodypart_overlay/mutant/pod_hair
	layers = list(
		EXTERNAL_FRONT = BODY_FRONT_LAYER,
		EXTERNAL_ADJACENT = BODY_ADJ_LAYER
	)
	feature_key = "pod_hair"
	dyable = TRUE
	offset_location = UPPER_BODY
	overlay_flags = NONE

	///This layer will be colored differently than the rest of the organ. So we can get differently colored flowers or something
	var/color_swapped_layer = EXTERNAL_FRONT
	///The individual rgb colors are subtracted from this to get the color shifted layer
	var/color_inverse_base = 255

/datum/bodypart_overlay/mutant/pod_hair/color_image(image/overlay, obj/item/bodypart/limb, layer_index)
	if(layer_index != color_swapped_layer)
		return ..()

	var/color_to_use = dye_color || draw_color
	if(color_to_use) // can someone explain to me why draw_color is allowed to EVER BE AN EMPTY STRING
		var/list/rgb_list = rgb2num(color_to_use)
		overlay.color = rgb(color_inverse_base - rgb_list[1], color_inverse_base - rgb_list[2], color_inverse_base - rgb_list[3]) //inversa da color
	else
		overlay.color = null

/datum/bodypart_overlay/mutant/pod_hair/can_draw_on_bodypart(obj/item/bodypart/bodypart_owner, mob/living/carbon/owner)
	return ..() && !(bodypart_owner.owner?.obscured_slots & HIDEHAIR)
