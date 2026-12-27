--id:1798337469332
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T,S,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer local d=S.PX.data() local n={} local w=false local eq={} for _,x in ipairs(d.equipped or {}) do eq[tostring(x)]=true end
for _,p in ipairs(d.pets or {}) do if p.name=="PolarBear" then local v=p.variant or "" n[v]=(n[v] or 0)+1 if eq[tostring(p.id)] then w=true end end end
local names={} for _,p in ipairs(d.pets or {}) do if eq[tostring(p.id)] then names[#names+1]=(p.variant or "").." "..p.name end end
local e=T.role=="main" and T.econ or T.econRead() local wt={} for k in pairs(e and e.wanted or {}) do wt[#wt+1]=k end
local W=S.CFG.Pets.PolarBear or {}
print(B.me,os.date("%H:%M:%S"),"v"..T.version,"run",tostring(S.S.running),"polar",n[""] or 0,"Big",n.Big or 0,"Huge",n.Huge or 0,"worn",tostring(w),"| wanted",table.concat(wt,","),"tick",tostring(W.b),tostring(W.w),"|",table.concat(names,", "),"| live",T.dw.live.."/"..T.dw.n,"campSkip",tostring(T.campSkip()),"err",tostring(T.dw.err)) print("   pen:",tostring(S.PX.buyMsg),"| wish:",tostring(S.PX.wishMsg)) local c=0 for _,l in ipairs(T.log) do l=tostring(l) if (l:find("sold") or l:find("FUSE") or l:find("TRADE") or l:find("rror") or l:find("BOOST")) and c<4 then c=c+1 print("    ",l:sub(1,140)) end end
