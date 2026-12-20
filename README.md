<div align="center">

# bss

**an all-in-one bee swarm simulator macro that figures out what your account needs next and goes and gets it.**

[hive report](https://beeswarm67.sbs) · [knowledge book](https://beeswarm67.sbs/book) · [releases](https://github.com/adorablewhale/bss-public/releases)

`v2.3.7-beta.7`

</div>

## run it

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/adorablewhale/bss-public/main/loader.luau"))()
```

want your stats online? log in with discord at [beeswarm67.sbs](https://beeswarm67.sbs), create a key, and use the loader it gives you instead.

## what it does

- **plans for you** — picks your next gear, works out every material it needs, and switches on the planters, sprouts, fights and blender crafts that get it
- **farms smart** — token routing, rare tokens first, balloon blessing, pop star and guiding star windows, nectar balancing
- **does the chores** — converting, planters, quests, mobs and bosses, puffshrooms, memory match, robo bear, stickers, dispensers
- **asks first** — starts paused, spending stays off until you allow it for the run, and every big change is a yes / no
- **looks good on phones** — touch-sized gui, a compact overview pill, and a full-screen focus mode

## recording (required)

bss records your gameplay and every decision it makes — honey, bag, buffs, fields, jobs, settings, errors, hive, inventory and device info — and sends it to the developer only when a hive report key is linked. you agree once when it first loads; saying no cancels the launch. link a key on hive report to see your own charts. withdrawing consent in settings stops recording and unloads bss.

## files

| file | |
|---|---|
| `loader.luau` | consent prompt, then loads the pinned release |
| `bss.lua` | the script (obfuscated) |
| `SHA256SUMS` | checksums for both |

## notes

beta: tested offline across nine account types and nine screen sizes and live on one account. your uploaded recordings are how problems get found and fixed.
