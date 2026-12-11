--id:1796955716897
--to:Trashgame6o9o
local RS = game:GetService("ReplicatedStorage") local LP = game.Players.LocalPlayer
local rem = {} for _, d in ipairs(RS:GetDescendants()) do if (d:IsA("RemoteFunction") or d:IsA("RemoteEvent")) and (d.Name:lower():find("island") or d.Name:lower():find("guildserver") or d.Name:lower():find("teleport") or d.Name:lower():find("travel")) then rem[#rem+1] = d:GetFullName() end end
print(B.me, "remotes:", table.concat(rem, ", "))
local hits = {}
for _, s in ipairs(LP.PlayerScripts:GetDescendants()) do
  if s:IsA("LocalScript") or s:IsA("ModuleScript") then
    local ok, src = pcall(decompile, s)
    if ok and type(src) == "string" and src:lower():find("island") then
      for line in src:gmatch("[^\n]+") do
        local l = line:lower()
        if l:find("island") and (l:find("invoke") or l:find("fire") or l:find('"') ) and #hits < 25 then hits[#hits+1] = s.Name .. ": " .. line:gsub("^%s+", ""):sub(1, 160) end
      end
    end
  end
end
print(table.concat(hits, "\n"))
