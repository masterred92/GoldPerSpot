# Changelog

## 0.4.4
- Supports WoW: Forever 1.60.1 and 1.60.2.

## 0.4.3
- Sessions under 5 minutes still show gold/hour, marked as a low sample, and are not ranked as a best.
- PriceLog faction prices are read when PriceLog is installed; a missing or failing PriceLog falls back to the shared scan cache or vendor prices.
- The frame is not dragged or repositioned during combat. Loot tracking still waits until combat ends.
- Saved sessions, settings and frame position from earlier versions load unchanged.

## 0.4.2
- KennyShared 2.0.1: settings load safely after going back to an older version of the addon; saved data from a newer version no longer causes a Lua error on login.

## 0.4.1
- Recover interrupted sessions paused, exclude offline gains, and flag uncertain auction estimates in rankings.


## 0.4.0
- `/goldspot expense <copper>` records a manual session expense; `/goldspot net` compares time-weighted net estimates within one valuation mode. Older unclassified sessions remain saved and are excluded from net comparisons.
- Historical net recommendation requires at least three comparable sessions; estimates are not realised sale proceeds.
- /goldspot spots now includes median and duration-weighted estimated gold/hour, observed time, sample-size warnings and separately reported looted coin.
- Keeps existing best-rate ranking and saved history; ignores short or invalid sessions in the new aggregates.

## 0.3.4
- Stopping a session during combat now counts the loot from that last fight (before, it was dropped).
- Stopping a session shorter than 1 minute says it wasn't saved, instead of leaving you to wonder why it's missing from `/goldspot history`.
- `/goldspot resetpos` confirms in chat that the frame moved back.

## 0.3.3
- Smoother: bag counts are no longer read on every bag update while no session is running or the session is paused.

## 0.3.2
- Quieter: the first-login welcome is one line instead of three.

## 0.3.1
- `/goldspot resume` only resumes and `/goldspot pause` only pauses (before, both toggled, so resume could pause a running session).
- Pause/resume with no session running now says so.

## 0.3.0
- Loot valued at AH prices from PriceLog or MatTooltip; old prices (over 3 days) are flagged.
- Shows NeutralFlip's flip value and MatTooltip's verdict for your loot.
- `/goldspot spots` compares your farming spots.
- No timers running when you are not farming.
- A short guide on first login; one shared display-bar entry.
- `/goldspot debug` checks your setup: client version, every game API the addon needs, and which of Kenny's other addons it is working with.
- A loud chat warning if this client is missing an API the addon needs, instead of failing silently.
- English text now lives in `Locales/enUS.lua`, ready for translations.
- Shared code (KennyShared) is identical in every addon of the family and checked in CI, along with every Blizzard API call (against the Forever UI source) and every DBM/BigWigs/Questie API call (against their source).

## 0.2.0
- LibDataBroker display (Titan Panel, ChocolateBar, Bazooka...): live gold/hour; tooltip shows the session; left-click shows/hides the window, right-click starts or pauses.
- Tests now fail CI on any luacheck warning, and the API check also covers LibDataBroker calls.

## 0.1.0 (first public release)
- Added the CurseForge project ID to the TOC for automatic packaging, and an icon for the AddOns list (`media/icon.tga`).
- **Renamed from FarmTracker** (GitHub pre-release FarmTracker-v0.1.0 in masterred92/wow-forever-addons) so the name is unique on CurseForge and GitHub. The folder, TOC title, slash commands (`/goldspot`, `/kspot`), SavedVariables (`KennyGoldPerSpotDB`) and frame names all changed. Sessions saved by FarmTracker 0.1.0 are not carried over, because the folder rename gives a new SavedVariables file and that build was never released on CurseForge.
- Session gold/hour, top items, history per spot, and a "this spot vs your best" verdict. Movable, lockable frame.
- Game version: WoW: Forever 1.60.1 (Interface 16001).
