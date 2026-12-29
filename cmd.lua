--id:1798525998201
--to:o_oFlame3
local S,T=getgenv().SAB,getgenv().SAB_TEAM local FU,TM=S.FU,S.TM
print("tooFast hook",type(T.tooFast),"share",T.dw.share,T.dw.on,"secs1",T.DW_TIERS[1].secs)
local ok,m=pcall(function() return require(game.ReplicatedStorage.Modules.GamepassPerks).getWaxPassMult(game.Players.LocalPlayer) end) print("mult",ok,tostring(m):sub(1,150))
print("val bear",T.tooFast(function() return 0.2625 end),"none",T.tooFast(function() return 0 end))
print("cur",tostring(TM.cur),"want",tostring(TM.want))
local d=S.PX.data() for i,t in ipairs(d.teams or {}) do local n={} for _,id in ipairs(t.pets or {}) do for _,p in ipairs(d.pets) do if p.id==id then n[#n+1]=(p.variant or "").." "..p.name end end end print("team",t.name,table.concat(n,", ")) end
print("lastBuild ago",FU.lastBuild and os.clock()-FU.lastBuild, tick and FU.lastBuild and tick()-FU.lastBuild) for _,l in ipairs(T.log) do l=tostring(l) if l:find("DERBY") or l:find("pets the others") then print("  ",l:sub(1,170)) end end
for _,l in ipairs(S.logAll or {}) do l=tostring(type(l)=="table" and (l.text or l[2] or l[1]) or l) if l:lower():find("team") and (l:lower():find("built") or l:lower():find("rebuil") or l:lower():find("pets")) then print("  C",l:sub(1,200)) end end
