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

- `/lightburns` turns it on or off (remembered between sessions)
- `/lightburns test` triggers a reaction right away

## Install

Copy the `LightBurns` folder into `World of Warcraft/_forever_/Interface/AddOns/` and restart the game.

From a clone on macOS: `./install.sh` (set `WOW_ADDONS` if your AddOns folder is elsewhere).

## Tests

The tests run the addon against a stubbed WoW API, no game needed:

```
lua tests/run.lua
```

## License

MIT
