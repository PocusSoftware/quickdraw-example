local quickdraw = require('addons.quickdraw.shared.components')

local games = core.game
local ecsCore = lib.ecs.core

---@type EcsSystemSpec
local addDuelists = {
    name = 'AddDuelists',
    receives = { ecsCore.PlayerJoined },
    writes = { quickdraw.Duelist },
    run = function(ctx)
        local joins = ctx.received(ecsCore.PlayerJoined)
        for i = 1, joins.count do
            local entity = joins.entity[i]
            if entity and not ctx.has(entity, quickdraw.Duelist) then
                ctx.add(entity, quickdraw.Duelist, { wins = 0 })
            end
        end
    end,
}

---@type EcsSystemSpec
local scoreKills = {
    name = 'ScoreKills',
    receives = { ecsCore.PlayerDied, ecsCore.MatchEnded },
    reads = { ecsCore.Player },
    writes = { quickdraw.Duelist },
    run = function(ctx)
        local deaths = ctx.received(ecsCore.PlayerDied)
        for i = 1, deaths.count do
            local killer = deaths.killer[i]
            if killer ~= 0 and killer ~= deaths.player[i] then
                local entity = ctx.find(ecsCore.Player, 'serverId', killer)
                if entity then
                    local wins = ctx.read(entity, quickdraw.Duelist, 'wins')
                    ctx.set(entity, quickdraw.Duelist, 'wins', wins + 1)
                end
            end
        end
    end,
}

---@type EcsSystemSpec
local finishMatch = {
    name = 'FinishMatch',
    phase = 'apply',
    receives = { ecsCore.MatchEnded },
    query = { with = { quickdraw.Duelist, ecsCore.Player } },
    reads = { quickdraw.Duelist, ecsCore.Player },
    resources = { read = { ecsCore.Game } },
    run = function(ctx)
        if ctx.received(ecsCore.MatchEnded).count == 0 then return end

        local duelists, players = ctx.view(quickdraw.Duelist), ctx.view(ecsCore.Player)
        local scores, best, winners = {}, 0, {}
        for i = 1, ctx.count do
            local entity = ctx.entities[i]
            local player = players.serverId[players.slot[entity]]
            local wins = duelists.wins[duelists.slot[entity]]
            scores[player] = wins
            if wins > best then
                best, winners = wins, { player }
            elseif wins == best and best > 0 then
                winners[#winners + 1] = player
            end
        end

        local draw = #winners ~= 1
        games.endGame(ctx.resource(ecsCore.Game).id, {
            winners = not draw and winners or nil,
            draw = draw,
            positions = games.positionsFrom(scores),
            notify = draw and {
                title = lib.locale('quickdraw.draw_title'),
                description = lib.locale('quickdraw.draw'),
                type = 'info',
            } or nil,
        })
    end,
}

return {
    addDuelists = addDuelists,
    scoreKills = scoreKills,
    finishMatch = finishMatch,
}
