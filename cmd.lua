--id:1796955745028
--to:Trashgame6o9o
local LP = game.Players.LocalPlayer
local acts, ctx = {}, {}
for _, s in ipairs(LP.PlayerScripts:GetDescendants()) do
  if s:IsA("LocalScript") or s:IsA("ModuleScript") then
    local ok, src = pcall(decompile, s)
    if ok and type(src) == "string" then
      for a in src:gmatch('InvokeServer%(%s*[%w_]+%s*,%s*"([%w_]+)"') do acts[s.Name .. ":" .. a] = true end
      for line in src:gmatch("[^\n]+") do local l = line:lower() if (l:find("islands") or l:find("guild server") or l:find("leave island") or l:find("joinserver") or l:find("serverjoin")) and l:find('"') and #ctx < 25 then ctx[#ctx+1] = s.Name .. ": " .. line:gsub("^%s+", ""):sub(1, 150) end end
    end
  end
end
local l = {} for k in pairs(acts) do if k:find("Clan") or k:find("Guild") or k:lower():find("island") or k:lower():find("server") then l[#l+1] = k end end table.sort(l)
print(B.me, "actions:", table.concat(l, ", "):sub(1, 1500), "\n" .. table.concat(ctx, "\n"))
