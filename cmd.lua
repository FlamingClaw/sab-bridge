--id:1798324580603
--to:all
local G=getgenv() if G.PTO then local O=G.PTO local st,off,n={},0,0 for _,e in ipairs(O.ev) do if e[2]=="FlamedYou2" then local z=e[3]:find("sw0 ",1,true) if z and not st.s then st.s=e[1] n=n+1 elseif not z and st.s then off=off+e[1]-st.s st.s=nil end end end print(B.me,("elephant off %d times, %.0f s of %.0f"):format(n,off,os.time()-O.t0))
 local pl={} for _,q in ipairs(O.ord) do local e=O.w[q] if not e.old and e.n and e.n~="FireNoodlesButter" then local r=pl[e.o] or {0,0} pl[e.o]=r r[1]=r[1]+1 local full=1875/(1+(e.a.PetSocialWax or 0))/1.04*(e.o=="o_oFlame3" and .5 or 1) if e.l0<full*.7 then r[2]=r[2]+1 end end end for k,r in pairs(pl) do print("  hs",k,r[2],"of",r[1]) end end
if G.PTP then local O=G.PTP print(B.me,"pads",O.n,"best",O.by.BEST or 0,"leg",O.by.Legendary or 0) end
G.PTO,G.PTO2,G.PTP=nil,nil,nil print(B.me,"observers off")
