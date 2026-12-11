--id:1796962193635
--to:o_oFlame3,FlamedYou2,Trashgame6o9o,SeatOnMyPickle
local T = getgenv().SAB_TEAM local LP = game.Players.LocalPlayer local SAB = getgenv().SAB
local fz = {} for _, l in ipairs(T.log) do local s = tostring(l) if s:find("FROZEN") or s:find("rejoin") or s:find("Islands") then fz[#fz+1] = s:sub(1, 100) end end
local tl = {} for i = math.max(1, #T.log - 6), #T.log do tl[#tl+1] = tostring(T.log[i]):sub(1, 120) end
print(B.me, "place", game.PlaceId, "job", game.JobId:sub(1,8), "mode", tostring(T.mode):sub(1,100), "| paused", tostring(LP:GetAttribute("AutoRollPaused")), "AR", tostring(LP:GetAttribute("AutoRollOn")), "tr", tostring(T.tr.active), "pulls", T.dp.pulls, "unstick", T.unstick.pulls, "| frozen lines:", table.concat(fz, " / "), "\n" .. table.concat(tl, "\n"))
