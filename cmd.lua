--id:1796956142639
--to:PINKYSAYSG
local LP = game.Players.LocalPlayer
local acts = {}
local h = LP.PlayerScripts:FindFirstChild("ClanHandler", true)
for _, s in ipairs(h and h:GetDescendants() or {}) do
  if s:IsA("ModuleScript") or s:IsA("LocalScript") then
    local ok, src = pcall(decompile, s)
    if ok and type(src) == "string" then
      for a in src:gmatch('request%(%s*"([%w_]+)"') do acts[a] = (acts[a] or "") .. s.Name .. " " end
      for a in src:gmatch('send%(%s*"([%w_]+)"') do acts[a] = (acts[a] or "") .. s.Name .. " " end
      for a in src:gmatch('task%.spawn%(%s*send%s*,%s*"([%w_]+)"') do acts[a] = (acts[a] or "") .. s.Name .. " " end
    end
  end
end
local l = {} for k, v in pairs(acts) do l[#l+1] = k .. "(" .. v:sub(1, 40) .. ")" end table.sort(l)
print(B.me, table.concat(l, ", "))
