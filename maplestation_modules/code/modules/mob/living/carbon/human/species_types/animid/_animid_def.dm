#define MUTANT_ORGANS "mutant"
#define BODY_MARKINGS "body_markings"

#define GENERATE_HEAD_ICON(feature_list_key) \
	generate_icon_with_head_accessory( \
		SSaccessories.hairstyles_list[/datum/sprite_accessory/hair/bedheadv4::name], \
		get_accessory_for_value(feature_list_key), \
		relevant_organ::bodypart_overlay::feature_key, \
	)

#define GENERATE_TAIL_ICON(feature_list_key) \
	generate_tail_icon( \
		get_accessory_for_value(feature_list_key), \
		relevant_organ::bodypart_overlay::feature_key, \
	)

#define GENERATE_COLORED_TAIL_ICON(feature_list_key, given_color) \
	generate_tail_icon( \
		get_accessory_for_value(feature_list_key), \
		relevant_organ::bodypart_overlay::feature_key, \
		given_color, \
	)
