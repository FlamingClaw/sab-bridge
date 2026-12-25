--id:1798203034947
--to:o_oFlame3
local G=getgenv() local SAB,T=G.SAB,G.SAB_TEAM local LP=game.Players.LocalPlayer
local mg=LP.PlayerGui.MainGui
local g=mg:FindFirstChild("PresentOpenGui")
print("=",B.me,"PresentsVisitBusy",LP:GetAttribute("PresentsVisitBusy"),"PresentsReady",LP:GetAttribute("PresentsReady"),"gui",g and g.Visible, g and g.ClassName)
if g then for _,d in ipairs(g:GetDescendants()) do if d:IsA("GuiObject") and not d:FindFirstAncestorWhichIsA("ViewportFrame") then print(d:GetFullName():match("PresentOpenGui%.?(.*)"),d.ClassName,d.Visible and "V" or "-",(d:IsA("TextLabel") or d:IsA("TextButton")) and ("'"..d.Text:sub(1,60).."'") or "",math.floor(d.AbsoluteSize.X).."x"..math.floor(d.AbsoluteSize.Y)) end end end
local ls=LP.PlayerScripts:FindFirstChild("LocalScript",true)
local ph=ls and ls:FindFirstChild("PresentHandler") if ph then local n={} for _,c in ipairs(ph:GetChildren()) do n[#n+1]=c.Name end print("PH",table.concat(n,",")) end
for _,l in ipairs(T.log) do if l:find("PRESENT") then print(l) end end
local n={} for _,c in ipairs(mg:GetChildren()) do if c:IsA("GuiObject") and c:FindFirstChild("ExitButton") then n[#n+1]=c.Name end end print("exit panels:",table.concat(n," "))
print("T.wc",T.wc and T.wc.n,"x11",T.x11.msg)
if ph and decompile then local out={} for _,c in ipairs({ph,unpack(ph:GetChildren())}) do local ok,s=pcall(decompile,c) out[#out+1]="--- "..c.Name.."\n"..tostring(s) task.wait() end B.post("ph",table.concat(out,"\n")) end
