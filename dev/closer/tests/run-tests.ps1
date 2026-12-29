# Tests of "CHURN closer.cmd": the pure rules, the file handling and a simulated farm with a fake process provider.
param([string]$File = (Join-Path (Split-Path $PSScriptRoot) 'CHURN closer.cmd'))
$env:CHURN_CLOSER_TEST = '1'
. ([ScriptBlock]::Create([IO.File]::ReadAllText($File)))
Set-StrictMode -Off
$script:N = 0; $script:FailCount = 0
function T($name, $cond) { $script:N++; if (-not $cond) { $script:FailCount++; Write-Host "FAIL $name" -ForegroundColor Red } }
function Eq($name, $got, $want) { T "$name (got '$got', want '$want')" ("$got" -ceq "$want") }
$t0 = [double]1766966400

# ---- parsing
$h = ConvertFrom-KeyValue "pid=12`r`nacct = Foo=Bar `nbad line`n"
Eq 'kv pid' $h.pid '12'; Eq 'kv value with =' $h.acct 'Foo=Bar'
Eq 'number' (ConvertTo-Number '12.0') 12; Eq 'not a number' (ConvertTo-Number '12x') -1; Eq 'empty number' (ConvertTo-Number $null) -1
foreach ($bad in '', "pid=5", "pid=5`nacct=a`nt=17669", "pid=5`nacct=a`nt=$t0", "pid=5`nt=$t0`nstate=o", "pid=6`nt=$t0`nstate=ok", $null, "`0`0`0") { T "alive rejects '$bad'" ($null -eq (ConvertTo-AliveRecord 5 $bad)) }
$r = ConvertTo-AliveRecord 5 "pid=5`nacct=me`nt=$t0`nstate=ok"; Eq 'alive ok' "$($r.State) $($r.Acct) $($r.T)" "ok me $t0"
T 'armed' (Test-Armed 'on=1 gb=8'); T 'armed lines' (Test-Armed "on=1`ngb=8"); T 'not armed' (-not (Test-Armed 'on=0 gb=8')); T 'not armed empty' (-not (Test-Armed $null)); T 'not armed 10' (-not (Test-Armed 'on=10'))
T 'closing none' (-not (Test-ClosingDown $false $null $t0)); T 'closing 1199' (Test-ClosingDown $true "t=$($t0-1199) by=x" $t0)
T 'closing 1200' (-not (Test-ClosingDown $true "t=$($t0-1200) by=x" $t0)); T 'closing unreadable' (Test-ClosingDown $true $null $t0); T 'closing half' (Test-ClosingDown $true 't=17669' $t0)

# ---- rule 1
function Req($id = 5, $age = 5, $fileAge = 5, $filePid = 5) { ConvertTo-CloseRequest $filePid "pid=$id`nacct=a`nt=$($t0-$age)`nwhy=memory" $fileAge }
function Proc($id = 5, $age = 1000, $name = 'RobloxPlayerBeta', $udp = 0, $ours = 'yes') { [pscustomobject]@{ Pid = [long]$id; Name = $name; Start = $(if ($age -lt 0) { -1 } else { $t0 - $age }); Udp = $udp; Tcp = 0; Ours = $ours; Window = $true; PrivateMB = 1; WorkingMB = 1 } }
function Rule1($q, $p) { (Get-CloseDecision $q $p $t0).Action }
Eq 'close' (Rule1 (Req) (Proc)) 'close'; Eq 'why kept' (Get-CloseDecision (Req) (Proc) $t0).Reason 'memory'
Eq 'age 20' (Rule1 (Req -age 20) (Proc)) 'close'; Eq 'age 20 in 0.9 s more' (Get-CloseDecision (Req -age 20) (Proc) ($t0 + 0.9)).Action 'close'; Eq 'age 21' (Rule1 (Req -age 21) (Proc)) 'drop'
Eq 'future' (Rule1 (Req -age -11) (Proc)) 'drop'; Eq 'gone' (Rule1 (Req) $null) 'drop'; Eq 'other name' (Rule1 (Req) (Proc -name 'chrome')) 'drop'
Eq 'similar name' (Rule1 (Req) (Proc -name 'RobloxPlayerBeta2')) 'drop'
Eq 'pid reused' (Rule1 (Req -age 5) (Proc -age 4)) 'drop'; Eq 'same second' (Rule1 (Req -age 5) (Proc -age 5)) 'drop'; Eq 'just before' (Rule1 (Req -age 5) (Proc -age 5.5)) 'close'
Eq 'no start time' (Rule1 (Req) (Proc -age -1)) 'drop'; Eq 'pid mismatch' (Rule1 (Req -id 6) (Proc)) 'drop'
Eq 'half young' (Rule1 (ConvertTo-CloseRequest 5 "pid=5`nacct=a`nt=176" 9) (Proc)) 'wait'; Eq 'half old' (Rule1 (ConvertTo-CloseRequest 5 "pid=5" 10) (Proc)) 'drop'; Eq 'empty old' (Rule1 (ConvertTo-CloseRequest 5 $null 11) (Proc)) 'drop'

# ---- alive
function Al($id, $age, $state = 'ok', $acct = "a$id") { [pscustomobject]@{ Pid = [long]$id; T = $t0 - $age; State = $state; Acct = $acct } }
function Map($list) { $m = @{}; foreach ($x in @($list)) { $m[[long]$x.Pid] = $x }; $m }
$Six = 1..6 | ForEach-Object { Proc $_ }
Eq 'live 3' (Get-LiveCount $Six (Map @((Al 1 5), (Al 2 89), (Al 3 90), (Al 4 5 'cut'), (Al 5 5 'off'), (Al 6 5 'ok' 'a1b'))) $t0) 3
Eq 'live same account' (Get-LiveCount $Six (Map @((Al 1 5 'ok' 'x'), (Al 2 5 'ok' 'x'))) $t0) 1
Eq 'live pid gone' (Get-LiveCount $Six (Map @((Al 9 5))) $t0) 0
Eq 'live older than process' (Get-LiveCount @(Proc 1 -age 4) (Map @((Al 1 5))) $t0) 0
Eq 'live same second as process' (Get-LiveCount @(Proc 1 -age 5) (Map @((Al 1 5))) $t0) 0
Eq 'live without start time' (Get-LiveCount @(Proc 1 -age -1) (Map @((Al 1 5))) $t0) 0
Eq 'live future' (Get-LiveCount @(Proc 1) (Map @((Al 1 -100))) $t0) 0
Eq 'live none' (Get-LiveCount @() @{} $t0) 0

# ---- rule 2: base = windows 1-5 fine, window 6 stuck without an alive file for longer than the confirm time
function In2($change = @{}) {
  $i = @{ Now = $t0; Armed = $true; ClosingDown = $false; Foreground = 0; Processes = @(@(1..5 | ForEach-Object { Proc $_ -udp 2 }) + (Proc 6)); Alive = (Map @(1..5 | ForEach-Object { Al $_ 5 }))
    BadAlive = @{}; StuckSince = @{ [long]6 = $t0 - 60 }; History = @(); PauseUntil = 0; WaitUntil = 0; NobodySince = 0; NobodyNext = 0; Proof = '' }
  foreach ($k in $change.Keys) { $i[$k] = $change[$k] }
  $i
}
function R2($change = @{}) { Get-StuckDecision (In2 $change) }
function With6($p, $al) { $c = @{ Processes = @(@(1..5 | ForEach-Object { Proc $_ -udp 2 }) + $p) }; if ($al) { $c.Alive = Map @(@(1..5 | ForEach-Object { Al $_ 5 }) + $al) }; $c }
Eq 'stuck' (R2).Close 6
Eq 'not armed' (R2 @{ Armed = $false }).Close ''; Eq 'closing down' (R2 @{ ClosingDown = $true }).Close ''
Eq 'waiting' (R2 @{ WaitUntil = $t0 + 1 }).Close ''; Eq 'waiting forgets timers' (R2 @{ WaitUntil = $t0 + 1 }).StuckSince.Count 0; Eq 'wait over' (R2 @{ WaitUntil = $t0 }).Close 6
Eq 'first seen' (R2 @{ StuckSince = @{} }).Close ''; Eq 'timer starts' (R2 @{ StuckSince = @{} }).StuckSince[[long]6] $t0; Eq 'confirm 59' (R2 @{ StuckSince = @{ [long]6 = $t0 - 59 } }).Close ''
Eq 'timer from the future' (R2 @{ StuckSince = @{ [long]6 = $t0 + 500 } }).StuckSince[[long]6] $t0
Eq 'in front' (R2 @{ Foreground = 6 }).Close ''; Eq 'other in front' (R2 @{ Foreground = 1 }).Close 6; Eq 'unreadable alive file' (R2 @{ BadAlive = @{ [long]6 = 1 } }).Close ''
Eq 'age 240' (R2 (With6 (Proc 6 -age 240))).Close ''; Eq 'age 241' (R2 (With6 (Proc 6 -age 241))).Close 6; Eq 'no start' (R2 (With6 (Proc 6 -age -1))).Close ''
Eq 'has connection, no file' (R2 (With6 (Proc 6 -udp 1))).Close ''; Eq 'connection unknown' (R2 (With6 (Proc 6 -udp -1))).Close ''
Eq 'ours no' (R2 (With6 (Proc 6 -ours 'no'))).Close ''; Eq 'ours ?' (R2 (With6 (Proc 6 -ours '?'))).Close ''
Eq 'silent 89' (R2 (With6 (Proc 6) (Al 6 89 'cut'))).Close ''; Eq 'silent 90' (R2 (With6 (Proc 6) (Al 6 90 'cut'))).Close 6; Eq 'ok silent 90' (R2 (With6 (Proc 6) (Al 6 90))).Close 6
Eq 'off' (R2 (With6 (Proc 6) (Al 6 900 'off'))).Close ''; Eq 'old off of an earlier process' (R2 (With6 (Proc 6 -age 800) (Al 6 900 'off'))).Close 6
Eq 'frozen 600' (R2 (With6 (Proc 6 -udp 1) (Al 6 600))).Close ''; Eq 'frozen 601' (R2 (With6 (Proc 6 -udp 1) (Al 6 601))).Close 6
Eq 'frozen but cut' (R2 (With6 (Proc 6 -udp 1) (Al 6 900 'cut'))).Close ''; Eq 'frozen but off' (R2 (With6 (Proc 6 -udp 1) (Al 6 900 'off'))).Close ''
Eq 'frozen record of an earlier process' (R2 (With6 (Proc 6 -udp 1 -age 800) (Al 6 900))).Close ''
Eq 'six alive' (R2 (@{ Processes = @(@(1..6 | ForEach-Object { Proc $_ -udp 2 }) + (Proc 7)); Alive = (Map @(1..6 | ForEach-Object { Al $_ 5 })); StuckSince = @{ [long]7 = $t0 - 90 } })).Blocked 'all accounts alive'
Eq 'living clients show no connection' (R2 @{ Processes = @(1..6 | ForEach-Object { Proc $_ -udp 0 }) }).Blocked 'connections unknown'
Eq 'proof no is kept' (R2 @{ Processes = @(1..6 | ForEach-Object { Proc $_ -udp 0 }) }).Proof 'no'
Eq '2 in 15 min' (R2 @{ History = @(($t0 - 10), ($t0 - 20)) }).Close 6; Eq '3 in 15 min' (R2 @{ History = @(($t0 - 10), ($t0 - 20), ($t0 - 899)) }).Close ''; Eq '3rd is 15 min ago' (R2 @{ History = @(($t0 - 10), ($t0 - 20), ($t0 - 900)) }).Close 6
$five = @(1000, 1500, 2000, 2500, 3000 | ForEach-Object { $t0 - $_ }); Eq '5 an hour' (R2 @{ History = $five }).Close 6; Eq '6 an hour' (R2 @{ History = @($five + ($t0 - 3599)) }).Close ''; Eq '6th is an hour ago' (R2 @{ History = @($five + ($t0 - 3600)) }).Close 6
Eq 'limit keeps the timer' (R2 @{ History = @(($t0 - 10), ($t0 - 20), ($t0 - 30)) }).StuckSince.Count 1
Eq 'paused' (R2 @{ PauseUntil = $t0 + 1 }).Close ''; Eq 'pause over' (R2 @{ PauseUntil = $t0 }).Close 6
$two = @{ Processes = @(@(1..4 | ForEach-Object { Proc $_ -udp 2 }) + (Proc 5) + (Proc 6)); Alive = (Map @(1..4 | ForEach-Object { Al $_ 5 })); StuckSince = @{ [long]6 = $t0 - 100; [long]5 = $t0 - 70 } }
Eq 'one at a time, longest first' (R2 $two).Close 6; $two.Foreground = 6; Eq 'then the other' (R2 $two).Close 5

# ---- rule 2 with nobody alive
function No($change = @{}) { $c = @{ Processes = @(1..6 | ForEach-Object { Proc $_ }); Alive = @{}; StuckSince = @{ [long]3 = $t0 - 200; [long]4 = $t0 - 100 }; NobodySince = $t0 - 900 }; foreach ($k in $change.Keys) { $c[$k] = $change[$k] }; R2 $c }
Eq 'nobody 15 min' (No).Close 3; T 'nobody flag' (No).Nobody; Eq 'nobody 899' (No @{ NobodySince = $t0 - 899 }).Close ''; Eq 'nobody starts' (No @{ NobodySince = 0 }).NobodySince $t0
Eq 'nobody next' (No @{ NobodyNext = $t0 + 1 }).Close ''; Eq 'nobody next over' (No @{ NobodyNext = $t0 }).Close 3
Eq 'nobody, not armed' (No @{ Armed = $false }).Close ''; Eq 'nobody, closing' (No @{ ClosingDown = $true }).Close ''; Eq 'nobody, paused' (No @{ PauseUntil = $t0 + 9 }).Close ''
Eq 'nobody, unknown connections' (No @{ Processes = @(1..6 | ForEach-Object { Proc $_ -udp -1 }) }).Close ''; Eq 'nobody, list known to be useless' (No @{ Proof = 'no' }).Close ''
Eq 'nobody, not ours' (No @{ Processes = @(1..6 | ForEach-Object { Proc $_ -ours '?' }) }).Close ''; Eq 'nobody, not ours: not counting' (No @{ Processes = @(Proc 1 -ours 'no') }).NobodySince 0
Eq 'nobody, games run but the farm is silent' (No @{ Processes = @(1..6 | ForEach-Object { Proc $_ -udp 2 }); Alive = (Map @(1..6 | ForEach-Object { Al $_ 950 })) }).Close ''
Eq 'nobody, all cut but writing' (No @{ Alive = (Map @(1..6 | ForEach-Object { Al $_ 5 'cut' })) }).Close ''
Eq 'somebody alive ends the count' (R2 @{ NobodySince = $t0 - 5000 }).NobodySince 0

# ---- did they come back?
function Pend($age, $target) { [pscustomobject]@{ T = $t0 - $age; Target = $target } }
$r = Get-ReopenResult @(Pend 100 6) 0 5 $t0; Eq 'pending' "$($r.Pending.Count) $($r.Fails)" '1 0'
$r = Get-ReopenResult @(Pend 100 6) 1 6 $t0; Eq 'came back' "$($r.Pending.Count) $($r.Fails)" '0 0'
$r = Get-ReopenResult @(Pend 300 6) 0 5 $t0; Eq 'one miss' "$($r.Pending.Count) $($r.Fails) $($r.Pause)" '0 1 False'
$r = Get-ReopenResult @(Pend 300 6) 1 5 $t0; Eq 'two misses' "$($r.Fails) $($r.Pause)" '0 True'
$r = Get-ReopenResult @((Pend 300 5), (Pend 280 6)) 0 4 $t0; Eq 'later target falls' "$($r.Pending[0].Target)" '5'
$r = Get-ReopenResult @() 1 4 $t0; Eq 'nothing pending' "$($r.Pending.Count) $($r.Fails)" '0 1'
Eq 'target 1' (Get-NextTarget @() 4) 5; Eq 'target 2' (Get-NextTarget @(Pend 1 5) 4) 6

# ---- who started it
function Node($ppid, $name, $age) { [pscustomobject]@{ Ppid = [long]$ppid; Name = $name; Start = $t0 - $age; Folder = '' } }
function Org($tree, $real = @{}, $age = 100) { $o = Get-Origin (Proc 50 -age $age) $tree $real; "$($o.Chain) $($o.Parent) $($o.Grand)" }
$me = Node 40 'RobloxPlayerBeta.exe' 100
Eq 'parent Real' (Org @{ [long]50 = $me; [long]40 = (Node 1 'Real.exe' 500) }) 'yes Real.exe -'
Eq 'grandparent Real' (Org @{ [long]50 = $me; [long]40 = (Node 30 'RobloxPlayerLauncher.exe' 110); [long]30 = (Node 1 'Real.exe' 500) }) 'yes RobloxPlayerLauncher.exe Real.exe'
Eq 'explorer' (Org @{ [long]50 = $me; [long]40 = (Node 1 'explorer.exe' 500) }) 'no explorer.exe gone'
Eq 'browser' (Org @{ [long]50 = $me; [long]40 = (Node 30 'chrome.exe' 300); [long]30 = (Node 1 'explorer.exe' 500) }) 'no chrome.exe explorer.exe'
Eq 'launcher whose parent is gone' (Org @{ [long]50 = $me; [long]40 = (Node 1 'RobloxPlayerLauncher.exe' 110) }) '? RobloxPlayerLauncher.exe gone'
Eq 'parent gone' (Org @{ [long]50 = $me }) '? gone unknown'
$seen = @{ [long]40 = [pscustomobject]@{ Start = $t0 - 900; Last = $t0 - 90 } }
Eq 'parent was Real' (Org @{ [long]50 = $me } $seen) 'yes Real.exe -'
Eq 'Real ended long before' (Org @{ [long]50 = $me } @{ [long]40 = [pscustomobject]@{ Start = $t0 - 900; Last = $t0 - 200 } }) '? gone unknown'
Eq 'number reused by a newer program' (Org @{ [long]50 = $me; [long]40 = (Node 1 'Real.exe' 20) }) '? gone unknown'
Eq 'reused, but was Real' (Org @{ [long]50 = $me; [long]40 = (Node 1 'notepad.exe' 20) } $seen) 'yes Real.exe -'
Eq 'not in the list' (Org @{}) '? unknown unknown'; Eq 'other start' (Org @{ [long]50 = (Node 40 'x' 50) }) '? unknown unknown'
$f = @{ 'v1' = 1 }; function Our($c, $a, $d, $o = @{}) { (Get-Ours $c $a $d $f $o).Ours }
Eq 'ours parent' (Our 'yes' $false '') 'yes'; Eq 'ours no wins' (Our 'no' $true 'v1') 'no'; Eq 'ours alive' (Our '?' $true '') 'yes'; Eq 'ours folder' (Our '?' $false 'v1') 'yes'
Eq 'ours other folder' (Our '?' $false 'v2') '?'; Eq 'ours no folder' (Our '?' $false '') '?'; Eq 'ours shared folder' (Our '?' $false 'v1' @{ 'v1' = 1 }) '?'

# ---- connections
$ns = @('', 'Aktive Verbindungen', '  Proto  Lokale Adresse  Remoteadresse  Status  PID', '  TCP    0.0.0.0:135    0.0.0.0:0    ABH' + [char]0xD6 + 'REN    900',
  '  TCP    192.168.1.5:50000    1.2.3.4:443    HERGESTELLT    77', '  TCP    [::]:135    [::]:0    LISTENING    900', '  UDP    0.0.0.0:55000    *:*    77', '  UDP    127.0.0.1:55001    *:*    77', '  UDP    [::1]:1900    *:*    78', '  UDP    [::]:5353    *:*    79')
$c = Get-NetstatCount $ns; Eq 'netstat' "$($c.Known) $($c.Udp[[long]77]) $($c.Udp[[long]78]) $($c.Udp[[long]79]) $($c.Tcp[[long]77]) $($c.Tcp[[long]900])" 'True 1  1 1 '
Eq 'netstat empty' (Get-NetstatCount @()).Known 'False'
$c = Get-ConnectionCount $true '/nonexistent'; Eq 'neither works' "$($c.Known) $($NetState.UseNetstat)" 'False True'
$fake = Join-Path ([IO.Path]::GetTempPath()) "netstat-$PID.sh"; [IO.File]::WriteAllText($fake, "#!/bin/sh`necho '  UDP    0.0.0.0:55000    *:*    77'`necho oops >&2`n"); & chmod +x $fake
$c = Get-ConnectionCount $true $fake; Eq 'falls back to netstat' "$($c.Source) $($c.Udp[[long]77])" 'netstat 1'
$NetState.UseNetstat = $false
function Get-NetUDPEndpoint { [CmdletBinding()] param() [pscustomobject]@{ LocalAddress = '0.0.0.0'; OwningProcess = [uint32]77 }; [pscustomobject]@{ LocalAddress = '127.0.0.1'; OwningProcess = [uint32]77 } }
function Get-NetTCPConnection { [CmdletBinding()] param($State) throw 'broken' }
$c = Get-ConnectionCount $true $fake; Eq 'cmdlet' "$($c.Source) $($c.Udp[[long]77]) $($c.TcpKnown)" 'cmdlet 1 False'
function Get-NetUDPEndpoint { [CmdletBinding()] param() throw 'broken' }
Eq 'cmdlet throws' (Get-ConnectionCount $false $fake).Source 'netstat'
function Get-NetUDPEndpoint { [CmdletBinding()] param() }
Eq 'cmdlet empty' (Get-ConnectionCount $false $fake).Source 'netstat'
[IO.File]::Delete($fake)

# ---- the end-to-end simulation: a real folder, a fake clock and fake processes
$root = Join-Path ([IO.Path]::GetTempPath()) "closer test's $PID"
function New-World {
  if ([IO.Directory]::Exists($root)) { [IO.Directory]::Delete($root, $true) }
  $script:W = @{ Now = $t0; Procs = @{}; Farm = @{}; Killed = @(); Fore = 0; Known = $true; Next = 100; Relaunch = $true; Queue = @(); Unkillable = $false; NetCalls = 0; TreeCalls = 0 }
  $null = [IO.Directory]::CreateDirectory($root)
  $script:S = New-CloserState $root
  $script:Dir = [IO.Path]::Combine($root, 'SAB', 'closer')
  $script:Api = @{
    Now = { $W.Now }
    Processes = { foreach ($p in @($W.Procs.Values)) { $q = $p.PSObject.Copy(); $q.Udp = -1; $q.Tcp = -1; $q.Ours = '?'; $q } }
    Real = { [pscustomobject]@{ Pid = [long]40; Start = $t0 - 9000 } }
    Process = { param($id) $W.Procs[[long]$id] }
    Kill = { param($id, $start) if ($W.Unkillable) { return 'Access is denied' }; $W.Killed += [long]$id; $W.Procs.Remove([long]$id); $a = $W.Farm[[long]$id]; $W.Farm.Remove([long]$id); if ($W.Relaunch) { $W.Queue += @{ At = $W.Now + 10; Acct = $a.Acct } }; return '' }
    Connections = { param($tcp) $W.NetCalls++; $u = @{}; foreach ($p in $W.Procs.Values) { if ($p.Udp) { $u[$p.Pid] = $p.Udp } }; [pscustomobject]@{ Known = $W.Known; Udp = $u; Tcp = @{}; TcpKnown = $tcp } }
    Foreground = { $W.Fore }
    Tree = { $W.TreeCalls++; $t = @{ [long]40 = (Node 1 'Real.exe' 9000); [long]41 = (Node 1 'explorer.exe' 9500) }; foreach ($p in $W.Procs.Values) { $t[$p.Pid] = [pscustomobject]@{ Ppid = $p.Ppid; Name = 'RobloxPlayerBeta.exe'; Start = $p.Start; Folder = 'v1' } }; $t }
  }
}
# mode: ok (plays and writes) | hang (Join Error) | cut | silent (connected, writes nothing more) | off
function Add-Window($acct, $mode = 'ok', $ppid = 40) {
  $W.Next++; $id = [long]$W.Next
  $W.Procs[$id] = [pscustomobject]@{ Pid = $id; Ppid = [long]$ppid; Name = 'RobloxPlayerBeta'; Start = $W.Now - 0.5; Udp = $(if (@('ok', 'silent') -contains $mode) { 2 } else { 0 }); Tcp = 0; Ours = '?'; Window = $true; PrivateMB = 2000; WorkingMB = 900 }
  $W.Farm[$id] = @{ Acct = $acct; Mode = $mode; Wrote = 0 }
  $id
}
function Alive-File($id, $acct, $state) { [IO.File]::WriteAllText([IO.Path]::Combine($Dir, "alive_$id.txt"), "pid=$id`nacct=$acct`nt=$([long][Math]::Floor($W.Now))`nstate=$state`n") }
function Run($seconds) {
  $end = $W.Now + $seconds
  while ($W.Now -lt $end) {
    foreach ($q in @($W.Queue | Where-Object { $_.At -le $W.Now })) { $null = Add-Window $q.Acct $(if ($W.RelaunchMode) { $W.RelaunchMode } else { 'ok' }) }
    $W.Queue = @($W.Queue | Where-Object { $_.At -gt $W.Now })
    if ([IO.Directory]::Exists($Dir)) { foreach ($id in @($W.Farm.Keys)) { $a = $W.Farm[$id]; if (@('ok', 'cut') -contains $a.Mode -and $W.Now - $a.Wrote -ge 10 -and $W.Now - $W.Procs[$id].Start -gt 30) { $a.Wrote = $W.Now; Alive-File $id $a.Acct $a.Mode } } }
    Invoke-CloserRound $S $Api 6>$null
    $W.Now += 2.5
  }
}
function Arm { $null = [IO.Directory]::CreateDirectory($Dir); [IO.File]::WriteAllText([IO.Path]::Combine($root, 'SAB', 'team_reopen.txt'), 'on=1 gb=8') }
function Ask($id, $text) { [IO.File]::WriteAllText([IO.Path]::Combine($Dir, "close_$id.txt"), $text) }
function LogText { Read-SharedText ([IO.Path]::Combine($Dir, 'log.txt')) }

New-World; Arm; $ids = 1..6 | ForEach-Object { Add-Window "acc$_" }
Run 1200
Eq 'quiet farm: nothing closed' $W.Killed.Count 0; Eq 'shown' $S.Shown 6
$h = ConvertFrom-KeyValue (Read-SharedText "$Dir/helper.txt"); T 'helper.txt fresh' ($W.Now - $h.t -le 8); Eq 'helper version' $h.v 1
$look = @((Read-SharedText "$Dir/look.txt").Trim() -split "`n"); Eq 'look lines' $look.Count 6
T "look line: $($look[0])" ($look[0] -match '^pid=\d+ acct=acc\d age=\d+ window=yes udp=2 tcp=0 priv=2000 ws=900 parent=Real\.exe state=ok ours=yes alive_age=\d+$')
T 'connections once a minute' ($W.NetCalls -le 21); Eq 'process tree once' $W.TreeCalls 1; T 'origin logged' ((LogText) -match 'ours=yes by=parent parent=Real.exe')
T 'no temp files left' (@([IO.Directory]::GetFiles($Dir, '*.tmp')).Count -eq 0)

Ask $ids[0] "pid=$($ids[0])`nacct=acc1`nt=$([long][Math]::Floor($W.Now))`nwhy=8.2 GB of memory"; Run 5
Eq 'request obeyed' "$($W.Killed)" "$($ids[0])"; T 'request file gone' (-not [IO.File]::Exists("$Dir/close_$($ids[0]).txt")); T 'request logged' ((LogText) -match 'closed acc1 .*8\.2 GB')
Run 200; Eq 'account is back' $S.Shown 6
Ask $ids[1] "pid=$($ids[1])`nacct=acc2`nt=$([long]($W.Now - 60))`nwhy=x"; Run 5; Eq 'stale request ignored' $W.Killed.Count 1; T 'stale file gone' (-not [IO.File]::Exists("$Dir/close_$($ids[1]).txt")); T 'stale logged' ((LogText) -match 'ignored a request for acc2')
$f = "$Dir/close_$($ids[1]).txt"; Ask $ids[1] "pid=$($ids[1])`nac"; [IO.File]::SetLastWriteTimeUtc($f, $Epoch.AddSeconds($W.Now)); Run 5; T 'half request waits' ([IO.File]::Exists($f))
Ask $ids[1] "pid=$($ids[1])`nacct=acc2`nt=$([long][Math]::Floor($W.Now))`nwhy=x"; Run 5; Eq 'finished request obeyed' $W.Killed.Count 2
Ask 999 'junk'; [IO.File]::SetLastWriteTimeUtc("$Dir/close_999.txt", $Epoch.AddSeconds($W.Now)); Run 15; T 'junk request deleted' (-not [IO.File]::Exists("$Dir/close_999.txt"))

# one window hangs
New-World; Arm; 1..5 | ForEach-Object { $null = Add-Window "acc$_" }; $x = Add-Window 'acc6' 'hang'
Run 290; Eq 'hang: not before 5 min' $W.Killed.Count 0; Run 60; Eq 'hang: closed once' "$($W.Killed)" "$x"; Run 1200; Eq 'hang: solved' "$($W.Killed.Count) $($S.Shown) $($S.Fails)" '1 6 0'
# the same, but it is in front / the users own / switched off / not armed / going offline
New-World; Arm; 1..5 | ForEach-Object { $null = Add-Window "acc$_" }; $x = Add-Window 'acc6' 'hang'; $W.Fore = $x; Run 900; Eq 'in front: left alone' $W.Killed.Count 0
New-World; Arm; 1..5 | ForEach-Object { $null = Add-Window "acc$_" }; $x = Add-Window 'mine' 'hang' 41; Run 900; Eq 'own Roblox: left alone' $W.Killed.Count 0; T 'own Roblox in look.txt' ((Read-SharedText "$Dir/look.txt") -match "pid=$x .*parent=explorer.exe .*ours=no")
New-World; Arm; 1..5 | ForEach-Object { $null = Add-Window "acc$_" }; $x = Add-Window 'mine' 'hang' 999; Run 900; Eq 'parent gone, same folder: ours' $W.Killed.Count 1; T 'by folder logged' ((LogText) -match "pid ${x}: ours=yes by=folder parent=gone")
New-World; Arm; 1..5 | ForEach-Object { $null = Add-Window "acc$_" }; $null = Add-Window 'other' 'hang' 41; $x = Add-Window 'mine' 'hang' 999; Run 900; Eq 'parent gone, shared folder: left alone' $W.Killed.Count 0
New-World; Arm; $all = 1..6 | ForEach-Object { Add-Window "acc$_" }; Run 100; $W.Farm[$all[5]].Mode = 'off'; Alive-File $all[5] 'acc6' 'off'; $W.Procs[$all[5]].Udp = 0; Run 4000; Eq 'off: left alone' $W.Killed.Count 0
[IO.File]::WriteAllText("$Dir/alive_$($all[5]).txt", ''); Run 600; Eq 'off file emptied: still remembered' $W.Killed.Count 0
New-World; 1..5 | ForEach-Object { $null = Add-Window "acc$_" }; $null = Add-Window 'acc6' 'hang'; Run 900; Eq 'not armed: left alone' $W.Killed.Count 0
New-World; Arm; 1..5 | ForEach-Object { $null = Add-Window "acc$_" }; $null = Add-Window 'acc6' 'hang'; [IO.File]::WriteAllText("$root/SAB/going_offline.txt", "t=$([long]$t0) by=x"); Run 1190; Eq 'going offline: left alone' $W.Killed.Count 0; Run 120; Eq 'then closed' $W.Killed.Count 1
New-World; Arm; 1..5 | ForEach-Object { $null = Add-Window "acc$_" }; $null = Add-Window 'acc6' 'hang'; $W.Known = $false; Run 1500; Eq 'connections unknown: left alone' $W.Killed.Count 0
# frozen
New-World; Arm; $all = 1..6 | ForEach-Object { Add-Window "acc$_" }; Run 300; $W.Farm[$all[2]].Mode = 'silent'; Run 580; Eq 'frozen: not yet' $W.Killed.Count 0; Run 120; Eq 'frozen: closed' "$($W.Killed)" "$($all[2])"
# Real does not reopen: two tries, then an hour of nothing
New-World; Arm; 1..3 | ForEach-Object { $null = Add-Window "acc$_" }; 4..6 | ForEach-Object { $null = Add-Window "acc$_" 'hang' }; $W.Relaunch = $false
Run 640; $k = $W.Killed.Count; T "no reopening: at most 3 closed ($k)" ($k -le 3); Run 60; T 'pause is said' ((LogText) -match 'in a row did not come back'); 1..3 | ForEach-Object { $null = Add-Window "new$_" 'hang' }; $k = $W.Killed.Count; Run 3400; Eq 'paused for an hour' $W.Killed.Count $k; Run 600; T 'goes on after the hour' ($W.Killed.Count -gt $k)
# reopened windows hang again: limits hold
New-World; Arm; 1..3 | ForEach-Object { $null = Add-Window "acc$_" }; 4..6 | ForEach-Object { $null = Add-Window "acc$_" 'hang' }; $W.RelaunchMode = 'hang'; Run 7200; T "still hanging: few closes in 2 h ($($W.Killed.Count))" ($W.Killed.Count -le 9 -and $W.Killed.Count -ge 2)
# all six stuck
New-World; Arm; 1..6 | ForEach-Object { $null = Add-Window "acc$_" 'hang' }; $W.RelaunchMode = 'hang'
Run 890; Eq 'nobody: not before 15 min' $W.Killed.Count 0; Run 60; Eq 'nobody: one' $W.Killed.Count 1; Run 1700; Eq 'nobody: still one' $W.Killed.Count 1; Run 150; Eq 'nobody: two after 30 min' $W.Killed.Count 2
T 'nobody: no pause' ($S.PauseUntil -eq 0); $W.RelaunchMode = 'ok'; Run 1700; Eq 'nobody: not before its time' $W.Killed.Count 2; Run 2700; Eq 'Roblox is back: all six again' $S.Shown 6; T "in few closes ($($W.Killed.Count))" ($W.Killed.Count -eq 8)
# sleep
New-World; Arm; 1..5 | ForEach-Object { $null = Add-Window "acc$_" }; $x = Add-Window 'acc6' 'hang'; Run 280; $W.Now += 7200; Run 235; Eq 'after sleep: 4 min of nothing' $W.Killed.Count 0; Run 40; Eq 'after sleep: timer starts again' $W.Killed.Count 0; Run 60; Eq 'after sleep: closed' $W.Killed.Count 1; T 'sleep logged' ((LogText) -match 'slept')
New-World; Arm; $null = Add-Window 'a'; Run 60; $W.Now += 27; Run 5; Eq 'gap 29.5: no pause' $S.WaitUntil 0; $W.Now += 29; Run 5; T 'gap 31.5: pause' ($S.WaitUntil -gt 0)
New-World; Arm; $null = Add-Window 'a'; Run 60; $S.PauseUntil = $W.Now + 3000; $S.History = @($W.Now); $W.Now -= 86400; Run 5; T 'clock set back' ($S.PauseUntil -le $W.Now + 3600 -and $S.History[0] -le $W.Now); $h = ConvertFrom-KeyValue (Read-SharedText "$Dir/helper.txt"); T 'helper.txt goes on' ([Math]::Abs($W.Now - $h.t) -lt 8)
# it cannot be ended
New-World; Arm; 1..5 | ForEach-Object { $null = Add-Window "acc$_" }; $x = Add-Window 'acc6' 'hang'; $W.Unkillable = $true; Run 2000; T 'failure logged' ((LogText) -match 'COULD NOT CLOSE .*Access is denied'); T 'no endless tries' ($S.History.Count -le 3)
# pid reuse
New-World; Arm; $all = 1..5 | ForEach-Object { Add-Window "acc$_" }; Run 60; Alive-File 106 'old' 'off'; $W.Now += 20; $x = Add-Window 'acc6' 'hang'; Eq 'same number' $x 106; Run 500; Eq 'old off file does not protect a new window' "$($W.Killed)" "$x"
# dead files, broken folder, errors
New-World; Arm; $null = Add-Window 'a'; Alive-File 555 'gone' 'ok'; Alive-File 556 'gone' 'off'; [IO.File]::WriteAllText("$Dir/alive_557.txt", ''); [IO.File]::SetLastWriteTimeUtc("$Dir/alive_557.txt", $Epoch.AddSeconds($W.Now))
Run 3500; T 'dead files: kept for an hour' ([IO.File]::Exists("$Dir/alive_555.txt")); Run 200; T 'dead files: gone' (-not ([IO.File]::Exists("$Dir/alive_555.txt") -or [IO.File]::Exists("$Dir/alive_556.txt") -or [IO.File]::Exists("$Dir/alive_557.txt"))); T 'live file stays' ([IO.File]::Exists("$Dir/alive_101.txt"))
[IO.Directory]::Delete($root, $true); Run 30; Eq 'folder missing: said' $S.Folder ''; $null = [IO.Directory]::CreateDirectory($root); Run 30; T 'folder back: goes on' ([IO.File]::Exists("$Dir/helper.txt"))
$Api.Processes = { throw 'boom' }; Run 60; T 'errors do not end it' ((LogText) -match 'error in the scan: boom'); T 'errors: not repeated' (@((LogText) -split "`n" -match 'boom').Count -eq 1); $h = ConvertFrom-KeyValue (Read-SharedText "$Dir/helper.txt"); T 'errors: helper.txt goes on' ($W.Now - $h.t -le 8)
# log.txt keeps old lines and 200 of them
[IO.File]::WriteAllText("$Dir/log.txt", ((1..250 | ForEach-Object { "old $_" }) -join "`r`n")); $s2 = New-CloserState $root; $s2.Folder = $Dir; Add-Log $s2 $t0 'new'; $l = @((LogText).Trim() -split "`n"); Eq 'log length' "$($l.Count) $($l[0])" '200 old 52'; Eq 'log time' $l[199] "t=1766966400 (2025-12-29 00:00:00 UTC) new"
# reading while somebody writes, and replacing while somebody reads
$fs = New-Object IO.FileStream("$Dir/busy.txt", [IO.FileMode]::Create, [IO.FileAccess]::Write, [IO.FileShare]::ReadWrite); $b = [Text.Encoding]::ASCII.GetBytes('a=1'); $fs.Write($b, 0, 3); $fs.Flush(); Eq 'read while written' (Read-SharedText "$Dir/busy.txt") 'a=1'; $fs.Dispose()
T 'read missing' ($null -eq (Read-SharedText "$Dir/none.txt"))
[IO.Directory]::Delete($root, $true)

Write-Host "$($script:N) checks, $($script:FailCount) failed"
exit $script:FailCount
