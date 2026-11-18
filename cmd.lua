--id:1795033603100
local B = ...
local LP = game.Players.LocalPlayer
local now = workspace:GetServerTimeNow()
local cfg = require(game.ReplicatedStorage.Modules.ClanConfig).help
print("help cfg", B.ser(cfg, 1))
local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
local n, el = 0, {}
for _, plot in ipairs(workspace.Plots:GetChildren()) do
  local ws = plot:FindFirstChild("WaxStations")
  local ownerName = "?"
  for _, s in ipairs(ws and ws:GetChildren() or {}) do
    local o = s:GetAttribute("PourOwner")
    if typeof(o) == "number" and o ~= LP.UserId then
      n = n + 1
      local hs = s:GetAttribute("Helpers")
      local helpers = (typeof(hs) == "string" and hs ~= "") and string.split(hs, ",") or {}
      local pe = s:GetAttribute("PourEnd")
      local ok = s:GetAttribute("PourLong") == true and s:GetAttribute("PourFull") ~= true and typeof(pe) == "number" and pe - now > cfg.leftSeconds
        and not table.find(helpers, tostring(LP.UserId)) and #helpers < cfg.maxHelps
      local ph = s:FindFirstChild("SquishyPlaceHolder")
      local d = (hrp and ph) and math.floor((ph:GetPivot().Position - hrp.Position).Magnitude) or -1
      local p = game.Players:GetPlayerByUserId(o)
      if ok then el[#el+1] = { s = s, o = o } end
      if n <= 60 then print(("plot %s st %s owner %s long=%s full=%s left=%s helpers=%d eligible=%s dist=%d"):format(plot.Name, s.Name, p and p.Name or tostring(o),
        tostring(s:GetAttribute("PourLong")), tostring(s:GetAttribute("PourFull")), typeof(pe) == "number" and math.floor(pe - now) or "-", #helpers, tostring(ok), d)) end
    end
  end
end
print("other waxes", n, "eligible", #el, "players", #game.Players:GetPlayers())
print("my plot", LP:GetAttribute("PlotNumber"), "guild?", LP:GetAttribute("ClanId"), LP:GetAttribute("GuildId"))
