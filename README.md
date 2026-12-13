<img src="logo/logo-400.png" width="96" align="right" alt="LightBurns logo">

# LightBurns

A World of Warcraft: Forever addon for Undead paladins: the Light you wield burns you.

## What it does

- When you cast a Holy spell, there's a 35% chance (at most once every 30 seconds) that you react:
  - a pained emote others can see (`/cry`, `/moan`, `/groan`, `/gasp`, `/whine`)
  - an orange screen flash and a line like *"The Light sears your rotting flesh!"*, only on your screen
- Holy spells are detected by magic school, so new Forever spells count too.
- Does nothing on any other race or class.

## Commands

- `/lightburns on` / `/lightburns off` (remembered between sessions)
- `/lightburns test` triggers a reaction right away
- `/lightburns chance <0-100>` sets the chance per Holy cast (default 35)
- `/lightburns cooldown <seconds>` sets the minimum time between reactions (default 30)
- `/lightburns` on its own shows help

## Install

Copy the `LightBurns` folder into `World of Warcraft/_forever_/Interface/AddOns/` and restart the game.

From a clone on macOS: `./install.sh` (set `WOW_ADDONS` if your AddOns folder is elsewhere).

## Tests

The tests run the addon against a stubbed WoW API, no game needed:

```
luajit tests/run.lua   # Lua 5.1, like the game
luacheck LightBurns
```

## License

MIT
