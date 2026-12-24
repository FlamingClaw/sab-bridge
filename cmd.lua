--id:1798114449648
--to:all
local RS=game:GetService("ReplicatedStorage") local LP=game.Players.LocalPlayer
local H=game:GetService("HttpService") local G=getgenv() local T=G.SAB_TEAM local R=RS.Remotes
local ok,st=pcall(function() return R.WrappingAction:InvokeServer("state") end)
local pk={} local ok2,e=pcall(function() for i,p in ipairs(T.wrapPick(st.rows)) do if i<=9 then pk[#pk+1]=p.name.."x"..p.count.."@"..p.flakes end end pk[#pk+1]="n="..#T.wrapPick(st.rows) end)
local pd="?" pcall(function() local d=H:JSONDecode(LP:GetAttribute("PetsData")) local n,h=0,{} for _,p in ipairs(d.pets) do n=n+1 local k=(p.variant or "").." "..p.name h[k]=(h[k] or 0)+1 end local s={} for k,v in pairs(h) do if k:find("Huge") then s[#s+1]=k..":"..v end end local ks={} for k,v in pairs(d) do if k~="pets" then ks[#ks+1]=k.."="..tostring(v):sub(1,30) end end pd=n.." pets | "..table.concat(s,",").." | "..table.concat(ks,",") end)
print(B.me,"picks",ok2 and table.concat(pk," ") or e,"| today",st.today)
print("pets",pd)
print("flags altPecan",T.claimAltPecan,"role",T.role,"wrapmsg",T.wrap.msg,"next",math.floor(T.wrap.at-os.clock()),"XMASTREE",G.SAB_TEAM_XMASTREE,"SNOW",G.SAB_TEAM_SNOW,"plan",G.SAB_TEAM_SNOWPLAN~=nil,"WRAP",G.SAB_TEAM_WRAP,"clan",T.clan and H:JSONEncode(T.clan.left or {}),"open",T.clan and T.clan.open)
print("InWorkshop",LP:GetAttribute("InWorkshop"),"Island",LP:GetAttribute("Island"),"GiftsWrapped",LP:GetAttribute("GiftsWrapped"),"flakes",LP:GetAttribute("Snowflakes"),LP:GetAttribute("SnowflakesTotal"),"CW",workspace:FindFirstChild("ChristmasWorkshop")~=nil,"door",workspace:FindFirstChild("ChristmasWorkshopDoor")~=nil)
for _,l in ipairs(T.log) do local s=tostring(l) if s:find("ADVENT") or s:find("WRAP") or s:find("SNOWFL") then print("  L",s:sub(1,140)) end end
