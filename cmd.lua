--id:1798156190586
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local G=getgenv() local SAB,T,LP=G.SAB,G.SAB_TEAM,game.Players.LocalPlayer
G.SAB_GLAZEPLACE=(B.me=="o_oFlame3" or B.me=="trashgame6o9") and true or nil
-- passive recorder: glaze bonus worn at each placement, result at each finish
if G.GPR then for _,c in ipairs(G.GPR.c) do pcall(function() c:Disconnect() end) end end
local R={c={},place={},fin={},t0=os.time(),alive=true} G.GPR=R
local WR=tonumber(LP:GetAttribute("WaxingCount")) or 0
R.c[1]=LP:GetAttributeChangedSignal("WaxingCount"):Connect(function()
  local w=tonumber(LP:GetAttribute("WaxingCount")) or 0
  if w>WR then R.place[#R.place+1]=("%s:%.2f"):format(os.date("%H%M"),tonumber(LP:GetAttribute("PetGlazeBonus")) or 0)
  elseif w<WR then R.fin[#R.fin+1]=("%s:%.2f"):format(os.date("%H%M"),tonumber(LP:GetAttribute("PetGlazeBonus")) or 0) end
  WR=w end)
print(B.me,"glazeplace",tostring(G.SAB_GLAZEPLACE),"team glaze",SAB.CFG.TeamGlaze,"fn",tostring(SAB.TM.placeTeam and SAB.TM.placeTeam()),"v"..T.version)
