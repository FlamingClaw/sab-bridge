--id:1798894904758
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local LP=game.Players.LocalPlayer local HS=game:GetService("HttpService") getgenv().WHO=nil
local pd=HS:JSONDecode(LP:GetAttribute("PetsData")) local c={} for _,x in ipairs(pd.pets or {}) do local k=(x.variant or "").." "..x.name c[k]=(c[k] or 0)+1 end
local T=getgenv().SAB_TEAM print(B.me,"Huge Goat",c["Huge Goat"] or 0,"Huge Triceratops",c["Huge Triceratops"] or 0,"Huge PolarBear",c["Huge PolarBear"] or 0,"pets",#pd.pets,"placed",T.dw.placed,"helps",T.dw.helped,"live",T.dw.live,"/",T.dw.n)
if T.role=="main" then local f=T.fill print("glazed",tostring(f.glazed),tostring(f.glz)) local v=game.ReplicatedStorage.Remotes.ClanRequest:InvokeServer("state") local b=v.data.bank local o={} for k,x in pairs(b) do if k~="log" then o[#o+1]=k.."="..(type(x)=="table" and HS:JSONEncode(x) or tostring(x)):sub(1,160) end end print("bank",table.concat(o," | ")) print("lvl",tostring(v.data.xp),tostring(v.data.clan and v.data.clan.level)) end
