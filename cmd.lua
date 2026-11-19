--id:1795072782046
local B = ...
local LS = game.Players.LocalPlayer.PlayerScripts.LocalScript
local list = { { game.ReplicatedStorage.Modules.SeasonPass, "mod_SeasonPass" }, { LS.SeasonPassHandler, "SeasonPassHandler" },
  { LS.SeasonPassHandler.Pass, "SeasonPassHandler_Pass" }, { LS.SeasonPassHandler.Quests, "SeasonPassHandler_Quests" },
  { LS.ClanHandler.Tasks, "ClanHandler_Tasks" }, { LS.TradeHandler.LeverZone, "TradeHandler_LeverZone" }, { LS.GoldenPullHandler, "GoldenPullHandler" } }
for _, x in ipairs(list) do
  local ok, src = pcall(decompile, x[1])
  if ok and type(src) == "string" then B.post("q_" .. x[2], src) print("ok", x[2], #src) else print("fail", x[2], tostring(src)) end
end
local ok, m = pcall(require, game.ReplicatedStorage.Modules.SeasonPass)
print("SeasonPass module:", ok and B.ser(m, 3):sub(1, 6000))
