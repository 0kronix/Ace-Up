SMODS.Joker {
    key = "battery_joker",

    atlas = "jokers",
    pos = { x = 8, y = 3 },
    pixel_size = { w = 37, h = 56 },

    rarity = 1,
    cost = 4,
    attributes = { "chance" },

    blueprint_compat = false,
    eternal_compat = true,
    perishable_compat = true,

    unlocked = true,
    discovered = true,

    config = {
        extra = { odds = 4 }
    },

    loc_vars = function(self, info_queue, card)
        local num, den = SMODS.get_probability_vars(card, 1, card.ability.extra.odds)

        return {
            vars = {
                num, den,
            }
        }
    end
}
