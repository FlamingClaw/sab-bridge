--id:1798203153045
--to:o_oFlame3,trashgame6o9,FlamedYou2
-- read-only: GPR recorder, stations with GlazeAhead, CHURN log lines about glazes, storage
local LP = game:GetService("Players").LocalPlayer
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local o = {}
o[#o+1] = "GLAZEPLACE " .. tostring(getgenv().SAB_GLAZEPLACE) .. " ver " .. tostring(T.version) .. " finished " .. tostring(SAB.TM.finished) .. " glazed " .. tostring(SAB.TM.glazed)
local R = getgenv().GPR
if R then o[#o+1] = "GPR place " .. table.concat(R.place, " ") .. " | fin " .. table.concat(R.fin, " ") .. " t0 " .. tostring(R.t0) end
local pl = T.myPlot and T.myPlot() or (SAB.PF and SAB.PF.plot and SAB.PF.plot())
o[#o+1] = "plot " .. tostring(pl)
local list = SAB.TM.list or {}
local t = workspace:GetServerTimeNow()
for _, w in ipairs(list) do
  local st = w.st
  local at = {} for k, v in pairs(st:GetAttributes()) do at[#at+1] = k .. ":" .. tostring(v):sub(1, 40) end table.sort(at)
  local g = st:FindFirstChild("GlazeAheadGui", true)
  local txt = "" if g then for _, d in ipairs(g:GetDescendants()) do if d:IsA("TextLabel") then txt = txt .. d.Text .. "/" end end end
  o[#o+1] = st.Name .. " " .. tostring(w.name) .. " left " .. math.floor(w.ends - t) .. " ahead=" .. tostring(g ~= nil) .. "," .. (g and tostring(g.Enabled) or "") .. "," .. txt .. " " .. table.concat(at, ";")
end
local lg = SAB.LOG or SAB.log or (SAB.S and SAB.S.log) or {}
local n = 0
if type(lg) == "table" then for i = #lg, 1, -1 do local s = tostring(type(lg[i]) == "table" and (lg[i].text or lg[i][1]) or lg[i]) if s:find("GLAZED") or s:find("no glaze") then n = n + 1 if n <= 25 then o[#o+1] = s:sub(1, 160) end end end o[#o+1] = "log " .. #lg .. " glaze lines " .. n end
B.post("glz", table.concat(o, "\n")) print(B.me, "ok", #o)
