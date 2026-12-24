--id:1798117061798
--to:all
local G=getgenv() local T,SAB=G.SAB_TEAM,G.SAB local LP=game.Players.LocalPlayer local RS=game:GetService("ReplicatedStorage")
local function j(x,d) d=d or 0 if type(x)~="table" then return tostring(x):sub(1,90) end if d>4 then return "{..}" end local o={} for k,v in pairs(x) do o[#o+1]=tostring(k).."="..j(v,d+1) end table.sort(o) return "{"..table.concat(o,",").."}" end
local F=T.fill
print(B.me,"clock",os.date("%H:%M:%S"),"run",SAB.S.running,"busy",tostring(SAB.S.busy),"capHit",tostring(SAB.S.capHit),"mode",tostring(T.mode))
print(" fill",F.best,F.cap,F.entries,"full",tostring(T.full),"glaze",tostring(T.glazeHere),"starter",tostring(T.starter),"free",tostring(LP:GetAttribute("WaxStations")),"waxing",tostring(LP:GetAttribute("WaxingCount")),"held",tostring(LP:GetAttribute("SquishyEquipped")),"pad",tostring(T.padName()))
print(" qs",j(T.qs),"rg",j(T.rg),"hu",j(T.hu),"g",j({gives=T.g.gives,buys=T.g.buys,pulls=T.g.pulls,msg=T.g.msg}),"ask",T.ask.made,T.ask.answered,T.ask.msg,"dp",T.dp.pulls,T.dp.asked,"uns",T.unstick.pulls,"passAuto",tostring(T.pet.auto),T.pet.msg,"trades",T.pet.trades,"fails",j(T.tr.fails or {}))
print(" cfg Quests",tostring(SAB.CFG.Quests),"Campfire",tostring(SAB.CFG.Campfire),"Best",tostring(SAB.CFG.Best),"NoWax",tostring(SAB.CFG.NoWax),"WaxOk",j(SAB.CFG.WaxOk),"Targets",j(SAB.CFG.Targets),"idxneed",j(SAB.IX.need),"QX",SAB.QX.msg,SAB.QX.pullLeft)
print(" clan left",j(T.clan.left),"texts",table.concat(T.clan.texts,"; "),"resetsAt",T.clan.resetsAt-os.time())
print(" lim",j(T.lim),"adv",T.adv.msg,"elf",j(T.elf),"wrap",T.wrap.msg,"sold",j(T.sold),"purge",j(T.purge),"tops",j(T.tops))
print(" passes TG",j({live=T.pass.live,open=T.pass.open,need=T.pass.need,rank=T.pass.rank,pts=T.pass.points}),"TGReady",tostring(LP:GetAttribute("ThanksgivingReady")),"XReady",tostring(LP:GetAttribute("ChristmasPassReady")))
local ok,c=pcall(function() return RS.Remotes.ChristmasPassAction:InvokeServer("state") end)
if type(c)=="table" then print(" XPASS rank",tostring(c.rank),"pts",tostring(c.points),"live",tostring(c.live),"claimed",j(c.claimed),"quests",j(c.quests),"bonus",tostring(c.bonusReady)) end
task.wait(1.5)
local ok,a,e=pcall(function() return RS.Remotes.ElfJobsAction:InvokeServer("state") end)
print(" ELF",tostring(a),j(e))
task.wait(1.5)
local ok,v=pcall(function() return RS.Remotes.ClanRequest:InvokeServer("state") end)
local d=type(v)=="table" and v.data
if d then print(" TASKS",j(d.tasks)) print(" ASKS",j(d.asks)) end
for i=1,#T.log do print("  ",T.log[i]:sub(1,190)) end
