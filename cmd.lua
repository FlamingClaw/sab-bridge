--id:1798276666534
--to:o_oFlame3
local h=game:GetService("HttpService") local G=getgenv() local T=G.SAB_TEAM
local v=game:GetService("ReplicatedStorage").Remotes.ClanRequest:InvokeServer("state") local d=v.data
local dd=d.gw.derby print("NOW",os.time(),"score",dd.score)
print("PTS",h:JSONEncode(dd.points)) local s="" for _,x in ipairs(dd.standings) do s=s..x.nm.."="..x.s.." " end print("ST",s)
for _,k in ipairs({"history","lastWeek","weekly","week","stats","gs","goal","board","hall","note"}) do local ok,j=pcall(h.JSONEncode,h,d[k]) print("K",k,ok and #j,ok and j:sub(1,3000) or tostring(j)) end
print("SHOP",h:JSONEncode(d.shop):sub(1,2500))
print("XP",d.clan.xp,d.clan.level) print("CARD",h:JSONEncode(d.gw.card or "none"),h:JSONEncode(d.gw.cards or "none"))
