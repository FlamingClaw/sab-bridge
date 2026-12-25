--id:1798202649714
--to:o_oFlame3,PINKYSAYSG
local G=getgenv() local T,SAB,LP=G.SAB_TEAM,G.SAB,game.Players.LocalPlayer local RS=game:GetService("ReplicatedStorage")
local C=require(RS.Modules.PresentConfig) local now=workspace:GetServerTimeNow()
print(B.me,"openAt in",math.floor((C.openAt-now)/60),"min","ready",LP:GetAttribute("PresentsReady"),"hash",game.PlaceVersion,"pid?")
local ok,v=pcall(function() return RS.Remotes.PresentAction:InvokeServer("state") end) print("  state",ok and game:GetService("HttpService"):JSONEncode(v):sub(1,500) or tostring(v))
local open={} for _,g in ipairs(LP.PlayerGui:GetDescendants()) do if g:IsA("GuiObject") and g.Visible and g.AbsoluteSize.X>500 and g.AbsoluteSize.Y>300 and #open<12 then local r=g local vis=true while r and r~=LP.PlayerGui do if r:IsA("GuiObject") and not r.Visible then vis=false end if r:IsA("ScreenGui") and not r.Enabled then vis=false end r=r.Parent end if vis then open[#open+1]=g:GetFullName():gsub("Players%.[^.]+%.PlayerGui%.","") end end end
print("  big gui",table.concat(open," | "):sub(1,700))
print("  UpdateLog top",game:GetService("HttpService"):JSONEncode(require(RS.Modules.UpdateLog)):sub(1,100))
