--id:1798116499620
--to:o_oFlame3,FlamedYou2,PINKYSAYSG
local T,SAB,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer
local v=game:GetService("ReplicatedStorage").Remotes.EditStack:InvokeServer("State",nil) local st=v.state
local by,gl={},{} for _,e in ipairs(st.entries) do local k=e.name..(e.limited and "*" or "") by[k]=(by[k] or 0)+1 if e.glaze and e.glaze~="" then gl[e.glaze]=(gl[e.glaze] or 0)+1 end end
local a={} for k,n in pairs(by) do a[#a+1]=k.."="..n end table.sort(a) local g={} for k,n in pairs(gl) do g[#g+1]=k.."="..n end
print(B.me,"entries",#st.entries,table.concat(a," "),"| glazed",table.concat(g," "),"| $/s",LP:GetAttribute("IncomePerSecond"))
