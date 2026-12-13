--id:1797120929354
--to:all
local SAB = getgenv().SAB local T = getgenv().SAB_TEAM local LP = game.Players.LocalPlayer
local n, padT, held, campf, ok = 0, 0, 0, 0, 0
local names = {}
local t0 = os.clock()
while os.clock() - t0 < 60 do
  n = n + 1
  local pn = T.padName()
  local h = LP:GetAttribute("SquishyEquipped")
  if h and h ~= "" then held = held + 1 names["h:" .. h] = true
  elseif pn and SAB.CFG.Targets[(pn:gsub("Butter$", "")):lower()] then padT = padT + 1 names["p:" .. pn] = true
  else ok = ok + 1 end
  task.wait(1)
end
local nl = {} for k in pairs(names) do nl[#nl+1] = k end
print(B.me, "of", n, "s: free to pull", ok, "| target waiting on pad", padT, "| hands full", held, "|", table.concat(nl, ","), "| free stations", (function() local P = SAB.S.plot local b = 0 for _, w in ipairs(P.WaxStations:GetChildren()) do if w:GetAttribute("HasSquishy") then b = b + 1 end end return (LP:GetAttribute("WaxStations") or 0) - b end)())
