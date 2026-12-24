--id:1798115187904
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local LP=game.Players.LocalPlayer local T,SAB=getgenv().SAB_TEAM,getgenv().SAB
local mg=LP.PlayerGui.MainGui local vis={} for _,g in ipairs(mg:GetChildren()) do if g:IsA("GuiObject") and g.Visible and g.Name:find("Gui") then vis[#vis+1]=g.Name end end
local L={} for _,x in ipairs(T.log or {}) do local s=tostring(x) if s:find("daily") or s:find("ADVENT") or s:find("SNOW") then L[#L+1]=s:sub(1,130) end end
local ref={} for k in pairs(T.adv.refused or {}) do ref[#ref+1]=k end
print(B.me,"advReady",LP:GetAttribute("AdventReady"),"adv",tostring(T.adv.msg),"at",T.adv.at-os.clock(),"opened",T.adv.opened,"ref",table.concat(ref,","),"BoostCard",mg:FindFirstChild("BoostCardGui") and mg.BoostCardGui.Visible,"vis",table.concat(vis,","),"saved",LP:GetAttribute("SavedBoosts"),"claimable",LP:GetAttribute("DailyClaimable"),"pot",LP:GetAttribute("DailyBoostEndsAt"),"PL",LP:GetAttribute("GuildPerkLuck"),"PW",LP:GetAttribute("GuildPerkWax"),"calls",T.calls.sent,T.calls.helpedAll,T.calls.msg,"| ",table.concat(L," / ",math.max(1,#L-5)))
