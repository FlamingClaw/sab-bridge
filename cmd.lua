--id:1798531004959
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T = getgenv().SAB_TEAM
local r = T.reopenRead(T.me)
print(B.me, "v" .. T.version, "armed", tostring(T.reopenOn()), "limit GB", T.rc.gb, "real GB", ("%.1f"):format(getgenv().SAB.PF.memReal and getgenv().SAB.PF.memReal / 1024 or 0), "server", T.serverKind(), "msg", T.rc.msg)
print("   closed", r.closed and os.date("%m-%d %H:%M:%S", r.closed), "back after", r.back and r.closed and (r.back - r.closed) .. " s", r.why, "times in the last hour", T.reopenCount(r, os.time()))
