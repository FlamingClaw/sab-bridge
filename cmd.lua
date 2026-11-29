--id:1795977358651
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage")
local LP = game.Players.LocalPlayer
local function dump(t, d, seen)
  d = d or 0 seen = seen or {}
  if type(t) ~= "table" then return tostring(t) end
  if seen[t] or d > 5 then return "{..}" end
  seen[t] = true
  local s = {}
  for k, v in pairs(t) do s[#s + 1] = tostring(k) .. "=" .. (type(v) == "function" and "fn" or dump(v, d + 1, seen)) end
  table.sort(s)
  return "{" .. table.concat(s, ",") .. "}"
end
local ok, st = pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end)
local data = ok and type(st) == "table" and (st.data or st) or {}
for _, k in ipairs({ "week", "weekly", "lastWeek", "board", "stats", "points", "gw", "bar", "hall", "clan" }) do
  print("STATE." .. k, dump(data[k]):sub(1, 2500))
end
-- the Derby UI: every text under a GUI object whose name or path mentions Derby
local seen = {}
for _, g in ipairs(LP.PlayerGui:GetDescendants()) do
  if g.Name:lower():find("derby") and not seen[g] then
    seen[g] = true
    local texts = {}
    for _, t in ipairs(g:GetDescendants()) do
      if (t:IsA("TextLabel") or t:IsA("TextButton")) and t.Text ~= "" then texts[#texts + 1] = t.Name .. ": " .. t.Text:gsub("\n", " ") end
    end
    print("GUI " .. g:GetFullName() .. " (" .. g.ClassName .. ", " .. #texts .. " texts)", table.concat(texts, " | "):sub(1, 3500))
  end
end
-- client modules / scripts with derby in their source names
local scr = {}
for _, s in ipairs(LP.PlayerScripts:GetDescendants()) do if s.Name:lower():find("derby") or s.Name:lower():find("guild") or s.Name:lower():find("clan") then scr[#scr + 1] = s:GetFullName() end end
for _, s in ipairs(LP.PlayerGui:GetDescendants()) do if (s:IsA("LocalScript") or s:IsA("ModuleScript")) and (s.Name:lower():find("derby") or s.Name:lower():find("guild") or s.Name:lower():find("clan")) then scr[#scr + 1] = s:GetFullName() end end
print("SCRIPTS:", table.concat(scr, ", "))
