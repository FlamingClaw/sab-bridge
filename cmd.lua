--id:1798204519272
--to:PINKYSAYSG
local G=getgenv() if B.me~="PINKYSAYSG" then return end
local PPS=game:GetService("ProximityPromptService") local n=0
for _,c in ipairs(getconnections(PPS.PromptShown)) do local f=c.Function local ok,s=pcall(debug.info,f,"s") if ok and type(s)=="string" and s:find("ExpressivePrompts",1,true) then c:Disable() G.MEMOFFC=c n=n+1 end end
G.MEMSHOW={n=0,def=0,t=os.clock()}
G.MEMSHOWC=PPS.PromptShown:Connect(function(p) G.MEMSHOW.n=G.MEMSHOW.n+1 if p.Style==Enum.ProximityPromptStyle.Default then G.MEMSHOW.def=G.MEMSHOW.def+1 p.Style=Enum.ProximityPromptStyle.Custom end end)
local T=G.SAB_TEAM print("disabled",n,"rolls attr", (function() local o={} for k,v in pairs(game.Players.LocalPlayer:GetAttributes()) do if k:find("Roll") or k:find("Pull") then o[#o+1]=k.."="..tostring(v) end end return table.concat(o," ") end)())
