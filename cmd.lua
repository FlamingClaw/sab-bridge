--id:1795071984203
local B = ...
local LS = game.Players.LocalPlayer.PlayerScripts.LocalScript
local list = {
  { LS.WeatherHandler.Campers, "WeatherHandler_Campers" },
  { LS.WeatherHandler, "WeatherHandler" },
  { LS.StatsHandler, "StatsHandler" },
  { LS.IdleStationCull, "IdleStationCull" },
  { game.ReplicatedStorage.Modules.WeatherConfig.Nighttime.Campfire, "mod_Campfire" },
  { game.ReplicatedStorage.Modules.WeatherConfig.Nighttime.CampfireCash, "mod_CampfireCash" },
  { game.ReplicatedStorage.Modules.WeatherConfig.Nighttime, "mod_Nighttime" },
  { LS.ClanHandler.Prompts, "ClanHandler_Prompts" },
}
for _, x in ipairs(list) do
  local ok, src = pcall(decompile, x[1])
  if ok and type(src) == "string" then B.post("src2_" .. x[2], src) print("ok", x[2], #src) else print("fail", x[2], tostring(src)) end
end
for _, k in ipairs({"Campfire", "CampfireCash", "Nighttime"}) do
  local m = game.ReplicatedStorage.Modules.WeatherConfig.Nighttime
  m = k == "Nighttime" and m or m[k]
  local ok, v = pcall(require, m)
  print("require", k, ok, ok and B.ser(v, 3):sub(1, 1500))
end
local ok, st = pcall(function() return game.ReplicatedStorage.Remotes.GetStats:InvokeServer() end)
print("GetStats():", ok, B.ser(st, 3):sub(1, 3000))
