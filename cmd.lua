--id:1796900862327
--to:Trashgame6o9o
local RS = game.ReplicatedStorage
local out = {}
for _, m in ipairs(RS.Modules:GetChildren()) do
  if m:IsA("ModuleScript") and (m.Name:lower():find("mult") or m.Name:lower():find("rebirth")) then
    local ok, t = pcall(require, m)
    local function dump(t, p, dep) for k, v in pairs(t) do if type(v) == "table" then if dep < 3 then dump(v, p .. tostring(k) .. ".", dep + 1) end elseif type(v) ~= "function" then out[#out+1] = p .. tostring(k) .. "=" .. tostring(v):sub(1, 40) end end end
    out[#out+1] = "## " .. m.Name
    if ok and type(t) == "table" then dump(t, "", 0) end
  end
end
print(B.me, table.concat(out, " ; "):sub(1, 3500))
