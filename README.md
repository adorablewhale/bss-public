<div align="center">

<img src="https://beeswarm67.sbs/bee.svg" width="72" alt="">

# bss

**a bee swarm simulator script that works out what your account needs next and goes and gets it.**

[get started](https://beeswarm67.sbs/start) · [guides](https://beeswarm67.sbs/guides) · [how it decides](https://beeswarm67.sbs/book) · [what's new](https://beeswarm67.sbs/changelog) · v2.3.7-beta.10, beta

</div>

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/adorablewhale/bss-public/main/loader.luau"))()
```

### what it does

- **plans for you**: picks the goal that brings the most for the hours it takes, works out every material and gets each one the fastest way
- **farms**: tokens, blooms, balloons, boosts, sprouts and puffshrooms, and it goes home before the bag is full
- **does the rest**: quests, planters, mobs and bosses, crafting, dispensers, memory match, robo bear, ant challenge
- **starts at zero**: made for new hives too: claims a hive, hatches eggs, buys the first gear
- **fits your screen**: one black window on pc and phone, and a small panel while it is closed

### how to use

new to this? [get started](https://beeswarm67.sbs/start) goes through it step by step, and the [guides](https://beeswarm67.sbs/guides) have a page each for a pc, bluestacks and ugphone. in short:

run the line above in your executor and agree to the recording (more on that below). then log in, once for every roblox account: press "copy the link", open it in your browser, log in with discord and press connect. check that the page shows the same four letters as the game. there is no key to copy, and the game goes on by itself.

after that it asks once whether it may play for you:

- **play for me**: it decides everything by itself and does not ask again. that includes spending: it buys, crafts, levels and rerolls bees and uses items. you can switch it off in settings
- **by hand**: everything stays manual, and nothing is spent until you allow it

then press start. it never starts farming by itself on a fresh launch. **right shift** opens and closes the window, on a phone tap the small panel.

your executor needs http requests. it should be able to save files too, or you log in and set it up again every time. if you get disconnected it rejoins and carries on, when the executor can queue scripts for the next server or starts the line above by itself (autoexecute). new releases install themselves at a quiet moment. both can be switched off in settings. the line above never changes.

### what it sends, what it doesn't

bss needs your ok to record before it runs. say no and it closes: nothing is recorded and nothing is sent. all of it, in full: [privacy](https://beeswarm67.sbs/privacy).

**on your device**: it keeps a log of the last 3 days (about 100 mb at most), a copy of your account's game data and its own settings, in the `bss-public-<your id>` folder of your executor's workspace.

**online**: to log you in, [beeswarm67.sbs](https://beeswarm67.sbs) gets your roblox name and id, and keeps them with your discord name, number and picture, and with when the script last started and in which version. you can delete all of it in your [settings](https://beeswarm67.sbs/app#/settings) there. nothing else leaves your device unless you switch the web report on, on that page or in the script's settings. from then on it sends your game progress (honey, inventory, hive, quests, gear and the rest of your game save), what the script did and why, its settings, errors, and your executor, device type, screen size and language. you see it as charts, i use it to fix and improve the script. raw uploads are deleted after 30 days, the totals behind the charts after 90.

**never**: passwords, cookies, chat, robux purchases, private server links, or anything about other players.

it also reads its version and its updates from this repo, which github can see like any download. to stop: settings, stop recording and close bss. to only stop the uploads: switch the web report off, there or on the website. to remove what is on your device, delete the folder.

### files

`loader.luau` is the starter: it asks for the ok, logs you in and gets the script from beeswarm67.sbs. `bss.lua` is the same file, for versions from before the login that update themselves. `latest.json` names the newest version and the checksum of the script: what the site sends has to match it. `SHA256SUMS` has the checksums of the files here.

### something broke?

look at [something broke?](https://beeswarm67.sbs/guides/troubleshooting) first. still stuck, or found a bug: message me on [discord](https://discord.com/users/599705734002769920), it works way better than issues here. tell me what you were doing and what happened.

---

<div align="center"><sub>🐳 <b>adorablewhale</b> · <a href="https://adorablewhale.world/me">website</a> · <a href="https://discord.com/users/599705734002769920">discord</a> · <a href="https://github.com/adorablewhale">other projects</a></sub></div>
