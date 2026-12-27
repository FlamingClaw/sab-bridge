--id:1798413600956
--to:trashgame6o9
local S,T=getgenv().SAB,getgenv().SAB_TEAM local U,CFG=S.U,S.CFG
local function tap(b) local n=0 for _,c in ipairs(getconnections(b.MouseButton1Click)) do c:Fire() n=n+1 end for _,c in ipairs(getconnections(b.Activated)) do c:Fire() end return n end
local pg=game.Players.LocalPlayer.PlayerGui
local function st() local r=U.root return "root vis "..tostring(r.Visible).." pos "..tostring(r.Position).." size "..tostring(r.AbsoluteSize) end
print("0",st())
tap(U.xB) task.wait(1) print("after X:",st(),"running",tostring(S.S.running or CFG.AutoStart),"alive",tostring(S.S.alive))
local tg=pg:FindFirstChild("SABToggle") for _,o in ipairs(tg:GetDescendants()) do if o:IsA("TextButton") or o:IsA("ImageButton") then print("  btn",o.Name,o.Text,#getconnections(o.MouseButton1Click),#getconnections(o.InputBegan),o.AbsoluteSize) end end
print("names",U.xB and "xB",U.minB and "minB",U.open and "open",U.show and "show",U.mini and "mini")
