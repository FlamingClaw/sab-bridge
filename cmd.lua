--id:1798114803864
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local LP=game.Players.LocalPlayer local H=game:GetService("HttpService") local RS=game:GetService("ReplicatedStorage")
local SAB,T=getgenv().SAB,getgenv().SAB_TEAM
local out={seen=T.ask.seen,total=T.ask.total,disc={},best=SAB.CFG.BestCrate,arUn=T.unstick and T.unstick.pulls}
for _,k in ipairs({"rainbowbelt","smores","fruitycereal","dinonugget","frostedanimalcookie","mooncake"}) do out.disc[k]=SAB.IX.disc and SAB.IX.disc[k] or false end
local r=RS.Remotes:FindFirstChild("WrappingAction") local ok,st=pcall(function() return r:InvokeServer("state") end)
if ok and type(st)=="table" then out.wrap={today=st.today,cap=st.cap,rows={}} for _,x in ipairs(st.rows or {}) do if x.name=="MooncakeButter" or tostring(x.rarity)=="Sleepover" or tostring(x.rarity)=="Limited" then out.wrap.rows[#out.wrap.rows+1]=x end end end
out.pick={} for i,p in ipairs(T.wrapPick(ok and st.rows or {})) do if i<=4 then out.pick[i]=p end end
local w={} for _,x in ipairs(SAB.S.plot.WaxStations:GetChildren()) do if x:GetAttribute("HasSquishy") then local a=x:GetAttributes() w[#w+1]=a end end out.st=w[1]
local pr=getgenv().BUTTER_PROBE out.dur=pr and pr.dur out.n=pr and pr.n out.rar=pr and pr.rar out.but=pr and pr.but
print(H:JSONEncode(out))
