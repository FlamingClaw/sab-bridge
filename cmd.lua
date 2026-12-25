--id:1798230804263
--to:FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o,o_oFlame3
local G=getgenv() local LP=game.Players.LocalPlayer
local v=game:GetService("ReplicatedStorage").Remotes.EditStack:InvokeServer("State",nil) local st=v.state
local by,gl,tot={},0,0 for _,e in ipairs(st.stored or {}) do local c=tonumber(e.count) or 1 tot=tot+c local n=e.name:gsub("Butter$","") by[n]=(by[n] or 0)+c if e.glaze and e.glaze~="" then gl=gl+c end end
local o={} for k,n in pairs(by) do o[#o+1]={k,n} end table.sort(o,function(a,b) return a[2]>b[2] end) local s={} for i=1,math.min(8,#o) do s[i]=o[i][1].."="..o[i][2] end
local k={} for a,b in pairs(st) do if type(b)~="table" then k[#k+1]=a.."="..tostring(b) end end table.sort(k)
local gz={} for _,e in ipairs(st.entries) do if e.name:find("FrostedAnimal") then local g=(e.glaze and e.glaze~="") and e.glaze or "plain" gz[g]=gz[g] or {0,0} gz[g][1]=gz[g][1]+1 gz[g][2]=tonumber(e.income or e.perSecond or 0) or 0 end end
local z={} for a,b in pairs(gz) do z[#z+1]=a..":"..b[1].."@"..("%.3g"):format(b[2]) end
print(B.me,"stored",tot,"glazed",gl,table.concat(s," "),"|",table.concat(k," "),"|",table.concat(z," ")) 
local f={} for a,b in pairs(st.entries[1]) do f[#f+1]=a.."="..tostring(b) end print("  fields",table.concat(f," "))
