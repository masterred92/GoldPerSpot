<p align="center"><img src="media/logo.png" alt="GoldPerSpot logo" width="200"></p>

# GoldPerSpot (WoW: Forever) v0.4.3

Use `/goldspot expense <copper>` to record an expense, and `/goldspot net` to compare like-for-like estimates. The recommendation requires three comparable sessions; this is not a sales ledger.

[![MasterRed](https://img.shields.io/badge/MasterRed-Play%20smarter%20%7C%20Know%20more-DB353A?labelColor=141416)](https://github.com/masterred92) ![Independent developer](https://img.shields.io/badge/Independent-Developer-E7E7EA?labelColor=141416)

**Measure your farming sessions and compare estimated gold per hour.**

[Explore the MasterRed addon collection](https://github.com/masterred92)


[![Tests](https://github.com/masterred92/GoldPerSpot/actions/workflows/tests.yml/badge.svg)](https://github.com/masterred92/GoldPerSpot/actions/workflows/tests.yml) [![WoW: Forever](https://img.shields.io/badge/WoW%3A%20Forever-Interface%2016001-c8a165)](https://github.com/masterred92/GoldPerSpot/blob/main/GoldPerSpot.toc) [![Release](https://img.shields.io/github/v/release/masterred92/GoldPerSpot?label=release)](https://github.com/masterred92/GoldPerSpot/releases) [![License: MIT](https://img.shields.io/github/license/masterred92/GoldPerSpot)](https://github.com/masterred92/GoldPerSpot/blob/main/LICENSE) [![CurseForge](https://img.shields.io/badge/CurseForge-GoldPerSpot-f16436)](https://www.curseforge.com/wow/addons/goldperspot)

*Formerly "FarmTracker" in [wow-forever-addons](https://github.com/masterred92/wow-forever-addons). It was renamed because several addons on CurseForge already use "FarmTracker".*

Tracks a farming session and shows, in a small movable frame:
- spot name and session time
- total value and **gold per hour** (sessions under 5 minutes are marked `low sample` and are not ranked)
- coin looted
- the top 5 items by value (`(v)` = valued at vendor price)
- a verdict such as `this spot: 3.2g/hr vs your best 4.5g/hr (Westfall boars)`. Under 75% of your best it adds "consider <best spot>"; beating it shows "NEW BEST".

How it counts:
- **Items:** it compares your bags before and after, so skinning, herbs and loot all count in any language. Changes while a vendor, mailbox, bank, trade or AH window is open are ignored, so purchases and mail don't count. Bag changes during combat are counted when combat ends.
- **Coin:** only money gained while a loot window is open (not quest rewards or sales).
- **Value:** your newest AH scan price (PriceLog or MatTooltip) minus the 5% AH cut, or the vendor price if there's no scan. `/goldspot value vendor` forces vendor prices.
- **History:** sessions of 1 minute or more are saved per spot (up to 50 each). Only sessions of 5 minutes or more count as a "best". A live session under 5 minutes still shows gold/hour, marked as a low sample.
- **Prices:** with PriceLog installed, faction-market scan prices are read when they are available. If PriceLog is missing or a price cannot be read, GoldPerSpot uses the shared scan cache or vendor prices.

Read-only: it never loots, clicks or moves for you.

**Extras**
- **LDB display:** with Titan Panel, ChocolateBar, Bazooka or another LibDataBroker display, GoldPerSpot shows your current gold/hour. Hover for the full session, left-click shows or hides the window, right-click starts or pauses a session.

**Works with:** PriceLog or MatTooltip (AH prices for your loot), NeutralFlip (flip value), MatTooltip (sell-or-craft verdict). Without them it uses vendor prices. Works fully on its own.

`/goldspot spots` reports peak, median and duration-weighted estimated rates, observed time and looted coin.

## Download
- **CurseForge:** https://www.curseforge.com/wow/addons/goldperspot. Author: [MasterRed92](https://www.curseforge.com/members/masterred/projects).
- **GitHub:** [Releases](https://github.com/masterred92/GoldPerSpot/releases) · [Issues](https://github.com/masterred92/GoldPerSpot/issues)
- **Companion addons** (optional, they share AH scans): [NeutralFlip](https://github.com/masterred92/NeutralFlip) · [PriceLog](https://github.com/masterred92/PriceLog) · [MatTooltip](https://github.com/masterred92/MatTooltip) · [Dwarf Explorer's Bible](https://www.curseforge.com/wow/addons/dwarf-explorers-bible)

## Commands
Alias: `/kspot`.
`/goldspot start [spot name]` (default: the zone name) · `pause` / `resume` · `stop` · `show` / `hide` · `lock` · `resetpos` · `history` · `value ah|vendor` · `report` · `reset confirm`
The frame has Start, Pause, Stop and Bug (report) buttons.

## Install
1. Download the addon zip (see Download above) or clone this repo into a folder named `GoldPerSpot`.
2. Put the addon folder (`GoldPerSpot`) in `World of Warcraft\_forever_\Interface\AddOns\`. That folder sits next to `_retail_`; the exact name may differ.
3. Restart the game, or type `/reload`. Check it is ticked in the AddOns list on the character screen.

## In-game test checklist (launch day)
1. The frame appears at the left middle of the screen, doesn't overlap the minimap, quest tracker or Polestar, and can be dragged; its position survives `/reload`.
2. Click Start, then skin 5 beasts and pick 5 herbs: the item counts match what entered your bags.
3. Loot coin from a mob: Coin goes up. Hand in a quest with a gold reward: Coin does **not** change.
4. Buy something from a vendor during a session: it is **not** counted.
5. Loot during combat: it's counted once combat ends, with no errors or "action blocked".
6. Pause, loot something, Resume: the paused loot is not counted and the timer stopped while paused.
7. With PriceLog or MatTooltip scan data, mats show AH value (no `(v)`). Without a scan, they show `(v)`.
8. Stop after 5 or more minutes, farm a second spot, and check the verdict line compares the two. `/goldspot history` lists both.
9. `/goldspot report` or the Bug button: a copyable report opens.
10. In the AddOns list (character select or Esc > AddOns), GoldPerSpot shows its icon. If it shows a blank or green square, report it; the addon still works.
11. With Titan Panel or ChocolateBar: the Gold/hr display shows 'no session'; right-click starts one and the number updates; hide the window and it still updates.

## Licence
MIT. Written from scratch; no code copied from other addons.

## Development
`tests/run.sh [path-to-wow-ui-source-forever]` runs `luac -p`, luacheck, the mock-client tests and (with a path) the API check against Blizzard's UI source. GitHub Actions runs the same on every push. Releases are packaged by [BigWigsMods/packager](https://github.com/BigWigsMods/packager) only when a `v*` tag is pushed.

## More from MasterRed

- [Price Log](https://github.com/masterred92/PriceLog)
- [Mat Tooltip](https://github.com/masterred92/MatTooltip)
