--id:1798246744627
--to:FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local v=game:GetService("ReplicatedStorage").Remotes.EditStack:InvokeServer("State",nil).state local by={} for _,e in ipairs(v.entries) do if not e.name:find("FrostedAnimal") then by[#by+1]=e.name:gsub("Butter$","")..(e.glaze and e.glaze~="" and "("..e.glaze..")" or "") end end local T=getgenv().SAB_TEAM print(B.me,"v"..T.version,"in stack",#v.entries,"/",v.capacity,"empty",v.capacity-#v.entries,"lesser:",table.concat(by," "),"| rare",tostring(T.clan.left.rare),"stack",tostring(T.clan.left.stack))
