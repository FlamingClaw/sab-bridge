--id:1798203094299
--to:all
local G=getgenv() local SAB,T=G.SAB,G.SAB_TEAM local LP=game.Players.LocalPlayer local RS=game.ReplicatedStorage
local function a(n) return tostring(LP:GetAttribute(n)) end
print("=",B.me,"free",a"PresentsFree","ready",a"PresentsReady","today",a"PresentsToday","extras",a"PresentsExtras","dice",a"DiceTickets","gold",a"GoldenPulls","saved",a"SavedBoosts","flakes",a"Snowflakes","adv",a"AdventReady","steady",a"SteadyIncomePerSecond","inc",a"IncomePerSecond","away",a"OfflineSeconds","waxLongest",a"WaxLongest","waxing",a"WaxingCount","T.x11",T.x11.msg)
local n=0 for _,l in ipairs(SAB.logAll) do local s=type(l)=="table" and (l.t or "") or tostring(l) if s:find("PRESENT") or s:find("[Oo]ffline") or s:find("error") then n=n+1 if n<8 then print("  ",s:sub(1,160)) end end end
if B.me=="o_oFlame3" then
 local ok,c=pcall(require,RS.Modules.PresentConfig) print(ser(c,3,60))
 local ok2,s=pcall(decompile,RS.Modules.PresentConfig) print(tostring(s):sub(1,6000))
 print("now",workspace:GetServerTimeNow(),"openTime",c.openTime and c.openTime())
end
