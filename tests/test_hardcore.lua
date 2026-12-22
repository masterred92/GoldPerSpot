package.path = "tests/?.lua;" .. package.path
local W = require("mock_wow"); W.install()
local check = W.check

-- Existing SavedVariables from 0.4.2 must load unchanged.
KennyGoldPerSpotDB = {
  schema = 1, firstRunDone = "0.4.2", spots = {
    ["Westfall boars"] = { sessions = { { start = W.now - 600, dur = 600, copper = 2000, coin = 100, items = { [2318] = 4 }, valuation = "ah", expenses = 0 } } },
  },
  settings = { locked = true }, point = { "LEFT", 40, 20 },
}

local prices = {}
KennyPriceLog = {
  GetTrustedPrice = function(id) return prices[id] end,
  GetLatest = function(id) return prices[id] and { p = prices[id].p, t = prices[id].t, market = "legacy" } end,
}

W.loadAddon(".", "GoldPerSpot")
local FT, db = KennyGoldPerSpot, KennyGoldPerSpotDB
check(db.schema == 1 and db.settings.locked == true and db.point[2] == 40, "saved settings and position kept")
check(db.spots["Westfall boars"].sessions[1].copper == 2000, "saved session history kept")

W.prints = {}
W.fire("PLAYER_LOGIN")
local login = table.concat(W.prints, "\n")
check(not login:find("Welcome", 1, true), "reload after first run stays quiet: " .. login)

-- PriceLog trusted faction price is used; a throwing reader falls back without error.
prices[2318] = { p = 200, t = W.now, market = "faction" }
local v, src = FT.ItemValue(2318, "ah")
check(src == "ah" and v == 190, "trusted PriceLog faction price used: " .. tostring(v) .. " " .. tostring(src))
KennyPriceLog.GetTrustedPrice = function() error("PriceLog unavailable") end
v, src = FT.ItemValue(2318, "ah")
check(src == "old" and v == 190, "PriceLog error falls back to latest scan: " .. tostring(src))
KennyPriceLog = nil
v, src = FT.ItemValue(2318, "ah")
check(src == "vendor" and v == 15, "no PriceLog: vendor price, no error")

-- Two-minute sample: show the rate, mark it, and do not rank it as a best.
W.bags[0] = { [1] = { 2318, 1 } }
FT.Start("Short sample")
W.bags[0][1] = { 2318, 11 }; W.fire("BAG_UPDATE_DELAYED")
W.clock = W.clock + 120
local lines = FT.Lines()
check(lines[2]:find("(low sample)", 1, true), "short session marks gold/hour: " .. tostring(lines[2]))
check(lines[#lines]:find("low sample", 1, true) and not lines[#lines]:find("NEW BEST", 1, true),
  "short session is not ranked: " .. tostring(lines[#lines]))
check(FT.Verdict("Short sample", 999999, db.spots, 120):find("low sample", 1, true), "verdict waits for 5 minutes")
FT.Stop()
check(db.spots["Short sample"] and db.spots["Short sample"].sessions[1].dur == 120, "short session still saved after 1 minute")

-- Five minutes or more: rate is unmarked and ranking resumes.
FT.Start("Long sample")
W.clock = W.clock + 300
lines = FT.Lines()
check(not lines[2]:find("low sample", 1, true), "5-minute session shows a plain rate: " .. tostring(lines[2]))
check(not lines[#lines]:find("low sample", 1, true), "5-minute session can be ranked")
FT.Stop()

W.prints = {}
SlashCmdList.KENNYGOLDPERSPOT("history")
local hist = table.concat(W.prints, "\n")
check(hist:find("low sample", 1, true), "history marks sessions under 5 minutes")

-- Combat: no drag, no reposition; loot still counts when combat ends.
local frame = KennyGoldPerSpotFrame
SlashCmdList.KENNYGOLDPERSPOT("lock") -- saved settings had the frame locked
W.combat = true
frame.scripts.OnDragStart(frame)
check(frame.moving ~= true, "drag ignored in combat")
db.point = { "LEFT", 10, 10 }
SlashCmdList.KENNYGOLDPERSPOT("resetpos")
check(db.point == nil, "resetpos clears saved point in combat")
check(frame.points[1] == nil or frame.points[1][4] ~= 24, "frame is not moved during combat")
W.combat = false
W.fire("PLAYER_REGEN_ENABLED")
check(frame.points[1] and frame.points[1][4] == 24, "deferred resetpos applies after combat")

FT.Start("Combat loot")
W.combat = true
W.bags[0][2] = { 2447, 2 }; W.fire("BAG_UPDATE_DELAYED")
W.combat = false; W.fire("PLAYER_REGEN_ENABLED")
W.clock = W.clock + 60
FT.Stop()
check(db.spots["Combat loot"].sessions[1].items[2447] == 2, "combat loot counted after regen")
W.done("GoldPerSpot hardcore")
