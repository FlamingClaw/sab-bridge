--id:1795359270750
local B = ...
local LS = game.Players.LocalPlayer.PlayerScripts.LocalScript
for _, path in ipairs({ "GlazeHandler", "SquishyHandler", "ConveyorHandler", "DeckHandler", "StairsGateHandler", "PetHandler.Walker", "PetHandler.Meadow", "FloorTeleportHandler.SignDodge", "BaseSkinHandler.Cannon", "BaseSkinHandler.TeleportPads", "StationsHandler.Finder" }) do
  local o = LS
  for part in path:gmatch("[^%.]+") do o = o and o:FindFirstChild(part) end
  if o then local ok, s = pcall(decompile, o) if ok then B.post("perf_" .. path:gsub("%.", "_"), s) end print(path, ok and #s) else print(path, "missing") end
end
