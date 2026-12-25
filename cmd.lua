--id:1798157182177
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local G=getgenv() local T,LP,R=G.SAB_TEAM,game.Players.LocalPlayer,G.GPR
local n=0 local fl=workspace:GetChildren() local cnt=0
for _,p in ipairs(workspace:GetDescendants()) do cnt=cnt+1 if p.Name=="GlazeAheadGui" then n=n+1 end if cnt%4000==0 then task.wait() end end
print(B.me,"| adv",T.adv.msg,"| held",tostring(LP:GetAttribute("SquishyEquipped")),"gold",tostring(LP:GetAttribute("GoldenPulls")),"run",tostring(G.SAB.S.running),"mode",tostring(T.mode):sub(1,60),"| GlazeAhead",n,"| placed",table.concat(R.place," "),"| finished",table.concat(R.fin," "))
for i=1,#T.log do local l=T.log[i] if l:find("ADVENT") or l:find("DICE") or l:find("GOLD") or l:find("glaz") or l:find("rror") then print("   ",l:sub(1,190)) end end
