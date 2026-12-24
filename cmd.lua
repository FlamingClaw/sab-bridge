--id:1798117560881
--to:all
local G=getgenv() local T,S0=G.SAB_TEAM,G.SAB
local LP=game:GetService("Players").LocalPlayer
local P=S0.S.plot local hrp=LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
out("v",T.version,"run",S0.S.running,S0.S.reason,"NS",workspace:FindFirstChild("NightSeats"),"seat",S0.CF.seat() and true,"dist",hrp and math.floor((hrp.Position-P:GetPivot().Position).Magnitude),"dpAgo",os.clock()-(T.dp.lastAt or 0),"fire n",S0.CF.n,"lost",S0.CF.lost,"free",T.role,LP:GetAttribute("WaxStations"),"waxing",LP:GetAttribute("WaxingCount"))
local c={} for _,p in ipairs(game:GetService("Players"):GetPlayers()) do c[#c+1]=p.Name.."("..p.DisplayName..")" end if T.role=="main" then out(table.concat(c,", ")) end
out(table.concat(T.log,"\n"))
local L={} for _,l in ipairs(S0.logAll) do if l:find("OPENED") or l:find("SOLD") or l:find("wax done") or l:find("GLAZED") or l:find("ROLL ") then L[#L+1]=l end end if T.role=="main" then out(table.concat(L,"\n")) end
