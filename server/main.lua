local modes = core.gamemode
local config = require('addons.quickdraw.config.shared')
local serverConfig = require('addons.quickdraw.config.server')
local quickdraw = require('addons.quickdraw.shared.components')
local systems = require('addons.quickdraw.server.systems')

lib.ecs.mode('quickdraw', function(mode)
    mode:system(systems.addDuelists)
    mode:system(systems.scoreKills)
    mode:system(systems.finishMatch)
end)

modes.register({
    id = 'quickdraw',
    label = lib.locale('quickdraw.label'),
    requiredPlayers = 2,
    maxPlayers = 8,
    joinPolicy = 'closed',
    spawnPoints = config.Arena,
    loadout = { 'weapon_appistol' },
    rewards = serverConfig.Rewards,
    rounds = {
        count = serverConfig.Rounds.count,
        duration = serverConfig.Rounds.duration * 1000,
    },
    options = { quickActions = true, music = 'MP_DM_START_ALL' },
    scoreboard = function(_, player)
        local world = lib.ecs.worldOf(player)
        local entity = world and world:find(lib.ecs.core.Player, 'serverId', player)
        if entity == nil or not world:has(entity, quickdraw.Duelist) then return nil end

        return { text = lib.locale('quickdraw.wins', world:read(entity, quickdraw.Duelist, 'wins')) }
    end,
})
