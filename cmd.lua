--id:1795402798812
local SAB = getgenv().SAB
for i = 1, #SAB.logAll do local l = SAB.logAll[i] if l:find("FUSE") or l:find("fuse") or l:find("WISH") or l:find("TEAM") or l:find("ERR") or l:find("ADOPT") then print(l) end end
print("fuseMsg", SAB.FU.fuseMsg, "| buildMsg", SAB.FU.buildMsg)
