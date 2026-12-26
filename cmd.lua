--id:1798276896964
--to:o_oFlame3
local RS=game.ReplicatedStorage local m={} for _,c in ipairs(RS.Modules:GetChildren()) do if c:IsA("ModuleScript") then m[#m+1]=c.Name end end table.sort(m)
local SI=require(RS.Modules.SquishyInfo) local n,r=0,{} for k,v in pairs(SI) do if type(v)=="table" and v.rarity then n=n+1 r[v.rarity]=(r[v.rarity] or 0)+1 end end local o={} for k,q in pairs(r) do o[#o+1]=k.."="..q end table.sort(o)
print(B.me,"butters",n,table.concat(o," ")) print("MODS",table.concat(m,","))
local ok,u=pcall(require,RS.Modules.UpdateLog) if ok then local function d(t,l) if type(t)~="table" then return tostring(t):sub(1,80) end if l>2 then return "{}" end local q={} for k,v in pairs(t) do if #q<6 then q[#q+1]=tostring(k).."="..d(v,l+1) end end return "{"..table.concat(q,",").."}" end print("UL",d(u,0):sub(1,900)) end
local T=getgenv().SAB_TEAM for _,l in ipairs(getgenv().SAB.S.log or {}) do local x=tostring(l) if x:lower():find("robux") then print(x) end end
print("wrap",T.savedCount(),"panel",tostring(game.Players.LocalPlayer.PlayerGui.MainGui.ClansGui.Visible))
