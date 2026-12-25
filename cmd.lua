--id:1798202564350
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local G=getgenv() local T,SAB,LP=G.SAB_TEAM,G.SAB,game.Players.LocalPlayer
print(B.me,"job",game.JobId:sub(1,8),"up",math.floor(workspace.DistributedGameTime/60).."m","| farm",tostring(SAB~=nil),"team v"..tostring(T and T.version),"run",tostring(SAB and SAB.S.running),"reason",tostring(SAB and SAB.S.reason):sub(1,60),"mode",tostring(T and T.mode):sub(1,80),"kind",T and T.serverKind and tostring(T.serverKind()),"| fps",tostring(SAB and math.floor(SAB.PF.fps or 0)),"guard",tostring(G.SAB_NOROBUX and G.SAB_NOROBUX.on),"mem",math.floor(game:GetService("Stats"):GetTotalMemoryUsageMb()),"heap",math.floor(gcinfo()/1024),"| held",tostring(LP:GetAttribute("SquishyEquipped")),"wax",tostring(LP:GetAttribute("WaxingCount")),"$/s",tostring(LP:GetAttribute("IncomePerSecond")),"gold",tostring(LP:GetAttribute("GoldenPulls")),"saved",tostring(LP:GetAttribute("SavedBoosts")))
local n={} for _,p in ipairs(game.Players:GetPlayers()) do n[#n+1]=p.Name end print("  players",table.concat(n,","))
if T then for i=math.max(1,#T.log-8),#T.log do print("  ",T.log[i]:sub(1,170)) end end
