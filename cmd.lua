--id:1796708370513
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage")
local out = {}
local function dump(t, p, dep)
  for k, v in pairs(t) do
    if type(v) == "table" then if dep < 4 then dump(v, p .. tostring(k) .. ".", dep + 1) end
    elseif type(v) ~= "function" then out[#out + 1] = p .. tostring(k) .. "=" .. tostring(v):sub(1, 60) end
  end
end
local names = {}
for _, m in ipairs(RS:GetDescendants()) do
  if m:IsA("ModuleScript") then
    local n = m.Name:lower()
    if n:find("derby") or n:find("weekly") or n:find("clan") or n:find("guild") then names[#names + 1] = m:GetFullName()
      if n:find("config") or n:find("weekly") or n:find("derby") then
        local ok, t = pcall(require, m)
        if ok and type(t) == "table" then out[#out + 1] = "### " .. m:GetFullName() dump(t, "", 0) end
      end
    end
  end
end
table.sort(out)
writefile("SAB/derbycfg.txt", table.concat(names, "\n") .. "\n\n" .. table.concat(out, "\n"))
print(B.me, "modules:", table.concat(names, ", "), "| lines", #out)
