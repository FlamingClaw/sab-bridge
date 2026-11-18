--id:1794962767284
local B = ...
local RunS = game:GetService("RunService")
local function fps(secs)
  local f, t0 = 0, os.clock()
  local c = RunS.RenderStepped:Connect(function() f = f + 1 end)
  task.wait(secs or 4)
  c:Disconnect()
  return f / (os.clock() - t0)
end
local function srcOf(c)
  local f = c.Function
  if not f then return "?" end
  local ok, info = pcall(debug.getinfo, f)
  return ok and info and tostring(info.source or info.short_src) or "?"
end
local groups = {}
local function add(g, c) groups[g] = groups[g] or {} table.insert(groups[g], c) end
for _, sigName in ipairs({"RenderStepped", "Heartbeat", "Stepped"}) do
  for _, c in ipairs(getconnections(RunS[sigName])) do
    local s = srcOf(c)
    if s:find("Seam") then add("seam UI animations", c)
    elseif s:find("SquishyHandler") then add("SquishyHandler", c)
    elseif s:find("PetHandler") then add("pet walkers/meadow", c)
    elseif s:find("PlotHandler") or s:find("Conveyor") or s:find("DeckHandler") then add("plot/conveyor/deck", c)
    elseif s == "?" then add("unknown (?)", c)
    elseif s:find("LocalScript") then add("other game handlers", c) end
  end
end
print(string.format("baseline %.1f", fps()))
for g, list in pairs(groups) do
  local n = 0
  for _, c in ipairs(list) do if pcall(function() c:Disable() end) then n = n + 1 end end
  local v = fps()
  for _, c in ipairs(list) do pcall(function() c:Enable() end) end
  print(string.format("%-24s %2d off -> %.1f fps", g, n, v))
  task.wait(1)
end
print(string.format("after restore %.1f", fps()))
