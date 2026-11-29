--id:1795977101989
--to:o_oFlame3
-- the 30 Exotic Huges the main handed out at 12:29 come back (the user: keep the main's as it was)
local T = getgenv().SAB_TEAM
local HS = game:GetService("HttpService")
local want = { FlamedYou2 = { Eagle = true, Elephant = true }, Lightning_God121 = { Goldfish = true, Snail = true } }
T.pet.auto = false
getgenv().SAB_GIVEBACK = { done = 0, msg = "starting" }
local G = getgenv().SAB_GIVEBACK
task.spawn(function()
  for alt, names in pairs(want) do
    for _ = 1, 6 do
      local s
      for _, p in ipairs(T.peers()) do if p.name == alt then s = p end end
      if not (s and s.player) then G.msg = alt .. " not here" break end
      local ok, d = pcall(function() return HS:JSONDecode(s.player:GetAttribute("PetsData")) end)
      if not ok then G.msg = "no pet data for " .. alt break end
      local team = {}
      for _, tm in ipairs(d.teams or {}) do for _, id in ipairs(tm.pets or {}) do team[tostring(id)] = true end end
      for _, id in ipairs(d.equipped or {}) do team[tostring(id)] = true end
      local ids = {}
      for _, p in ipairs(d.pets or {}) do
        if #ids < 6 and p.variant == "Huge" and names[p.name] and not team[tostring(p.id)] then ids[#ids + 1] = tostring(p.id) end
      end
      if #ids == 0 then break end
      G.msg = ("trading %d back from %s"):format(#ids, alt)
      local r = T.runTrade({ alt = s, give = ids, get = {}, size = #ids })
      if r then G.done = G.done + #ids end
      task.wait(4)
    end
  end
  G.msg = "finished: " .. G.done .. " back"
end)
print(B.me, "give-back started")
