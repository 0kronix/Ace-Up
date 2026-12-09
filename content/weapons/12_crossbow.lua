SMODS.Consumable {
    key = "crossbow",
    set = 'weapon',

    atlas = "weapons",
    pos = { x = 3, y = 5,
        layers = {
            { x = 4, y = 5, },
            { x = 5, y = 5, },
        }
    },

    unlocked = true,
    discovered = true,

    config = {
        extra = { count = 5, rank = "King", odds = 3 }
    },

    loc_vars = function(self, info_queue, card)
        local num, den = SMODS.get_probability_vars(card, 1, card.ability.extra.odds)

        return {
            vars = {
                card.ability.extra.count,
                localize(card.ability.extra.rank, 'ranks'),
                num, den
            }
        }
    end,

    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play then
            local value = context.other_card.base.value

            if value == card.ability.extra.rank then
                if card.ability.extra.count ~= 0 then
                    card.ability.extra.count = card.ability.extra.count - 1

                    if SMODS.pseudorandom_probability(card, card.config.center.key, 1, card.ability.extra.odds)
                    and #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit then
                        G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
                        G.E_MANAGER:add_event(Event({
                            trigger = 'after',
                            delay = 0.4,
                            func = function()
                                local new_card = create_card('Spectral', G.consumeables, nil, nil, nil, nil, nil, 'crossbow')
                                new_card:add_to_deck()
                                G.consumeables:emplace(new_card)
                                G.GAME.consumeable_buffer = 0
                                return true
                            end
                        }))

                        return {
                            message = localize('k_plus_spectral'),
                            colour = G.C.SECONDARY_SET.Spectral
                        }
                    end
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
