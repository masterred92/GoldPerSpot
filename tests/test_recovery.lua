package.path = "tests/?.lua;" .. package.path
local W = require("mock_wow"); W.install()
local ns = W.loadAddon(".", "GoldPerSpot")
local FT = KennyGoldPerSpot
local db = KennyGoldPerSpotDB
local prices = {[2318]={p=100,t=W.now+60}}
ns.Hub.RegisterPrices("PriceLog", function(id) return prices[id] end)
local _,src = FT.ItemValue(2318,"ah")
W.check(src ~= "ah", "future timestamp must not be fresh")
prices[2318]={p=100,t=W.now,market="legacy"}
_,src=FT.ItemValue(2318,"ah")
W.check(src ~= "ah", "legacy market must not be fresh")
prices[2318]={p=-100,t=W.now}
local value = FT.ItemValue(2318,"ah")
W.check(value >=0, "negative valuation must be rejected")
prices[2318]=nil
FT.Start("Interrupted"); W.clock = W.clock+600
W.bags[0][1]={2318,1}; W.fire("BAG_UPDATE_DELAYED")
W.fire("PLAYER_LOGOUT")
W.check(KennyGoldPerSpotSession and KennyGoldPerSpotSession.elapsed == 600, "interrupted session checkpoint exists")
W.clock = W.clock + 30000
W.loadAddon(".", "GoldPerSpot")
W.check(KennyGoldPerSpotSession.paused and KennyGoldPerSpotSession.elapsed == 600, "recovery excludes offline time")
W.bags[0][1] = {2318, 10}
KennyGoldPerSpot.Pause(false)
W.clock = W.clock + 60
KennyGoldPerSpot.Stop()
KennyGoldPerSpot.Stop()
local saved = db.spots.Interrupted.sessions
W.check(#saved == 1 and saved[1].dur == 660 and saved[1].items[2318] == 1 and KennyGoldPerSpotSession == nil,
  "recovered session saves once and ignores offline gains")
W.done("GoldPerSpot issue repro")
