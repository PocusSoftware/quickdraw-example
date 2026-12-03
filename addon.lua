core.addon.define({
    name = 'quickdraw',
    version = '1.0.0',
    type = 'gamemode',
    optionalDependencies = { economy = '>=1.0.0' },
    shared = { 'shared/components' },
    client = { 'client/main' },
    server = { 'server/main' },
})
