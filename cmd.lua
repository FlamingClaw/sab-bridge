--id:1797102230646
--to:PINKYSAYSG
local LP = game.Players.LocalPlayer
local H = LP.PlayerScripts:FindFirstChild("AdminShowHandler", true)
local function grepS(s, pats, max)
  local ok, src = pcall(decompile, s) if not ok then return "ERR" end
  local lines = {} for l in src:gmatch("[^\n]+") do lines[#lines+1] = l end
  local o = {}
  for i, l in ipairs(lines) do
    for _, p in ipairs(pats) do if l:find(p) then o[#o+1] = i .. ": " .. l:gsub("^%s+", ""):sub(1, 150) break end end
    if #o >= max then break end
  end
  return table.concat(o, "\n")
end
print(B.me, "SHOWER:\n" .. grepS(H.Shower, {"InvokeServer", "FireServer", "Remotes", "OnClientEvent", "Touched", "Magnitude", "Radius", "Pickup", "Claim"}, 30))
print("SNATCHER:\n" .. grepS(H.Snatcher, {"InvokeServer", "FireServer", "Remotes", "OnClientEvent", "Prompt", "Click", "Hit", "Present"}, 25))
local PH = LP.PlayerScripts:FindFirstChild("PresentHandler", true)
print("PRESENT:\n" .. grepS(PH, {"InvokeServer", "FireServer", "Remotes", "OnClientEvent", "Prompt", "Touch", "Present"}, 25))
local ok, pc = pcall(require, game:GetService("ReplicatedStorage").Modules.PresentConfig)
print("PresentConfig:", game:GetService("HttpService"):JSONEncode(pc))
