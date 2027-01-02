--id:1798925531564
--to:o_oFlame3,PINKYSAYSG,trashgame6o9
local S,T,LP=getgenv().SAB,getgenv().SAB_TEAM,game.Players.LocalPlayer
local A={} 
local function cnt(list,src) local o={} for _,l in ipairs(list) do l=tostring(type(l)=="table" and (l.text or l[2] or l[1]) or l) if l:find("Banana") or l:find("Pancake") or l:find("Cheeseburger") or l:find("Grilled") or l:find("Cherry Pie") or l:find("CherryPie") then if not l:find("was stuck") then o[#o+1]=l end end end print(B.me,src,#o) for i=math.max(1,#o-8),#o do print("   ",o[i]:sub(1,170)) end end
cnt(S.logAll or {},"churnlog") cnt(T.log,"teamlog")
local st0=os.clock() for i=1,10 do
 local ok,d=pcall(function() return S.decide and S.decide() end)
 local s=S.S print(os.date("%H:%M:%S"),"status",tostring(s.status):sub(1,90),"| phase",tostring(s.phase),"| pad",tostring(T.padName and T.padName() or s.padName),"| why",tostring(s.why):sub(1,90),"| teamPause",tostring(s.teamPause),"limPause",tostring(T.limPause),"| mode",tostring(T.mode):sub(1,50),"held",tostring(LP:GetAttribute("SquishyEquipped"))) task.wait(1.5) end
