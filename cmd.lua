--id:1796521283715
--to:all
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local o = {} for n, w in pairs(SAB.CFG.Pets or {}) do if w.b or w.w or w.s then o[#o + 1] = n .. (w.s and "(stock)" or "") end end table.sort(o)
local wl = {} pcall(function() local W = SAB.PX.wishes() for n in pairs(W or {}) do wl[#wl + 1] = n end end)
print(B.me, "adopt/wish on:", table.concat(o, ","), "| wishes running:", table.concat(wl, ","), "| pet auto", tostring(T.pet.auto))
