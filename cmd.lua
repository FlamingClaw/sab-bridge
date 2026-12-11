--id:1796952887140
--to:o_oFlame3
local SAB = getgenv().SAB local T = getgenv().SAB_TEAM
local LP = game.Players.LocalPlayer
local out = {}
for i = 1, 6 do
  local U = T.unstick
  local pn = T.padName and T.padName()
  local k = pn and pn:gsub("Butter$", ""):lower()
  local w = pn and SAB.IX.want and SAB.IX.want(pn) 
  out[#out+1] = ("pad=%s wantIX=%s padAge=%s pausedAge=%s pulls=%s atIn=%.0f tr=%s crate=%s camp=%s run=%s st=%s"):format(tostring(pn), tostring(w), U.padSince and math.floor(os.clock()-U.padSince) or "-", U.pausedSince and math.floor(os.clock()-U.pausedSince) or "-", U.pulls, U.at - os.clock(), tostring(T.tr and T.tr.active), tostring(T.cratePrize and T.cratePrize()), tostring(T.campFirst), tostring(SAB.S.running), tostring(SAB.S.status):sub(1,60))
  task.wait(5)
end
print(B.me, "paused:", tostring(LP:GetAttribute("AutoRollPaused")), "\n" .. table.concat(out, "\n"))
local wl = {} for _, n in ipairs({"BreakfastButter","MuffinButter","PeachButter","FunnelCakeButter"}) do wl[#wl+1] = n .. "=" .. tostring(SAB.IX.want and SAB.IX.want(n)) .. "/" .. tostring(SAB.CFG.Targets[n]) end
print("wants", table.concat(wl, ","), "Targets keys:", (function() local t = {} for k in pairs(SAB.CFG.Targets) do t[#t+1] = k end return table.concat(t, ","):sub(1, 400) end)())
