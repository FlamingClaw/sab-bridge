--id:1798276962187
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local h=game:GetService("HttpService") local T=getgenv().SAB_TEAM local LP=game.Players.LocalPlayer
local v=game:GetService("ReplicatedStorage").Remotes.ClanRequest:InvokeServer("state") local d=v.data local dd=d.gw.derby
local b={} for _,l in ipairs({d.shop.daily,d.shop.list}) do for _,x in ipairs(l) do if x.bought then b[#b+1]=x.id end end end
local a={} for k,x in pairs(LP:GetAttributes()) do local y=k:lower() if y:find("finish") then a[#a+1]=k.."="..tostring(x) end end
print(B.me,os.time(),"mine",dd.mine,"k",h:JSONEncode(dd.mineK),"pts",d.points,"xp",d.clan.xp,"boughtToday",#b,table.concat(b,","),"finish",table.concat(a," "),"card",tostring(d.gw.card),"dw",T.dw.why,"open",T.clan.open,"stuck",#T.clan.texts)
if B.me=="o_oFlame3" then local s="" for _,x in ipairs(dd.standings) do s=s..x.nm.."="..x.s.." " end print("ST",dd.score,s,"rank",d.weekly.rank,"flags",h:JSONEncode(dd.flags)) end
