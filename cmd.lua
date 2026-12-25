--id:1798204086182
--to:Trashgame6o9o
local X=getgenv().GLX if B.me~="Trashgame6o9o" or not X then return end
for _,k in ipairs({"salted","sugar","chocolate","peanut"}) do X.names[k]=true end
local s={} for k,n in pairs(getgenv().SAB.IX.roll or {}) do if n:find("Salted") or n:find("Chocolate") or n:find("Peanut") then s[#s+1]=k.."="..n end end
print("added",table.concat(s,","),X.phase,tostring(X.on))
