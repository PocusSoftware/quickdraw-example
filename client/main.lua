local quickdraw = require('addons.quickdraw.shared.components')

local ecsCore = lib.ecs.core

---@type EcsSystemSpec
local announceWins = {
    name = 'AnnounceWins',
    phase = 'write',
    query = { with = { quickdraw.Duelist, ecsCore.Player }, changed = { quickdraw.Duelist } },
    reads = { quickdraw.Duelist, ecsCore.Player },
    run = function(ctx)
        local duelists, players = ctx.view(quickdraw.Duelist), ctx.view(ecsCore.Player)
        for i = 1, ctx.count do
            local entity = ctx.entities[i]
            local wins = duelists.wins[duelists.slot[entity]]
            if wins > 0 then
                local serverId = players.serverId[players.slot[entity]]
                lib.ui.feed(lib.locale('quickdraw.round_won', lib.playerName(serverId), wins))
            end
        end
    end,
}

lib.ecs.mode('quickdraw', function(mode)
    mode:system(announceWins)
end)
