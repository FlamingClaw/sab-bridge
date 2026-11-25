--id:1795640271450
local B = ...
local RS = game:GetService("ReplicatedStorage")
local mods = RS.Modules
for _, n in ipairs({ "SeasonPass", "ThanksgivingConfig", "GiveRules", "RoleConfig", "PlotStash", "GuildExtras", "IndexRowInfo" }) do
  local m = mods:FindFirstChild(n)
  local body = {}
  if m then
    local ok, v = pcall(require, m)
    body[#body+1] = "-- DATA\n" .. (ok and B.ser(v, 7, 400) or ("require failed: " .. tostring(v)))
    local okd, src = pcall(decompile, m)
    body[#body+1] = "\n-- DECOMPILED\n" .. (okd and tostring(src) or ("decompile failed: " .. tostring(src)))
  else body[1] = "missing" end
  B.post("mod_" .. n, table.concat(body, "\n"))
end
-- scripts that touch trade / give / season pass / thanksgiving
local hits = {}
for _, s in ipairs(game:GetDescendants()) do
  if (s:IsA("LocalScript") or s:IsA("ModuleScript")) then
    local n = s.Name:lower()
    if n:find("trade") or n:find("give") or n:find("season") or n:find("thanks") or n:find("pass") then hits[#hits+1] = s end
  end
end
local list = {}
for i, s in ipairs(hits) do
  list[#list+1] = s:GetFullName()
  if i <= 12 then
    local okd, src = pcall(decompile, s)
    if okd and src then B.post("src_" .. s.Name, tostring(src)) end
  end
end
B.post("scriptlist", table.concat(list, "\n"))
print("done", #hits, "scripts")
