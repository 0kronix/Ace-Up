SMODS.Consumable {
    key = "halbert",
    set = 'weapon',

    atlas = "weapons",
    pos = { x = 0, y = 4,
        layers = {
            { x = 1, y = 4, },
            { x = 2, y = 4, },
        }
    },

    unlocked = true,
    discovered = true,

    config = {
        extra = { count = 10, rank = "10", hand_size = 1 }
    },

    loc_vars = function(self, info_queue, card)
        return {
            vars = {
                card.ability.extra.count,
                localize(card.ability.extra.rank, 'ranks'),
                card.ability.extra.hand_size,
            }
        }
    end,

    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play then
            local value = context.other_card.base.value

            if value == card.ability.extra.rank then
                if card.ability.extra.count ~= 0 then
                    card.ability.extra.count = card.ability.extra.count - 1

                    G.E_MANAGER:add_event(Event({
                        trigger = 'after',
                        delay = 0.1,
                        func = function()
                            G.hand:change_size(card.ability.extra.hand_size)
                            G.GAME.round_resets.temp_handsize = (G.GAME.round_resets.temp_handsize or 0) + card.ability.extra.hand_size
                            return true
                        end
                    }))

                    return {
                        message = localize( {
                            type = "variable",
                            key = "k_ace_plus_hand_size",
                            vars = { card.ability.extra.hand_size }
                        } )
                    }
                end
            end
        end

        if context.after and context.main_eval and not context.blueprint and card.ability.extra.count <= 0 then
            set_consumeable_usage(card)
            SMODS.calculate_effect({ message = localize('k_extinct_ex'), colour = G.C.MULT, sound = 'tarot1', }, card)
            SMODS.destroy_cards(card)
            SMODS.calculate_context({ ace_using_weapon = true })
            G.GAME.ace.weapons_used = (G.GAME.ace.weapons_used or 0) + 1
        end
    end,
}
