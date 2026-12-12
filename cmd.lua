--id:1797102362377
--to:PINKYSAYSG
local LP = game.Players.LocalPlayer
local H = LP.PlayerScripts:FindFirstChild("AdminShowHandler", true)
local function ctx(s, pat, before, after, maxHits)
  local ok, src = pcall(decompile, s) if not ok then return "ERR" end
  local lines = {} for l in src:gmatch("[^\n]+") do lines[#lines+1] = l end
  local o, hits = {}, 0
  for i, l in ipairs(lines) do if l:find(pat) then hits = hits + 1 for j = math.max(1, i - before), math.min(#lines, i + after) do o[#o+1] = j .. ": " .. lines[j]:gsub("^%s+", ""):sub(1, 120) end o[#o+1] = "--" if hits >= maxHits then break end end end
  return table.concat(o, "\n")
end
print(B.me, "COHOST CashRain:\n" .. ctx(H.Cohost, "CashRain", 3, 12, 2))
local ok, src = pcall(decompile, H)
local names = {} for a in src:gmatch('"([%u][%w]+)"') do names[a] = true end
local nl = {} for k in pairs(names) do nl[#nl+1] = k end table.sort(nl)
print("HANDLER strings:", table.concat(nl, ","):sub(1, 1500))
