--id:1797104103299
--to:PINKYSAYSG
local LP = game.Players.LocalPlayer
local function rng(name, a, b)
  local s = LP.PlayerScripts:FindFirstChild(name, true)
  local ok, src = pcall(decompile, s)
  local lines = {} for l in src:gmatch("[^\n]+") do lines[#lines+1] = l end
  local o = {} for i = a, math.min(#lines, b) do o[#o+1] = name:sub(1,2) .. i .. "| " .. lines[i]:gsub("^%s+", ""):sub(1, 120) end
  return table.concat(o, "\n")
end
local s = LP.PlayerScripts:FindFirstChild("WrappingHandler", true)
local ok, src = pcall(decompile, s)
local lines = {} for l in src:gmatch("[^\n]+") do lines[#lines+1] = l end
local o = {}
for i, l in ipairs(lines) do if l:find("reach") or l:find("Magnitude") or l:find("inRoom") or l:find("Conveyor") or l:find("LINES") then o[#o+1] = "WR" .. i .. ": " .. l:gsub("^%s+", ""):sub(1, 130) end end
print(B.me, "\n" .. table.concat(o, "\n"))
print(rng("WrappingHandler", 255, 285))
print(rng("WorkshopHandler", 296, 345))
