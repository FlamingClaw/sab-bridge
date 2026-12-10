--id:1796899841775
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage")
local out = {}
local function dump(t, p, dep) for k, v in pairs(t) do if type(v) == "table" then if dep < 4 then dump(v, p .. tostring(k) .. ".", dep + 1) end elseif type(v) ~= "function" then out[#out + 1] = p .. tostring(k) .. "=" .. tostring(v):sub(1, 80) end end end
local mods = {}
for _, m in ipairs(RS:GetDescendants()) do
  if m:IsA("ModuleScript") and (m.Name:lower():find("island") or m.Name:lower():find("travel")) then
    mods[#mods + 1] = m:GetFullName()
    local ok, t = pcall(require, m)
    if ok and type(t) == "table" then out[#out + 1] = "### " .. m.Name dump(t, "", 0) end
  end
end
-- guild config island fields
for _, n in ipairs({ "ClanConfig", "GuildConfig", "GuildWeeklyConfig" }) do
  local m = RS:FindFirstChild(n, true)
  if m and m:IsA("ModuleScript") then
    local ok, t = pcall(require, m)
    if ok and type(t) == "table" then
      local tmp = {} local save = out out = tmp dump(t, n .. ".", 0) out = save
      for _, l in ipairs(tmp) do if l:lower():find("island") then out[#out + 1] = l end end
    end
  end
end
local a = {} for k, v in pairs(RS:GetAttributes()) do if k:lower():find("island") then a[#a+1] = k .. "=" .. tostring(v) end end
local pa = {} for k, v in pairs(game.Players.LocalPlayer:GetAttributes()) do if k:lower():find("island") or k:lower():find("guild") then pa[#pa+1] = k .. "=" .. tostring(v):sub(1, 40) end end
local gui = {}
for _, g in ipairs(game.Players.LocalPlayer.PlayerGui:GetDescendants()) do
  if (g:IsA("TextLabel") or g:IsA("TextButton")) and g.Text ~= "" and g:GetFullName():lower():find("island") then gui[#gui + 1] = g.Name .. ": " .. g.Text:gsub("\n", " "):sub(1, 120) end
end
writefile("SAB/islands.txt", table.concat(mods, "\n") .. "\n\nRS attrs: " .. table.concat(a, " ") .. "\nplayer attrs: " .. table.concat(pa, " ") .. "\n\n" .. table.concat(out, "\n") .. "\n\nGUI:\n" .. table.concat(gui, "\n"))
print(B.me, "mods", #mods, "lines", #out, "gui", #gui)
