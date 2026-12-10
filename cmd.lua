--id:1796900238297
--to:o_oFlame3
local LP = game.Players.LocalPlayer
local found, acts, ctx = {}, {}, {}
local roots = { LP.PlayerScripts, LP.PlayerGui, game.ReplicatedStorage, game.StarterPlayer }
for _, r in ipairs(roots) do
  for _, d in ipairs(r:GetDescendants()) do
    if (d:IsA("LocalScript") or d:IsA("ModuleScript")) and (d.Name:lower():find("clan") or d.Name:lower():find("guild")) then
      local ok, src = pcall(decompile, d)
      if ok and type(src) == "string" then
        found[#found + 1] = d:GetFullName() .. "(" .. #src .. ")"
        writefile("SAB/dec_guild_" .. d.Name .. ".txt", src)
        for a in src:gmatch('InvokeServer%(%s*"([%w_]+)"') do acts[a] = true end
        for a in src:gmatch('FireServer%(%s*"([%w_]+)"') do acts["F:" .. a] = true end
      end
    end
  end
end
local al = {} for a in pairs(acts) do al[#al + 1] = a end table.sort(al)
print(B.me, "scripts:", table.concat(found, ", "), "| actions:", table.concat(al, ","))
