--id:1798203378531
--to:o_oFlame3,trashgame6o9
local RS = game:GetService("ReplicatedStorage")
local LP = game:GetService("Players").LocalPlayer
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local o = {}
if B.me == "o_oFlame3" then
  local ok2, v = pcall(function() return RS.Remotes.EditStack:InvokeServer("State", nil) end)
  if ok2 and type(v) == "table" and v.state then
    for _, e in ipairs(v.state.stored or {}) do if tostring(e.name):find("Frosted") or tostring(e.name):find("Dino") then local p = {} for k, x in pairs(e) do p[#p + 1] = k .. "=" .. tostring(x) end table.sort(p) o[#o + 1] = table.concat(p, " ") end end
    local e = v.state.entries[1] local p = {} for k, x in pairs(e) do p[#p + 1] = k .. "=" .. tostring(x) end o[#o + 1] = "entry1 " .. table.concat(p, " ")
  end
end
local O = getgenv().INC_OBS
if O then
  o[#o + 1] = ("obs %ds place %d fin %d glzflag %s"):format(workspace:GetServerTimeNow() - O.t0, #O.place, #O.fin, tostring(getgenv().SAB_GLAZEPLACE))
  for _, e in ipairs(O.place) do o[#o + 1] = ("PLACE st%s %s +%ds prev %s gb %s left %d | %s"):format(e.st.Name, tostring(e.name), e.at - O.t0, tostring(e.prev), tostring(e.gb), e.ends - e.at, tostring(e.snap)) end
end
o[#o + 1] = "DP " .. tostring(T.dp and T.dp.pulls) .. " held " .. tostring(LP:GetAttribute("SquishyEquipped")) .. " waxing " .. tostring(LP:GetAttribute("WaxingCount")) .. " pulls " .. tostring(LP:GetAttribute("PetPullCount")) .. " t " .. workspace:GetServerTimeNow()
B.post("chk", table.concat(o, "\n")) print(B.me, "ok")
