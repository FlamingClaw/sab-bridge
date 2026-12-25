--id:1798204644255
--to:PINKYSAYSG
if B.me~="PINKYSAYSG" then return end
local G=getgenv() local RunS=game:GetService("RunService") local St=game:GetService("Stats") local Tg=Enum.DeveloperMemoryTag
local S={snd={},img={},log={}} G.MEMDROP=S
local function tags() local o={} for _,k in ipairs({"Sounds","GraphicsTexture","GraphicsTextureCharacter","Gui","BaseParts","Instances","LuaHeap"}) do o[#o+1]=k.."="..math.floor(St:GetMemoryUsageMbForTag(Tg[k])) end return table.concat(o," ").." total="..math.floor(St:GetTotalMemoryUsageMb()) end
S.tags=tags
task.spawn(function() S.log[#S.log+1]="before "..tags() task.wait(8) S.log[#S.log+1]="before "..tags()
 local t=os.clock() local function walk(root,fn) local st={root} while #st>0 do local x=st[#st] st[#st]=nil for _,c in ipairs(x:GetChildren()) do fn(c) st[#st+1]=c end if os.clock()-t>0.003 then RunS.Heartbeat:Wait() t=os.clock() end end end
 local function snd(c) if c:IsA("Sound") and c.SoundId~="" then S.snd[c]=c.SoundId c:Stop() c.SoundId="" end end
 for _,r in ipairs({workspace,game:GetService("SoundService"),game:GetService("ReplicatedStorage"),game.Players.LocalPlayer.PlayerGui}) do walk(r,snd) end
 local n=0 for _ in pairs(S.snd) do n=n+1 end S.log[#S.log+1]="sounds cleared "..n task.wait(15) S.log[#S.log+1]="after sounds "..tags()
 local mine=G.SAB.PF.MINE for _,g in ipairs(game.Players.LocalPlayer.PlayerGui:GetChildren()) do if not mine[g.Name] then walk(g,function(c) if (c:IsA("ImageLabel") or c:IsA("ImageButton")) and c.Image~="" then S.img[c]=c.Image c.Image="" end end) end end
 n=0 for _ in pairs(S.img) do n=n+1 end S.log[#S.log+1]="images cleared "..n task.wait(20) S.log[#S.log+1]="after images "..tags() S.done=true end)
