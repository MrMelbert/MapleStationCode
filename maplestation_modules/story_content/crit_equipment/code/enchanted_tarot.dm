// has to be a seperate subtype because of the init routine
/obj/item/toy/cards/deck/enchanted_tarot
	name = "deck of enchanted tarot cards"
	desc = "A deck containing only the trump cards of a tarot deck, enchanted with fate magic to more easily read the future."
	cardgame_desc = "tarot card reading"
	icon = 'maplestation_modules/story_content/crit_equipment/icons/enchanted_tarot.dmi'
	icon_state = "deck_tarot_full"
	deckstyle = "tarot"
	is_standard_deck = FALSE

/obj/item/toy/cards/deck/enchanted_tarot/Initialize(mapload)
	. = ..()
	for(var/trump in list("The Magician", "The High Priestess", "The Empress", "The Emperor", "The Hierophant", "The Lover", "The Chariot", "Justice", "The Hermit", "The Wheel of Fortune", "Strength", "The Hanged Man", "Death", "Temperance", "The Devil", "The Tower", "The Star", "The Moon", "The Sun", "Judgement", "The World", "The Fool"))
		initial_cards += new /datum/deck_card/enchanted_tarot(trump)

/obj/item/toy/cards/deck/enchanted_tarot/draw(mob/user)
	. = ..()
	var/obj/item/toy/singlecard/enchanted_tarot/card = .
	if(!card)
		return FALSE

	if(prob(50))
		card.make_reversed(TRUE)
	else
		card.make_reversed(FALSE)

/datum/deck_card/enchanted_tarot

/datum/deck_card/enchanted_tarot/create_card(obj/item/toy/cards/deck)
	var/obj/item/toy/singlecard/enchanted_tarot/card = new /obj/item/toy/singlecard/enchanted_tarot(deck, name)
	if(name == "The Star")
		card.the_star = TRUE
	return card

/obj/item/toy/singlecard/enchanted_tarot
	desc = "An enchanted tarot card."
	icon = 'maplestation_modules/story_content/crit_equipment/icons/enchanted_tarot.dmi'
	icon_state = "singlecard_down_tarot"
	deckstyle = "tarot"
	has_unique_card_icons = TRUE
	// both of these used for the star's unique reversed icon
	var/the_star = FALSE
	var/reversed_card = FALSE

/obj/item/toy/singlecard/enchanted_tarot/proc/make_reversed(reverse)
	reversed_card = reverse
	if(reverse && !the_star)
		var/matrix/M = matrix()
		M.Turn(180)
		transform = M

/obj/item/toy/singlecard/enchanted_tarot/update_icon_state()
	. = ..()
	if(the_star && flipped)
		icon_state = reversed_card ? "sc_The Star_tarot_reverse" : "sc_The Star_tarot"
