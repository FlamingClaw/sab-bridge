--id:1797111530683
--to:PINKYSAYSG
local LP = game.Players.LocalPlayer
local o = {}
for _, s in ipairs(LP.PlayerScripts:GetDescendants()) do
  if s:IsA("LocalScript") or s:IsA("ModuleScript") then
    local ok, src = pcall(decompile, s)
    if ok and type(src) == "string" and src:find("ChristmasAction") then
      local lines = {} for l in src:gmatch("[^\n]+") do lines[#lines+1] = l end
      for i, l in ipairs(lines) do
        if l:find("ChristmasAction") or l:find('"buy') or l:find('"claim') or l:find('"prize') or l:find("InvokeServer") then o[#o+1] = s.Name .. ":" .. i .. ": " .. l:gsub("^%s+", ""):sub(1, 140) end
      end
    end
  end
end
local RS = game:GetService("ReplicatedStorage")
local a, b = RS.Remotes.ChristmasAction:InvokeServer("state")
print(B.me, "\n" .. table.concat(o, "\n"):sub(1, 3000), "\nSTATE", tostring(a), game:GetService("HttpService"):JSONEncode(b):sub(1, 1500))
