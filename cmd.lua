--id:1796944555385
--to:autofarmcash0
local RS = game.ReplicatedStorage
local out = {}
for _, m in ipairs(RS.Modules:GetChildren()) do
  if m:IsA("ModuleScript") and (m.Name:find("Wax") or m.Name:find("Plot") or m.Name:find("Station")) then
    local ok, t = pcall(require, m)
    if ok and type(t) == "table" then
      local ks = {} for k, v in pairs(t) do ks[#ks+1] = tostring(k) .. "=" .. (type(v) == "table" and ("{" .. #v .. "}") or tostring(v):sub(1, 30)) end
      out[#out+1] = m.Name .. ": " .. table.concat(ks, " "):sub(1, 400)
    end
  end
end
local LP = game.Players.LocalPlayer
local a = {} for k, v in pairs(LP:GetAttributes()) do if k:find("Wax") or k:find("Station") or k:find("Floor") or k:find("Level") or k:find("Rebirth") or k:find("Stack") then a[#a+1] = k .. "=" .. tostring(v):sub(1, 30) end end
print(B.me, table.concat(out, " || "), "| attrs", table.concat(a, " "), "| floors", tostring(getgenv().SAB.S.plot:GetAttribute("FloorsUnlocked")))
