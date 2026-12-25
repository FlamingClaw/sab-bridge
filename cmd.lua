--id:1798202846511
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local RS=game:GetService("ReplicatedStorage") local LP=game.Players.LocalPlayer
local SAB,T=getgenv().SAB,getgenv().SAB_TEAM local S=SAB.S
local a={} for k,v in pairs(LP:GetAttributes()) do local kk=k:lower() if kk:find("luck") or kk:find("gold") or kk:find("perk") or kk:find("guildup") or kk:find("snow") or kk:find("saved") or kk:find("boost") or kk:find("roll") or kk:find("pet") and #tostring(v)<40 or kk:find("pull") then a[#a+1]=k.."="..tostring(v):sub(1,120) end end table.sort(a)
print("ACC",LP.Name,os.time(),"v",T.version,"mode",T.mode,"fill",T.fill and T.fill.best,"role",T.role,"mem",math.floor(game:GetService("Stats"):GetTotalMemoryUsageMb()))
print(table.concat(a," ; "))
local n={} for k in pairs(SAB.IX.need or {}) do n[#n+1]=k end print("need",table.concat(n,","))
local d={} for _,k in ipairs({"kiwi","pannacotta","guava","fruitpop","mooncake","rainbowbelt","smores","fruitycereal","dinonugget","frostedanimalcookie"}) do d[#d+1]=k.."="..tostring(SAB.IX.disc and SAB.IX.disc[k]) end print("disc",table.concat(d," "))
print("weather",RS:GetAttribute("CurrentWeather"),"srvluck",RS:GetAttribute("ServerLuck"),"cyc",RS:GetAttribute("WeatherCycle"))
if LP.Name=="FlamedYou2" then for k,v in pairs(RS:GetAttributes()) do print("RS",k,tostring(v):sub(1,90)) end end
