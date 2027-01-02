--id:1798926056248
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local S,T,LP=getgenv().SAB,getgenv().SAB_TEAM,game.Players.LocalPlayer
local RS=game:GetService("ReplicatedStorage")
-- passive roll counter: ends by itself after 9 min
local R={t0=os.clock(),n=0,cnt={},hit={}} getgenv().SP_ROLLS=R
local con=RS.Remotes.SquishyRollAnimation.OnClientEvent:Connect(function(nm) R.n=R.n+1 nm=tostring(nm) R.cnt[nm]=(R.cnt[nm] or 0)+1 if nm:find("Banana") or nm:find("Pancake") or nm:find("Cheese") or nm:find("CherryPie") then R.hit[#R.hit+1]=math.floor(os.clock()-R.t0)..nm:sub(1,3) end end)
task.delay(540,function() con:Disconnect() R.done=os.clock() end)
local GP=require(RS.Modules.GamepassPerks)
local function dur(n) local ok,v=pcall(GP.getWaxDuration,LP,n) return ok and v or "?" end
print(B.me,os.date("%H:%M:%S"),"wax Banana",dur("BananaSplitButter"),"Legendary",dur("CookieButter"),"FireN",dur("FireNoodlesButter"))
local SI=require(RS.Modules.SquishyInfo) print("  base leg",SI.CookieButter.waxDuration,"price",SI.CookieButter.price)
local L={} for _,p in ipairs(T.petsWorn and T.petsWorn() or {}) do L[#L+1]=tostring(p) end
local pd=S.PX.data() or {} local k={} for a,b in pairs(pd) do k[#k+1]=a..":"..type(b) end table.sort(k) print("  PX",table.concat(k," "):sub(1,300))
local eq=pd.equipped or pd.worn or pd.slots if type(eq)=="table" then local q={} for a,b in pairs(eq) do local id=type(b)=="table" and (b.kind or b.name or b.id) or b for _,p in ipairs(pd.pets or {}) do if p.id==b or p.uid==b then id=tostring(p.kind or p.name or p.pet)..(p.huge and "H" or "")..tostring(p.size or "") end end q[#q+1]=tostring(id) end print("  EQ",table.concat(q,", "):sub(1,300)) end
print("  money",LP:GetAttribute("MoneyText") or "",LP.leaderstats and LP.leaderstats:GetChildren()[1] and tostring(LP.leaderstats:GetChildren()[1].Value) or "","price mult",tostring(LP:GetAttribute("PetPriceMult")))
