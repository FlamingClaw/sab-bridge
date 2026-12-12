--id:1797103896293
--to:PINKYSAYSG
local LP = game.Players.LocalPlayer
local function dump(name, ranges, pats)
  local s = LP.PlayerScripts:FindFirstChild(name, true)
  local ok, src = pcall(decompile, s)
  local lines = {} for l in src:gmatch("[^\n]+") do lines[#lines+1] = l end
  local o = {}
  for i, l in ipairs(lines) do
    for _, p in ipairs(pats) do if l:find(p) then o[#o+1] = name .. ":" .. i .. ": " .. l:gsub("^%s+", ""):sub(1, 140) break end end
  end
  for _, r in ipairs(ranges) do for i = r[1], math.min(#lines, r[2]) do o[#o+1] = i .. "| " .. lines[i]:gsub("^%s+", ""):sub(1, 140) end end
  return table.concat(o, "\n")
end
print(B.me, "\n" .. dump("ElfJobsHandler", {{215, 240}}, {'u%d+%("%a+"', 'send%(', '"claim', '"start', '"state', '"take', '"turnIn', '"done', 'request%(', 'call%(%s*"' }))
print(dump("WrappingHandler", {{285, 330}}, {'"wrap', '"give', 'WrappingAction'}))
