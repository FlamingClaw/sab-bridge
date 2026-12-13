--id:1797125156301
--to:o_oFlame3
local SAB = getgenv().SAB
local P = SAB.S.plot local o = {}
for _, w in ipairs(P.WaxStations:GetChildren()) do
  if not w:GetAttribute("HasSquishy") and #o < 4 then
    local a = {} for k, v in pairs(w:GetAttributes()) do a[#a+1] = k .. "=" .. tostring(v) end
    local h = w:FindFirstChild("SquishyPlaceHolder") local p = h and h:FindFirstChild("PlacePrompt")
    o[#o+1] = w.Name .. " [" .. table.concat(a, ",") .. "] prompt " .. tostring(p and p.Enabled) .. " desc " .. #w:GetDescendants()
  end
end
print(B.me, "\n" .. table.concat(o, "\n"))
