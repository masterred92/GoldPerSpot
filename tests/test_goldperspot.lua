package.path = "tests/?.lua;" .. package.path
local W = require("mock_wow"); W.install()
local check = W.check
-- Stand-in for the optional PriceLog addon (separate repo): just the two functions GoldPerSpot reads.
local plPrices = {}
KennyPriceLog = { GetLatest = function(id) return plPrices[id] end,
  GetTrustedPrice = function(id, kind, maxAge)
    local r = plPrices[id]
    if not r or (kind and r.market ~= kind) then return nil end
    if maxAge and r.t and W.now - r.t > maxAge then return nil end
    return r
  end,
  Record = function(id, _, p, _, n, _, t) plPrices[id] = { p = p, t = t, n = n, market = "faction" } end }
local ns = W.loadAddon(".", "GoldPerSpot")
local FT, db = KennyGoldPerSpot, KennyGoldPerSpotDB
KennyAddonsHub.RegisterPrices("PriceLog", KennyPriceLog.GetLatest) -- what PriceLog does when installed
check(#(W.tickers or {}) == 0, "no timer before a session starts")
check(db.schema == 1 and _G["KennyGoldPerSpotFrame"], "loaded, frame created with unique name")
check(db.point == nil, "default position not stored")

KennyPriceLog.Record(2318, "Light Leather", 100, nil, 10, "scan", W.now) -- AH 100c, vendor 15c
W.money = 1000
W.bags[0] = { [1] = { 2318, 5 } }
FT.Start("Westfall boars")
W.bags[0][1] = { 2318, 9 }; W.bags[0][2] = { 2447, 3 }
W.fire("BAG_UPDATE_DELAYED")

-- coin only while loot window open
W.fire("LOOT_OPENED"); W.money = 1500; W.fire("PLAYER_MONEY"); W.fire("LOOT_CLOSED")
W.money = 2500; W.fire("PLAYER_MONEY") -- e.g. quest reward: not counted
-- merchant purchase doesn't count
W.fire("MERCHANT_SHOW"); W.bags[0][3] = { 2589, 20 }; W.fire("BAG_UPDATE_DELAYED"); W.fire("MERCHANT_CLOSED")
W.fire("BAG_UPDATE_DELAYED")
-- combat: bag diff deferred until combat ends
W.combat = true; W.bags[0][1] = { 2318, 10 }; W.fire("BAG_UPDATE_DELAYED")
W.combat = false; W.fire("PLAYER_REGEN_ENABLED")
-- secret stack count ignored
W.bags[0][4] = { 249399, 77 }; W.secret[77] = true; W.fire("BAG_UPDATE_DELAYED"); W.secret[77] = nil
-- pause: gains ignored
FT.Pause(); W.bags[0][5] = { 249427, 1 }; W.fire("BAG_UPDATE_DELAYED"); W.clock = W.clock + 500; FT.Pause()
W.clock = W.clock + 1800
local lines = FT.Lines()
-- 5 leather * 95c (AH net) + 3 peacebloom * 10c vendor + 500 coin = 475 + 30 + 500 = 1005 copper in 1800s
check(lines[2] == "Total 1005c   2010c/hr", "total and gold/hour: " .. tostring(lines[2]))
check(lines[3] == "Coin 500c", "coin while looting only: " .. lines[3])
check(lines[4]:find("5x Light Leather", 1, true) and lines[5]:find("(v)", 1, true), "top items with vendor marker")
local joined = table.concat(lines, "\n")
check(not joined:find("Linen", 1, true) and not joined:find("Frilled", 1, true) and not joined:find("Pristine", 1, true),
  "purchase, secret slot and paused loot not counted")
check(lines[#lines]:find("first saved session", 1, true), "verdict with no history")
FT.Stop()
check(#db.spots["Westfall boars"].sessions == 1 and db.spots["Westfall boars"].sessions[1].copper == 1005, "session saved under spot")

-- second spot, worse rate -> compare against best
W.zone = "Loch Modan"
FT.Start(); W.bags[0][6] = { 2447, 6 }; W.fire("BAG_UPDATE_DELAYED"); W.clock = W.clock + 3600
local v = FT.Lines()
check(v[#v]:find("vs your best 0.2g/hr (Westfall boars) - consider Westfall boars", 1, true), "verdict vs best: " .. v[#v])
check(FT.Verdict("X", 999999, db.spots):find("NEW BEST", 1, true), "new best")
SlashCmdList.KENNYGOLDPERSPOT("value vendor")
check(db.settings.valuation == "vendor", "valuation setting stored")
SlashCmdList.KENNYGOLDPERSPOT("value ah")
check(db.settings.valuation == nil, "default valuation stores nil")
FT.Stop()
check(db.spots["Loch Modan"], "zone used as spot name")
SlashCmdList.KENNYGOLDPERSPOT("report")
check(_G["KennyGoldPerSpotReportWindow"].shown, "bug report window")
check(#ns.Core.errors == 0, "no errors recorded: " .. (ns.Core.errors[1] and ns.Core.errors[1].msg or ""))
-- 0.3.0: timers only while a session runs
local live = 0
for _, t in ipairs(W.tickers or {}) do if not t.cancelled then live = live + 1 end end
check(live == 0 and #W.tickers >= 1, "ticker started for a session and cancelled at stop")
FT.Start("Timer test"); FT.Pause()
live = 0
for _, t in ipairs(W.tickers) do if not t.cancelled then live = live + 1 end end
check(live == 0, "paused: no timer")
FT.Stop()
-- spots leaderboard
local board = FT.SpotBoard(db.spots)
check(board[1] and board[1].spot == "Westfall boars", "best spot first")
W.prints = {}; SlashCmdList.KENNYGOLDPERSPOT("spots")
check(W.prints[1] and W.prints[1]:find("1. Westfall boars", 1, true), "/goldspot spots")
-- stale price flagged
plPrices[2318].t = W.now - 10 * 86400
local _, src = FT.ItemValue(2318, "ah")
check(src == "old", "old AH price flagged")
-- enrichment from NeutralFlip and MatTooltip only when they have data
check(FT.Extras(2318) == "", "no siblings: nothing extra")
KennyAddonsHub.Provide("flip", "NeutralFlip", function(id) if id == 2318 then return { profit = 50, from = "Alliance", to = "Neutral" } end end)
KennyAddonsHub.Provide("verdict", "MatTooltip", function(id) if id == 2318 then return "SELL ON AH" end end)
local x = FT.Extras(2318)
check(x:find("SELL ON AH", 1, true) and x:find("Alliance>Neutral +50c", 1, true), "NeutralFlip flip value and MatTooltip verdict shown: " .. x)
check(FT.Extras(2447) == "", "no data for that item: nothing extra")
-- 0.3.4: stopping in combat still counts loot from that fight; a short session says it wasn't saved
W.prints = {}
FT.Start("Combat stop"); W.clock = W.clock + 120
W.combat = true; W.bags[0][7] = { 2318, 4 }; W.fire("BAG_UPDATE_DELAYED")
FT.Stop(); W.combat = false; W.fire("PLAYER_REGEN_ENABLED")
local cs = db.spots["Combat stop"]
check(cs and cs.sessions[1].items[2318] == 4, "stop during combat counts the last fight's loot")
W.prints = {}; FT.Start("Short"); W.clock = W.clock + 10; FT.Stop()
check(not db.spots["Short"] and W.prints[#W.prints]:find("not saved", 1, true), "short session says it was not saved")
W.prints = {}; SlashCmdList.KENNYGOLDPERSPOT("resetpos")
check(W.prints[1] and W.prints[1]:find("default spot", 1, true), "/goldspot resetpos confirms")
-- Typical and time-weighted estimates are distinct from peak rates; short and malformed sessions are excluded.
local analytics = FT.SpotBoard({ Test = { sessions = {
  { dur = 600, copper = 600, coin = 100 }, { dur = 1800, copper = 900, coin = 200 },
  { dur = 600, copper = 6000, coin = 300 }, { dur = 60, copper = 999999 },
  { dur = "bad", copper = 500 },
} } })[1]
check(analytics and analytics.n == 3 and analytics.seconds == 3000, "only valid 5-minute sessions")
check(analytics.gph == 36000 and analytics.median == 3600 and analytics.weighted == 9000, "peak, median and time-weighted estimates differ")
check(analytics.coin == 600, "actual looted coin separate from estimated item value")
FT.Start("Expense test")
SlashCmdList.KENNYGOLDPERSPOT("expense 100")
SlashCmdList.KENNYGOLDPERSPOT("expense -50")
W.clock = W.clock + 600; FT.Stop()
local expense = db.spots["Expense test"].sessions[1]
check(expense.expenses == 100 and expense.valuation == "ah", "expenses and valuation stored, invalid amount rejected")
local net = FT.NetBoard({ A = { sessions = {
  { dur = 600, copper = 1000, expenses = 100, valuation = "ah" },
  { dur = 600, copper = 99999, expenses = 0, valuation = "vendor" },
  { dur = 600, copper = 99999 },
} } }, "ah")
check(net[1] and net[1].n == 1 and net[1].net == 900 and net[1].gph == 5400, "net excludes legacy and different valuation mode")
W.done("GoldPerSpot")
