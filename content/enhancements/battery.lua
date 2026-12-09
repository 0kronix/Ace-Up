SMODS.Enhancement({
    key = "battery",

    atlas = "enhancements",
    pos = { x = 1, y = 0 },

    replace_base_card = true,
    no_rank = true,
    no_suit = true,
    always_scores = true,

    config = { percent = 20, percent_lose = 5, display_percent = 20 },

    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.percent, card.ability.percent_lose } }
    end,

    calculate = function(self, card, context)
        if context.main_scoring and context.cardarea == G.play then
            return {
                ace_blind_size = -card.ability.percent
            }
        end

        if context.after and context.cardarea == G.play then
            local target_joker = SMODS.find_card("j_ace_battery_joker")[1]
            local odds = 1

            if target_joker then
                odds = target_joker.ability.extra.odds
            end

            if not SMODS.pseudorandom_probability(card, "battery" .. card.sort_id, 1, odds) or odds == 1 then
                card.ability.percent = card.ability.percent - card.ability.percent_lose

                G.E_MANAGER:add_event(Event({
                    trigger = 'after',
                    delay = 0.3,
                    func = function()
                        card.ability.display_percent = card.ability.percent

                        if card.ability.percent <= 0 then
                            SMODS.destroy_cards(card)
                            delay(0.5)
                        end
                        return true
                    end
                }))

                if card.ability.percent > 0 then
                    return {
                        message = "-" .. card.ability.percent_lose .. "%",
                        colour = G.C.GREEN
                    }
                end
            end
        end
    end,
})

SMODS.DrawStep {
    key = 'battery_visual_fix',
    order = -5,
    func = function(self, layer)
        if self.config.center.key == 'm_ace_battery' and self.sprite_facing == 'front' then
            local stage = self.ability.percent_lose - self.ability.display_percent / self.ability.percent_lose

            if self.children.center then
                self.children.center:set_sprite_pos({ x = stage, y = 0 })
            end
        end
    end,
    conditions = { vortex = false, facing = "front" }
}