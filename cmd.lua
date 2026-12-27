--id:1798413617264
--to:trashgame6o9
local S,T=getgenv().SAB,getgenv().SAB_TEAM local U,CFG=S.U,S.CFG
local function tap(b) local n=0 for _,c in ipairs(getconnections(b.MouseButton1Click)) do c:Fire() n=n+1 end return n end
local pg=game.Players.LocalPlayer.PlayerGui
local function st() local r=U.root return "root "..tostring(r.Visible).." "..tostring(r.Position).." "..tostring(r.AbsoluteSize).." mini "..tostring(U.mini.Visible) end
for _,o in ipairs(pg.SABToggle:GetDescendants()) do if o:IsA("TextButton") and o.AbsoluteSize.X==52 then tap(o) end end task.wait(1) print("floating button:",st())
tap(U.minB) task.wait(2) print("minus:",st()) for _,o in ipairs(U.mini:GetDescendants()) do if o:IsA("TextLabel") and o.Text~="" then print("   mini:",o.Text) end end
U.miniOpen=U.miniOpen for _,o in ipairs(U.mini:GetDescendants()) do if o:IsA("TextButton") and o~=U.miniB then tap(o) break end end task.wait(1) print("open again:",st())
tap(U.tabSet) task.wait(1)
local f0=CFG.FpsCap local g0=S.S.ghost print("fps",CFG.FpsCap,"locks",U.pfFps and tostring(U.locks[U.pfFps]))
if U.rejT then local v=CFG.Rejoin tap(U.rejT) task.wait(.5) print("locked Rejoin tap:",tostring(v),"->",tostring(CFG.Rejoin)) end
local v=CFG.Calm tap(U.pfCalm) task.wait(.5) print("No animations tap:",U.pfCalm.Text) tap(U.pfCalm) task.wait(.5) print("back:",U.pfCalm.Text)
S.S.winSize="Large" task.wait(3) print("Large:",st(),"canvas",U.set.AbsoluteCanvasSize,U.set.AbsoluteSize)
S.S.winSize="Compact" task.wait(3) print("Compact:",st())
S.S.winSize="Normal" task.wait(3) print("Normal:",st()) tap(U.tabFarm)
print("uiErrs",S.S.uiErrs) for _,l in ipairs(S.S.logAll or {}) do l=tostring(type(l)=="table" and (l.text or l[2] or l[1]) or l) if l:find("ERR") then print("  ",l:sub(1,250)) end end
