--id:1795644825615
--to:PINKYSAYSG,o_oFlame3
local s = game:GetService("Players").LocalPlayer.PlayerScripts:FindFirstChild("Codes", true)
local ok, c = pcall(decompile, s)
B.post("codes", ok and tostring(c) or "fail")
-- stations right now
local SAB = getgenv().SAB
local ws = SAB.S.plot and SAB.S.plot:FindFirstChild("WaxStations")
local busy, list = 0, {}
for _, st in ipairs(ws and ws:GetChildren() or {}) do
  if st:GetAttribute("HasSquishy") then busy = busy + 1 list[#list+1] = tostring(st:GetAttribute("PourSquishy") or st:GetAttribute("Squishy") or "?") .. " ends " .. tostring(math.floor((tonumber(st:GetAttribute("PourEnd")) or 0) - workspace:GetServerTimeNow())) .. "s" end
end
print(B.me, "stations busy", busy, table.concat(list, "; "))
local L = SAB.logAll for i = math.max(1, #L - 5), #L do print("log", typeof(L[i])=="table" and (L[i].t or B.ser(L[i],2)) or L[i]) end
