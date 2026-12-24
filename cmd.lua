--id:1798114075472
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local G=getgenv() local SAB,T=G.SAB,G.SAB_TEAM
local function s(f) local ok,v=pcall(f) return ok and tostring(v) or "?" end
local LP=game.Players.LocalPlayer
print(B.me,"boot",tostring(G.BOOT_ERR),"ref",tostring(G.SAB_ALT_REF):sub(1,7),"CHURN",s(function() return SAB.VERSION or SAB.version end),"team v"..s(function() return T.version end),"kind",s(function() return T.serverKind() end),"run",s(function() return SAB.S.running end),"reason",s(function() return SAB.S.reason end):sub(1,70),"mode",s(function() return T.mode end),"BEST",s(function() return T.BEST end),"held",s(function() return LP:GetAttribute("SquishyEquipped") end),"$/s",s(function() return LP:GetAttribute("IncomePerSecond") end),"fps",s(function() return math.floor(workspace:GetRealPhysicsFPS()) end),"mem",s(function() return math.floor(game:GetService("Stats"):GetTotalMemoryUsageMb()) end),"robux blk",s(function() return G.SAB_NOROBUX.n end))
if T then for i=math.max(1,#T.log-7),#T.log do print("  T:",tostring(T.log[i]):sub(1,220)) end local n=0 for _,l in ipairs(T.log) do if l:lower():find("error") then n=n+1 print("  TERR",l:sub(1,220)) end end end
if SAB then for _,l in ipairs(SAB.logAll or {}) do local t=type(l)=="table" and (l.t or "") or tostring(l) if t:find("ERR") then print("  CERR",t:sub(1,220)) end end end
