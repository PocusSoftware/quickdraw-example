# quickdraw-example

The example addon from the [Pocus Framework docs](https://pocus.software/docs/first-addon): a 2-8 player duel arena with three rounds, built on `lib.ecs`. A round ends on the first death and the killer gets a round win. The player with the most round wins takes the match.

## Install

Copy this folder into the framework as `addons/quickdraw` (a ZIP download extracts as `quickdraw-example-main`, rename it), then restart the resource:

```text
pocus_framework/
  addons/
    quickdraw/
      addon.lua
      ...
```

Join with `/join quickdraw`.

## Files

- `addon.lua` declares the addon.
- `config/` holds the arena coordinates, rewards and round settings.
- `shared/components.lua` holds the ECS data used by both sides.
- `server/` holds the systems and the gamemode registration.
- `client/main.lua` announces round wins on the client.
- `locales/en.json` holds every string.

The tutorial walks through each file: https://pocus.software/docs/first-addon

## License

LGPL-3.0-or-later, see [LICENSE](LICENSE).
