local ecs = lib.ecs

return {
    Duelist = ecs.component('quickdraw.Duelist', {
        wins = { 'integer', 0 },
    }, { replicate = true }),
}
