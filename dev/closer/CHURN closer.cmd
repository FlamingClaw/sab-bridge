<# : CHURN closer. Double-click this file. The lines up to "exit" start Windows PowerShell on the rest of it.
@echo off
setlocal DisableDelayedExpansion
title CHURN closer
set "CHURN_CLOSER_FILE=%~f0"
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -ExecutionPolicy Bypass -Command "& ([ScriptBlock]::Create([IO.File]::ReadAllText($env:CHURN_CLOSER_FILE)))"
if errorlevel 1 pause
exit /b
#>

# Ends Roblox windows (RobloxPlayerBeta.exe, nothing else) that the farm asks to end or that are stuck, so that
# Real opens them again. No admin rights, no internet, nothing installed. Close the window to stop it.
# Written for Windows PowerShell 5.1. ASCII only. Times are unix seconds.

$ErrorActionPreference = 'Stop'

$CL = @{
  Version       = '1'
  ProcessName   = 'RobloxPlayerBeta'
  RealExe       = 'Real.exe'
  Accounts      = 6
  LoopMs        = 2500
  HelperEvery   = 4.5     # helper.txt, about every 5 s
  ScanEvery     = 20      # processes, alive files, connections
  LookEvery     = 60      # look.txt
  RequestMax    = 20      # a close request older than this is stale
  HalfFile      = 10      # an unreadable request gets this long to be finished
  MinAge        = 240     # a window younger than this is still starting
  AliveMax      = 90      # an alive file with "ok" younger than this = alive
  FrozenAfter   = 600     # connected, "ok", but silent for this long = frozen
  Confirm       = 60      # stuck without a break for this long before it is ended
  Max15         = 3
  Max60         = 6
  JudgeAfter    = 300     # an ended window has this long to come back
  PauseFor      = 3600
  NobodyFor     = 900     # nobody alive for this long: try one window ...
  NobodyEvery   = 1800    # ... and the next one after this
  OfflineFor    = 1200    # going_offline.txt
  JumpOver      = 30      # a gap in the own loop: the laptop slept, or it hung
  WaitAfterJump = 240
  DeadFileAge   = 3600
  LogLines      = 200
}

# ---------------------------------------------------------------- pure logic: plain data in, plain data out

function ConvertFrom-KeyValue {
  param([string]$Text)
  $h = @{}
  foreach ($line in ($Text -split "[\r\n]+")) {
    if ($line -match '^\s*([A-Za-z_]\w*)\s*=\s*(.*?)\s*$') { $h[$Matches[1]] = $Matches[2] }
  }
  return $h
}

function ConvertTo-Number {
  param($Text)
  if ("$Text" -match '^\d{1,12}(\.\d+)?$') { return [double]"$Text" }
  return [double]-1
}

function ConvertTo-PlainText {
  param($Text, [int]$Max = 120)
  $s = ("$Text" -replace '[^\x20-\x7E]', '?').Trim()
  if ($s.Length -gt $Max) { $s = $s.Substring(0, $Max) }
  return $s
}

# close_<pid>.txt. Good = the pid and a full-length time are there.
function ConvertTo-CloseRequest {
  param([long]$FilePid, $Text, [double]$FileAge)
  $h = ConvertFrom-KeyValue "$Text"
  $id = ConvertTo-Number $h['pid']
  $t = ConvertTo-Number $h['t']
  return [pscustomobject]@{
    FilePid = $FilePid; Good = ($id -gt 0 -and $t -ge 1500000000); Pid = $id; T = $t; FileAge = $FileAge
    Acct = (ConvertTo-PlainText $h['acct'] 40); Why = (ConvertTo-PlainText $h['why'] 160)
  }
}

# alive_<pid>.txt. $null = empty, half written or not about this pid.
function ConvertTo-AliveRecord {
  param([long]$FilePid, $Text)
  $h = ConvertFrom-KeyValue "$Text"
  $t = ConvertTo-Number $h['t']
  $state = "$($h['state'])".ToLowerInvariant()
  if ((ConvertTo-Number $h['pid']) -ne $FilePid -or $t -lt 1500000000) { return $null }
  if (@('ok', 'cut', 'off') -notcontains $state) { return $null }
  return [pscustomobject]@{ Pid = $FilePid; T = $t; State = $state; Acct = (ConvertTo-PlainText $h['acct'] 40) }
}

function Test-Armed {
  param($Text)
  return ("$Text" -match '(^|\s)on=1(\s|$)')
}

# There but unreadable counts as closing down: then nothing is ended.
function Test-ClosingDown {
  param([bool]$Exists, $Text, [double]$Now)
  if (-not $Exists) { return $false }
  if ("$Text" -notmatch '(^|\s)t=(\d{10,12})(\.\d+)?(\s|$)') { return $true }
  return (($Now - [double]$Matches[2]) -lt $CL.OfflineFor)
}

# Rule 1. Action: close | drop (delete the file, do nothing) | wait (the file may still be being written)
function Get-CloseDecision {
  param($Request, $Process, [double]$Now)
  $say = { param($a, $r) [pscustomobject]@{ Action = $a; Reason = $r } }
  if (-not $Request.Good) {
    if ([Math]::Abs($Request.FileAge) -lt $CL.HalfFile) { return (& $say 'wait' 'not finished yet') }
    return (& $say 'drop' 'the request cannot be read')
  }
  if ($Request.Pid -ne $Request.FilePid) { return (& $say 'drop' 'the request names another process than its file') }
  $age = [Math]::Floor($Now) - $Request.T
  if ($age -gt $CL.RequestMax) { return (& $say 'drop' "the request is too old ($([long]$age) s)") }
  if ($age -lt -10) { return (& $say 'drop' 'the request is dated in the future') }
  if ($null -eq $Process) { return (& $say 'drop' 'that process is already gone') }
  if ($Process.Name -ne $CL.ProcessName) { return (& $say 'drop' 'that process is not Roblox') }
  if ($Process.Start -le 0) { return (& $say 'drop' 'its start time cannot be read (is Roblox or Real running as administrator?)') }
  if ($Process.Start -ge $Request.T) { return (& $say 'drop' 'the process is newer than the request') }
  return (& $say 'close' $Request.Why)
}

# The alive record of this very process. One from before its start belongs to an earlier process with that number.
function Get-OwnRecord {
  param($Process, $Alive)
  $r = $Alive[[long]$Process.Pid]
  if ($null -eq $r -or $Process.Start -le 0 -or $r.T -le $Process.Start) { return $null }
  return $r
}

function Test-Living {
  param($Record, [double]$Now)
  if ($null -eq $Record -or $Record.State -ne 'ok') { return $false }
  $age = $Now - $Record.T
  return ($age -lt $CL.AliveMax -and $age -gt -60)
}

# How many different accounts are alive
function Get-LiveCount {
  param($Processes, $Alive, [double]$Now)
  $ok = @{}
  foreach ($p in @($Processes)) {
    $r = Get-OwnRecord $p $Alive
    if (Test-Living $r $Now) {
      $key = $r.Acct; if (-not $key) { $key = "pid $($p.Pid)" }
      $ok[$key] = 1
    }
  }
  return $ok.Count
}

# Who started this process? Tree: pid -> Ppid, Name, Start of every running process. RealSeen: pid -> Start, Last of
# every Real.exe seen so far. Chain: yes = Real, no = something else, ? = cannot be told.
function Get-Origin {
  param($Process, $Tree, $RealSeen)
  $out = [pscustomobject]@{ Chain = '?'; Parent = 'unknown'; Grand = 'unknown' }
  $me = $Tree[[long]$Process.Pid]
  if ($null -eq $me -or $Process.Start -le 0 -or [Math]::Abs($me.Start - $Process.Start) -gt 2) { return $out }
  $child = $me
  $names = @()
  for ($level = 0; $level -lt 2; $level++) {
    $id = [long]$child.Ppid
    $up = $Tree[$id]
    # (a "parent" that is newer than its child only got the number later)
    if ($up -and ($up.Start -le 0 -or $up.Start -gt ($child.Start + 1))) { $up = $null }
    if ($up) { $names += $up.Name } else {
      $was = $RealSeen[$id]
      if ($was -and $was.Start -le ($child.Start + 1) -and $child.Start -le ($was.Last + $CL.ScanEvery + 10)) { $names += $CL.RealExe }
      else { $names += 'gone' }
    }
    if ($names[$level] -eq $CL.RealExe) { $out.Chain = 'yes' }
    if ($out.Chain -eq 'yes' -or -not $up) { break }
    $child = $up
  }
  $out.Parent = $names[0]
  if ($names.Count -gt 1) { $out.Grand = $names[1] } elseif ($out.Chain -eq 'yes') { $out.Grand = '-' }
  if ($out.Chain -eq 'yes' -or $out.Parent -eq 'gone') { return $out }
  # started by a program that is still here and is not Real (Explorer, a browser). Only a Roblox launcher whose own
  # parent is gone says nothing.
  if ($out.Grand -eq 'gone' -and $out.Parent -like 'Roblox*') { return $out }
  $out.Chain = 'no'
  return $out
}

# yes | no | ?   A folder counts only while no window that is certainly not ours was seen in it.
function Get-Ours {
  param([string]$Chain, [bool]$HadAlive, [string]$Folder, $FarmFolders, $OtherFolders)
  $yes = { param($by) [pscustomobject]@{ Ours = 'yes'; By = $by } }
  if ($Chain -eq 'yes') { return (& $yes 'parent') }
  if ($Chain -eq 'no') { return [pscustomobject]@{ Ours = 'no'; By = 'parent' } }
  if ($HadAlive) { return (& $yes 'alive_file') }
  if ($Folder -and $FarmFolders.ContainsKey($Folder) -and -not $OtherFolders.ContainsKey($Folder)) { return (& $yes 'folder') }
  return [pscustomobject]@{ Ours = '?'; By = '-' }
}

# Rule 2. $In: Now, Armed, ClosingDown, Foreground (pid), Processes (Pid, Start, Udp with -1 = unknown, Ours),
# Alive (pid -> record), BadAlive (pid -> 1: the file is there but cannot be read), StuckSince (pid -> time),
# History (times of earlier stuck closes), PauseUntil, WaitUntil, NobodySince (0 = not counting), NobodyNext,
# Proof ('' | yes | no: did the connection list ever show a living client's game?). At most one Close per call.
function Get-StuckDecision {
  param($In)
  $now = [double]$In.Now
  $live = Get-LiveCount $In.Processes $In.Alive $now
  $out = [pscustomobject]@{ Close = $null; Reason = ''; Blocked = ''; StuckSince = @{}; Live = $live; Nobody = $false
    NobodySince = [double]0; Proof = $In.Proof }

  # a connection list in which no living client has a game connection is worth nothing
  $known = $false; $sees = $false; $ours = 0
  foreach ($p in @($In.Processes)) {
    if ($p.Ours -eq 'yes') { $ours++ }
    if ($p.Udp -ge 0 -and (Test-Living (Get-OwnRecord $p $In.Alive) $now)) { $known = $true; if ($p.Udp -gt 0) { $sees = $true } }
  }
  if ($sees) { $out.Proof = 'yes' } elseif ($known) { $out.Proof = 'no' }

  if (-not $In.Armed) { $out.Blocked = 'not armed'; return $out }
  if ($In.ClosingDown) { $out.Blocked = 'closing down'; return $out }
  if ($now -lt $In.WaitUntil) { $out.Blocked = 'waiting after a gap'; return $out }
  if ($live -ge $CL.Accounts) { $out.Blocked = 'all accounts alive'; return $out }
  $nobody = $live -lt 1
  if ($nobody -and $ours -gt 0) {
    $out.NobodySince = $now
    if ($In.NobodySince -gt 0 -and $In.NobodySince -le $now) { $out.NobodySince = [double]$In.NobodySince }
  }

  $best = $null; $bestSince = 0; $bestWhy = ''
  foreach ($p in @($In.Processes)) {
    $id = [long]$p.Pid
    if ($p.Ours -ne 'yes' -or $p.Start -le 0 -or $p.Udp -lt 0 -or ($now - $p.Start) -le $CL.MinAge) { continue }
    if ($In.BadAlive.ContainsKey($id)) { continue }
    $r = Get-OwnRecord $p $In.Alive
    $why = ''
    if ($r) {
      $age = $now - $r.T
      if ($r.State -eq 'off' -or $age -lt $CL.AliveMax) { continue }
      if ($p.Udp -gt 0) {
        # (with nobody alive this could be the farm script failing everywhere: the games are left alone)
        if ($nobody -or $r.State -ne 'ok' -or $age -le $CL.FrozenAfter) { continue }
        $why = "frozen: connected, but the farm in it has been silent for $([long][Math]::Floor($age / 60)) min"
      } else {
        $why = "stuck: no game connection, the farm in it has been silent for $([long]$age) s"
      }
    } else {
      if ($p.Udp -gt 0) { continue }
      $why = "stuck: no game connection and no farm in it, open for $([long][Math]::Floor(($now - $p.Start) / 60)) min"
    }
    $since = $now
    if ($In.StuckSince.ContainsKey($id) -and $In.StuckSince[$id] -le $now) { $since = $In.StuckSince[$id] }
    $out.StuckSince[$id] = $since
    if (($now - $since) -lt $CL.Confirm -or $id -eq $In.Foreground) { continue }
    if ($null -eq $best -or $since -lt $bestSince) { $best = $id; $bestSince = $since; $bestWhy = $why }
  }
  if ($nobody) {
    $out.Blocked = 'no account alive'
    if ($out.NobodySince -le 0 -or ($now - $out.NobodySince) -lt $CL.NobodyFor -or $now -lt $In.NobodyNext) { return $out }
    $out.Blocked = ''
    $bestWhy = "$bestWhy (nobody alive for $([long][Math]::Floor(($now - $out.NobodySince) / 60)) min: trying one window)"
  }
  if ($null -eq $best) { return $out }
  if ($out.Proof -eq 'no' -or (-not $nobody -and -not $sees)) { $out.Blocked = 'connections unknown'; return $out }
  if ($now -lt $In.PauseUntil) { $out.Blocked = 'paused'; return $out }
  $n15 = 0; $n60 = 0
  foreach ($t in @($In.History)) {
    if (($now - $t) -lt 900) { $n15++ }
    if (($now - $t) -lt 3600) { $n60++ }
  }
  if ($n15 -ge $CL.Max15) { $out.Blocked = "limit: $($CL.Max15) in 15 min"; return $out }
  if ($n60 -ge $CL.Max60) { $out.Blocked = "limit: $($CL.Max60) in an hour"; return $out }
  $out.Close = $best; $out.Reason = $bestWhy; $out.Nobody = $nobody
  return $out
}

# Every stuck close expects one more living account than before (Target). Two misses in a row = pause.
function Get-NextTarget {
  param($Pending, [int]$Live)
  $top = $Live
  foreach ($c in @($Pending)) { if ($c.Target -gt $top) { $top = $c.Target } }
  return ($top + 1)
}

function Get-ReopenResult {
  param($Pending, [int]$Fails, [int]$Live, [double]$Now)
  $left = @(); $missed = 0; $pause = $false
  foreach ($c in @($Pending)) {
    $target = $c.Target - $missed
    if ($Live -ge $target) { $Fails = 0; continue }
    if (($Now - $c.T) -ge $CL.JudgeAfter) {
      $missed++; $Fails++
      if ($Fails -ge 2) { $pause = $true; $Fails = 0 }
      continue
    }
    $left += [pscustomobject]@{ T = $c.T; Target = $target }
  }
  return [pscustomobject]@{ Pending = $left; Fails = $Fails; Pause = $pause }
}

function Get-NetstatCount {
  param($Lines)
  $udp = @{}; $tcp = @{}; $rows = 0
  foreach ($l in @($Lines)) {
    if ("$l" -match '^\s*UDP\s+(\S+)\s+\S+\s+(\d+)\s*$') {
      $addr = $Matches[1]; $id = [long]$Matches[2]; $rows++
      if ($addr -notmatch '^(127\.|\[::1\])') { $udp[$id] = 1 + $udp[$id] }
    } elseif ("$l" -match '^\s*TCP\s+\S+\s+(\S+)\s+\S+\s+(\d+)\s*$') {
      # (the state is a translated word on some systems: a remote port says the same)
      $addr = $Matches[1]; $id = [long]$Matches[2]
      if ($addr -notmatch ':0$') { $tcp[$id] = 1 + $tcp[$id] }
    }
  }
  return [pscustomobject]@{ Known = ($rows -gt 0); Udp = $udp; Tcp = $tcp; TcpKnown = ($rows -gt 0); Source = 'netstat' }
}

# ---------------------------------------------------------------- files

$Utf8 = New-Object System.Text.UTF8Encoding($false)

# The text, or $null when it is missing, empty or locked. Never stands in the way of the program that writes it.
function Read-SharedText {
  param([string]$Path)
  for ($i = 0; $i -lt 4; $i++) {
    if (-not [IO.File]::Exists($Path)) { return $null }
    $fs = $null
    try {
      $share = [IO.FileShare]::ReadWrite -bor [IO.FileShare]::Delete
      $fs = New-Object System.IO.FileStream($Path, [IO.FileMode]::Open, [IO.FileAccess]::Read, $share)
      $sr = New-Object System.IO.StreamReader($fs, $Utf8)
      $text = $sr.ReadToEnd()
      if ($text.Trim().Length -gt 0) { return $text }
    } catch { $null = $_ } finally { if ($fs) { $fs.Dispose() } }
    Start-Sleep -Milliseconds 40
  }
  return $null
}

function Write-AtomicText {
  param([string]$Path, [string]$Text)
  $tmp = "$Path.tmp"
  [IO.File]::WriteAllText($tmp, $Text, $Utf8)
  # (a plain rename over the old file; File.Replace is second choice: it leaves scraps when somebody holds the file)
  $native = 'ChurnCloser.Win' -as [type]
  for ($i = 0; $i -lt 6; $i++) {
    try {
      if ($native) { if ($native::MoveOver($tmp, $Path)) { return $true }; Start-Sleep -Milliseconds 50; continue }
      if ([IO.File]::Exists($Path)) { [IO.File]::Replace($tmp, $Path, [NullString]::Value) } else { [IO.File]::Move($tmp, $Path) }
      return $true
    } catch { Start-Sleep -Milliseconds 50 } # (somebody is reading it)
  }
  return $false # (the next round tries again)
}

function Remove-FileQuiet {
  param([string]$Path)
  for ($i = 0; $i -lt 4; $i++) {
    try { [IO.File]::Delete($Path); return $true } catch { Start-Sleep -Milliseconds 40 }
  }
  return $false
}

function Get-NumberedFile {
  param([string]$Folder, [string]$Prefix)
  foreach ($f in [IO.Directory]::GetFiles($Folder, "${Prefix}_*.txt")) {
    if ([IO.Path]::GetFileName($f) -match "^${Prefix}_(\d{1,9})\.txt$") {
      [pscustomobject]@{ Path = $f; Pid = [long]$Matches[1] }
    }
  }
}

# ---------------------------------------------------------------- Windows

$Epoch = New-Object DateTime(1970, 1, 1, 0, 0, 0, [DateTimeKind]::Utc)

function ConvertTo-UnixTime {
  param([DateTime]$Time)
  return ($Time.ToUniversalTime() - $Epoch).TotalSeconds
}

function Get-CimStart {
  param([int]$Id)
  try {
    $c = Get-CimInstance -ClassName Win32_Process -Filter "ProcessId=$Id" -Property ProcessId, CreationDate -ErrorAction Stop
    if ($c -and $c.CreationDate) { return (ConvertTo-UnixTime $c.CreationDate) }
  } catch { $null = $_ }
  return [double]-1
}

function ConvertTo-ProcessInfo {
  param($Process)
  $start = [double]-1; $window = $false; $private = 0; $working = 0
  try { if ($Process.StartTime) { $start = ConvertTo-UnixTime $Process.StartTime } } catch { $start = [double]-1 }
  if ($start -le 0) { $start = Get-CimStart $Process.Id }
  try { $window = $Process.MainWindowHandle.ToInt64() -ne 0 } catch { $window = $false }
  try { $private = [long]($Process.PrivateMemorySize64 / 1MB); $working = [long]($Process.WorkingSet64 / 1MB) } catch { $private = 0 }
  return [pscustomobject]@{ Pid = [long]$Process.Id; Name = $Process.ProcessName; Start = $start; Window = $window
    PrivateMB = $private; WorkingMB = $working; Udp = -1; Tcp = -1; Ours = '?' }
}

function Get-OneProcess {
  param([int]$Id)
  $p = Get-Process -Id $Id -ErrorAction SilentlyContinue
  if ($null -eq $p) { return $null }
  try { return (ConvertTo-ProcessInfo $p) } finally { $p.Dispose() }
}

function Get-NamedProcess {
  param([string]$Name)
  foreach ($p in @(Get-Process -Name $Name -ErrorAction SilentlyContinue)) {
    try { ConvertTo-ProcessInfo $p } finally { $p.Dispose() }
  }
}

# Ends this very process (same number, name and start time). '' = gone, else what went wrong.
function Stop-RobloxProcess {
  param([int]$Id, [double]$Start)
  $p = Get-Process -Id $Id -ErrorAction SilentlyContinue
  if ($null -eq $p) { return '' }
  $i = ConvertTo-ProcessInfo $p
  if ($i.Name -ne $CL.ProcessName -or $i.Start -le 0 -or [Math]::Abs($i.Start - $Start) -gt 1) { return 'the process changed in the meantime' }
  $err = ''
  try { Stop-Process -InputObject $p -Force -ErrorAction Stop } catch { $err = $_.Exception.Message }
  for ($n = 0; $n -lt 20; $n++) {
    $q = Get-Process -Id $Id -ErrorAction SilentlyContinue
    if ($null -eq $q) { return '' }
    $q.Dispose()
    Start-Sleep -Milliseconds 250
  }
  if (-not $err) { $err = 'it is still there after 5 s' }
  return $err
}

$NetState = @{ UseNetstat = $false }

function Get-ConnectionCount {
  param([bool]$WithTcp, [string]$Netstat = "$env:SystemRoot\System32\netstat.exe")
  if (-not $NetState.UseNetstat) {
    try {
      $w = [Diagnostics.Stopwatch]::StartNew()
      $udp = @{}; $tcp = @{}; $rows = 0; $tcpKnown = $false
      foreach ($e in @(Get-NetUDPEndpoint -ErrorAction Stop)) {
        $rows++; $id = [long]$e.OwningProcess
        if ("$($e.LocalAddress)" -notmatch '^(127\.|::1$)') { $udp[$id] = 1 + $udp[$id] }
      }
      if ($WithTcp) {
        try {
          foreach ($e in @(Get-NetTCPConnection -State Established -ErrorAction Stop)) { $id = [long]$e.OwningProcess; $tcp[$id] = 1 + $tcp[$id] }
          $tcpKnown = $true
        } catch { $tcpKnown = $false }
      }
      if ($w.Elapsed.TotalSeconds -gt 10) { $NetState.UseNetstat = $true } # (too slow here: netstat from now on)
      if ($rows -gt 0) { return [pscustomobject]@{ Known = $true; Udp = $udp; Tcp = $tcp; TcpKnown = $tcpKnown; Source = 'cmdlet' } }
    } catch [System.Management.Automation.CommandNotFoundException] {
      $NetState.UseNetstat = $true
    } catch { $null = $_ }
  }
  try {
    $ErrorActionPreference = 'Continue'
    $lines = & $Netstat -ano 2>$null
    return (Get-NetstatCount $lines)
  } catch {
    return [pscustomobject]@{ Known = $false; Udp = @{}; Tcp = @{}; TcpKnown = $false; Source = 'none' }
  }
}

function Initialize-Native {
  try {
    if (-not ('ChurnCloser.Win' -as [type])) {
      Add-Type -ErrorAction Stop -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
namespace ChurnCloser {
  public static class Win {
    [DllImport("user32.dll")] static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
    [DllImport("kernel32.dll")] static extern IntPtr GetStdHandle(int n);
    [DllImport("kernel32.dll")] static extern bool GetConsoleMode(IntPtr h, out uint mode);
    [DllImport("kernel32.dll")] static extern bool SetConsoleMode(IntPtr h, uint mode);
    [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)] static extern bool MoveFileExW(string from, string to, int flags);
    public static bool MoveOver(string from, string to) { return MoveFileExW(from, to, 1); }
    public static long ForegroundPid() {
      IntPtr h = GetForegroundWindow();
      if (h == IntPtr.Zero) return 0;
      uint p; GetWindowThreadProcessId(h, out p); return p;
    }
    // a click into the window would otherwise freeze the program until a key is pressed
    public static void NoQuickEdit() {
      IntPtr h = GetStdHandle(-10); uint m;
      if (GetConsoleMode(h, out m)) SetConsoleMode(h, (m | 0x80u) & ~0x40u);
    }
  }
}
'@
    }
    return $true
  } catch { return $false }
}

function Get-ForegroundPid {
  try { return [long][ChurnCloser.Win]::ForegroundPid() } catch { return [long]0 }
}

# Who started what, and the folder of each Roblox. Asks for numbers, names and the exe path only, never for command
# lines (they hold login tickets).
function Get-ProcessTree {
  $tree = @{}
  foreach ($c in @(Get-CimInstance -ClassName Win32_Process -Property ProcessId, ParentProcessId, Name, CreationDate -ErrorAction Stop)) {
    $start = [double]-1; if ($c.CreationDate) { $start = ConvertTo-UnixTime $c.CreationDate }
    $tree[[long]$c.ProcessId] = [pscustomobject]@{ Ppid = [long]$c.ParentProcessId; Name = "$($c.Name)"; Start = $start; Folder = '' }
  }
  try {
    foreach ($c in @(Get-CimInstance -ClassName Win32_Process -Filter "Name='$($CL.ProcessName).exe'" -Property ProcessId, ExecutablePath -ErrorAction Stop)) {
      if ($c.ExecutablePath -and $tree.ContainsKey([long]$c.ProcessId)) {
        $tree[[long]$c.ProcessId].Folder = [IO.Path]::GetDirectoryName($c.ExecutablePath).ToLowerInvariant()
      }
    }
  } catch { $null = $_ }
  return $tree
}

function New-WindowsProvider {
  return @{
    Now         = { ([DateTime]::UtcNow - $Epoch).TotalSeconds }
    Processes   = { Get-NamedProcess $CL.ProcessName }
    Real        = { Get-NamedProcess ($CL.RealExe -replace '\.exe$', '') }
    Process     = { param($id) Get-OneProcess $id }
    Kill        = { param($id, $start) Stop-RobloxProcess $id $start }
    Connections = { param($tcp) Get-ConnectionCount $tcp }
    Foreground  = { Get-ForegroundPid }
    Tree        = { Get-ProcessTree }
  }
}

# ---------------------------------------------------------------- the loop

function New-CloserState {
  param([string]$Workspace)
  return @{
    Workspace = $Workspace; Folder = ''; LastNow = 0; HelperAt = 0; ScanAt = 0; LookAt = 0
    Alive = @{}; StuckSince = @{}; History = @(); Pending = @(); Fails = 0; PauseUntil = 0; WaitUntil = 0
    NobodySince = 0; NobodyNext = 0; Proof = ''
    Origin = @{}; TreeAt = 0; RealSeen = @{}; FarmFolders = @{}; OtherFolders = @{}
    Handled = @{}; Log = @(); LogLoaded = $false; LogDirty = $false; LogRetry = 0; Said = @{}; Errors = @{}; Shown = -1
  }
}

function Write-Line {
  param([string]$Text)
  try { Write-Host ("{0}  {1}" -f [DateTime]::Now.ToString('HH:mm:ss'), $Text) } catch { $null = $_ }
}

# Says a line only when it differs from the last one of its kind.
function Write-Once {
  param($S, [string]$Kind, [string]$Text)
  if ($S.Said[$Kind] -eq $Text) { return }
  $S.Said[$Kind] = $Text
  if ($Text) { Write-Line $Text }
}

function Save-Log {
  param($S)
  if (-not $S.LogDirty -or -not $S.Folder) { return }
  $path = [IO.Path]::Combine($S.Folder, 'log.txt')
  if (-not $S.LogLoaded) {
    $text = Read-SharedText $path
    if ($null -eq $text -and [IO.File]::Exists($path) -and $S.LogRetry -lt 5) { $S.LogRetry++; return } # (locked: keep its lines)
    if ($text) { $S.Log = @($text -split "[\r\n]+" | Where-Object { $_ }) + @($S.Log) }
    $S.LogLoaded = $true
  }
  $S.Log = @($S.Log | Select-Object -Last $CL.LogLines)
  if (Write-AtomicText $path (($S.Log -join "`n") + "`n")) { $S.LogDirty = $false }
}

function Add-Log {
  param($S, [double]$Now, [string]$Text)
  $stamp = $Epoch.AddSeconds([Math]::Floor($Now)).ToString('yyyy-MM-dd HH:mm:ss', [Globalization.CultureInfo]::InvariantCulture)
  $line = "t={0} ({1} UTC) {2}" -f [long][Math]::Floor($Now), $stamp, (ConvertTo-PlainText $Text 400)
  $S.Log = @(@($S.Log) + $line | Select-Object -Last $CL.LogLines)
  $S.LogDirty = $true
  Save-Log $S
}

function Add-ErrorLog {
  param($S, [double]$Now, [string]$Where, $ErrorItem)
  $text = "error in ${Where}: $($ErrorItem.Exception.Message)"
  if ($S.Errors.Count -gt 50) { $S.Errors = @{} }
  if ($S.Errors.ContainsKey($text) -and [Math]::Abs($Now - $S.Errors[$text]) -lt 600) { return }
  $S.Errors[$text] = $Now
  Write-Line $text
  try { Add-Log $S $Now $text } catch { $null = $_ }
}

function Find-Folder {
  param($S)
  if (-not $S.Workspace -or -not [IO.Directory]::Exists($S.Workspace)) {
    $S.Folder = ''
    Write-Once $S 'folder' "Real's folder is not there yet ($($S.Workspace)). Still looking."
    return $false
  }
  $f = [IO.Path]::Combine($S.Workspace, 'SAB', 'closer')
  if (-not [IO.Directory]::Exists($f)) { $null = [IO.Directory]::CreateDirectory($f) }
  if (-not $S.Folder) {
    $S.Folder = $f
    if ($S.Said['folder']) { Write-Line "Found Real's folder." }
    $S.Said['folder'] = ''
  }
  return $true
}

function Reset-AfterGap {
  param($S, [double]$Now)
  $S.StuckSince = @{}
  $S.Pending = @()
  $S.NobodySince = 0
  $S.WaitUntil = $Now + $CL.WaitAfterJump
  $S.HelperAt = 0; $S.ScanAt = 0; $S.LookAt = 0; $S.TreeAt = 0
  # (a clock that was set back must not leave limits in the far future)
  $S.PauseUntil = [Math]::Min([double]$S.PauseUntil, $Now + $CL.PauseFor)
  $S.NobodyNext = [Math]::Min([double]$S.NobodyNext, $Now + $CL.NobodyEvery)
  $S.History = @($S.History | ForEach-Object { [Math]::Min([double]$_, $Now) })
}

function Invoke-CloseRequest {
  param($S, $Api)
  foreach ($f in @(Get-NumberedFile $S.Folder 'close')) {
    $now = & $Api.Now
    try {
      $text = Read-SharedText $f.Path
      if (-not [IO.File]::Exists($f.Path)) { continue }
      $written = ConvertTo-UnixTime ([IO.File]::GetLastWriteTimeUtc($f.Path))
      $req = ConvertTo-CloseRequest $f.Pid $text ($now - $written)
      $key = "$($f.Pid):$($req.T)"
      if ($req.Good -and $S.Handled.ContainsKey($key)) { $null = Remove-FileQuiet $f.Path; continue }
      $proc = & $Api.Process $f.Pid
      $d = Get-CloseDecision $req $proc $now
      if ($d.Action -eq 'wait') { continue }
      if ($req.Good) { $S.Handled[$key] = $now }
      $who = "pid $($f.Pid)"; if ($req.Acct) { $who = "$($req.Acct) ($who)" }
      if ($d.Action -eq 'close') {
        $err = & $Api.Kill $f.Pid $proc.Start
        $why = $req.Why; if (-not $why) { $why = 'no reason given' }
        if ($err) { $line = "COULD NOT CLOSE $who, asked by the farm: $err" } else { $line = "closed $who, asked by the farm: $why" }
        Write-Line $line
        Add-Log $S $now $line
      } else {
        Add-Log $S $now "ignored a request for ${who}: $($d.Reason)"
      }
      $null = Remove-FileQuiet $f.Path
    } catch { Add-ErrorLog $S $now 'a close request' $_ }
  }
  $now = & $Api.Now
  foreach ($k in @($S.Handled.Keys)) { if ([Math]::Abs($now - $S.Handled[$k]) -gt 600) { $S.Handled.Remove($k) } }
}

# Reads the alive files into $S.Alive (the last good record of every running process stays known).
# Returns the pids whose file is there but tells nothing.
function Update-Alive {
  param($S, $Processes, [double]$Now)
  $running = @{}; $bad = @{}
  foreach ($p in @($Processes)) { $running[[long]$p.Pid] = $p }
  foreach ($k in @($S.Alive.Keys)) {
    if (-not $running.ContainsKey($k) -or $null -eq (Get-OwnRecord $running[$k] $S.Alive)) { $S.Alive.Remove($k) }
  }
  foreach ($f in @(Get-NumberedFile $S.Folder 'alive')) {
    $rec = ConvertTo-AliveRecord $f.Pid (Read-SharedText $f.Path)
    $own = $running[$f.Pid]
    if ($rec) { $t = $rec.T } else { $t = ConvertTo-UnixTime ([IO.File]::GetLastWriteTimeUtc($f.Path)) }
    if ($own -and ($own.Start -le 0 -or $t -gt $own.Start)) {
      if ($rec -and $own.Start -gt 0) {
        $S.Alive[$f.Pid] = $rec
        if ($rec.T -gt ($Now + 60)) { $bad[$f.Pid] = 1 }
      } elseif (-not $S.Alive.ContainsKey($f.Pid)) { $bad[$f.Pid] = 1 } # (half written, and no good one before it)
      continue
    }
    # of a process that is gone
    if (($Now - $t) -gt $CL.DeadFileAge) { $null = Remove-FileQuiet $f.Path }
  }
  return $bad
}

# Sets Ours of every process: did Real start it?
function Update-Ours {
  param($S, $Api, $Processes, [double]$Now)
  foreach ($r in @(& $Api.Real)) { if ($r.Start -gt 0) { $S.RealSeen[[long]$r.Pid] = [pscustomobject]@{ Start = $r.Start; Last = $Now } } }
  foreach ($k in @($S.RealSeen.Keys)) { if (($Now - $S.RealSeen[$k].Last) -gt 604800) { $S.RealSeen.Remove($k) } }
  $keys = @{}; $ask = $false; $fresh = $false
  foreach ($p in @($Processes)) {
    $key = "$($p.Pid):$([long][Math]::Floor($p.Start))"; $keys[$key] = $p
    if (-not $S.Origin.ContainsKey($key)) {
      $S.Origin[$key] = [pscustomobject]@{ Chain = '?'; Parent = 'unknown'; Grand = 'unknown'; Folder = ''; Had = $false; Known = $false; Told = '' }
      $fresh = $true
    }
    if (-not $S.Origin[$key].Known) { $ask = $true }
  }
  foreach ($k in @($S.Origin.Keys)) { if (-not $keys.ContainsKey($k)) { $S.Origin.Remove($k) } }
  if ($ask -and ($fresh -or [Math]::Abs($Now - $S.TreeAt) -ge 60)) {
    $S.TreeAt = $Now
    try {
      $tree = & $Api.Tree
      foreach ($key in $keys.Keys) {
        $o = $S.Origin[$key]
        if ($o.Known) { continue }
        $g = Get-Origin $keys[$key] $tree $S.RealSeen
        $o.Chain = $g.Chain; $o.Parent = ConvertTo-PlainText $g.Parent 40; $o.Grand = ConvertTo-PlainText $g.Grand 40
        if ($g.Parent -ne 'unknown') { $o.Known = $true; $o.Folder = "$($tree[[long]$keys[$key].Pid].Folder)" }
      }
    } catch { Add-ErrorLog $S $Now 'looking up who started Roblox' $_ }
  }
  foreach ($key in $keys.Keys) {
    $o = $S.Origin[$key]
    if (Get-OwnRecord $keys[$key] $S.Alive) { $o.Had = $true; if ($o.Folder) { $S.FarmFolders[$o.Folder] = 1 } }
    if ($o.Chain -eq 'no' -and $o.Folder) { $S.OtherFolders[$o.Folder] = 1 }
  }
  foreach ($key in $keys.Keys) {
    $o = $S.Origin[$key]
    $v = Get-Ours $o.Chain $o.Had $o.Folder $S.FarmFolders $S.OtherFolders
    $keys[$key].Ours = $v.Ours
    $had = 'no'; if ($o.Had) { $had = 'yes' }
    $tell = "ours=$($v.Ours) by=$($v.By) parent=$($o.Parent) grandparent=$($o.Grand) farm_seen=$had folder=$([IO.Path]::GetFileName($o.Folder))"
    if ($tell -ne $o.Told) { $o.Told = $tell; Add-Log $S $Now "window pid $($keys[$key].Pid): $tell" }
  }
}

function Write-Look {
  param($S, $Processes, [double]$Now)
  $lines = @()
  foreach ($p in @($Processes)) {
    $r = Get-OwnRecord $p $S.Alive
    $acct = '-'; $state = 'none'; $silent = '-'
    if ($r) { $state = $r.State; $silent = [long][Math]::Floor($Now - $r.T); if ($r.Acct) { $acct = $r.Acct -replace '\s', '_' } }
    $parent = 'unknown'
    $o = $S.Origin["$($p.Pid):$([long][Math]::Floor($p.Start))"]
    if ($o) { $parent = $o.Parent -replace '\s', '_' }
    $age = '-'; if ($p.Start -gt 0) { $age = [long][Math]::Floor($Now - $p.Start) }
    $win = 'no'; if ($p.Window) { $win = 'yes' }
    $udp = '-'; if ($p.Udp -ge 0) { $udp = $p.Udp }
    $tcp = '-'; if ($p.Tcp -ge 0) { $tcp = $p.Tcp }
    $lines += "pid=$($p.Pid) acct=$acct age=$age window=$win udp=$udp tcp=$tcp priv=$($p.PrivateMB) ws=$($p.WorkingMB) parent=$parent state=$state ours=$($p.Ours) alive_age=$silent"
  }
  $text = ''; if ($lines.Count) { $text = ($lines -join "`n") + "`n" }
  $null = Write-AtomicText ([IO.Path]::Combine($S.Folder, 'look.txt')) $text
}

function Write-HelperFile {
  param($S, [double]$Now)
  if ([Math]::Abs($Now - $S.HelperAt) -lt $CL.HelperEvery) { return }
  if (Write-AtomicText ([IO.Path]::Combine($S.Folder, 'helper.txt')) "t=$([long][Math]::Floor($Now))`nv=$($CL.Version)`n") { $S.HelperAt = $Now }
}

function Invoke-Scan {
  param($S, $Api, [double]$Now)
  $procs = @(& $Api.Processes)
  $bad = Update-Alive $S $procs $Now
  Update-Ours $S $Api $procs $Now
  $sab = [IO.Path]::Combine($S.Workspace, 'SAB')
  $armed = Test-Armed (Read-SharedText ([IO.Path]::Combine($sab, 'team_reopen.txt')))
  $off = [IO.Path]::Combine($sab, 'going_offline.txt')
  $closing = Test-ClosingDown ([IO.File]::Exists($off)) (Read-SharedText $off) $Now

  # the connection list is only fetched when somebody needs it
  $look = [Math]::Abs($Now - $S.LookAt) -ge $CL.LookEvery
  $silent = $false
  foreach ($p in $procs) {
    $r = Get-OwnRecord $p $S.Alive
    if ($p.Ours -eq 'yes' -and ($Now - $p.Start) -gt $CL.MinAge -and (-not $r -or ($r.State -ne 'off' -and ($Now - $r.T) -ge $CL.AliveMax))) { $silent = $true }
  }
  if ($procs.Count -and ($look -or ($silent -and $armed -and -not $closing))) {
    $c = & $Api.Connections $look
    foreach ($p in $procs) {
      if ($c.Known) { $p.Udp = [int]$c.Udp[[long]$p.Pid] }
      if ($c.TcpKnown) { $p.Tcp = [int]$c.Tcp[[long]$p.Pid] }
    }
    Write-HelperFile $S (& $Api.Now)
  }

  $live = Get-LiveCount $procs $S.Alive $Now
  if ($live -ne $S.Shown) {
    $S.Shown = $live
    Write-Line "Watching $live of $($CL.Accounts) accounts"
    try { $Host.UI.RawUI.WindowTitle = "CHURN closer - watching $live of $($CL.Accounts)" } catch { $null = $_ }
  }
  if ($closing) { $mode = 'You are closing the farm: stuck windows are left alone.' }
  elseif ($armed) { $mode = 'Automatic reopening is on: closing stuck windows too.' }
  else { $mode = 'Automatic reopening is off: closing only what the farm asks for.' }
  Write-Once $S 'mode' $mode

  $res = Get-ReopenResult $S.Pending $S.Fails $live $Now
  $S.Pending = @($res.Pending); $S.Fails = $res.Fails
  if ($res.Pause) {
    $S.PauseUntil = $Now + $CL.PauseFor
    $line = 'Two closed windows in a row did not come back. Not closing stuck windows for an hour (check Real: its key and the relaunch option).'
    Write-Line $line
    Add-Log $S $Now $line
  }

  $d = Get-StuckDecision @{
    Now = $Now; Armed = $armed; ClosingDown = $closing; Foreground = [long](& $Api.Foreground); Processes = $procs
    Alive = $S.Alive; BadAlive = $bad; StuckSince = $S.StuckSince; History = $S.History; PauseUntil = $S.PauseUntil
    WaitUntil = $S.WaitUntil; NobodySince = $S.NobodySince; NobodyNext = $S.NobodyNext; Proof = $S.Proof
  }
  $S.StuckSince = $d.StuckSince; $S.NobodySince = $d.NobodySince; $S.Proof = $d.Proof
  $note = ''
  if ($d.Blocked -like 'limit*' -or $d.Blocked -eq 'connections unknown') { $note = "A window looks stuck, but it stays open ($($d.Blocked))." }
  if ($note -and $S.Said['note'] -ne $note) { Add-Log $S $Now $note }
  Write-Once $S 'note' $note
  if ($look) { $S.LookAt = $Now; Write-Look $S $procs $Now }
  if ($d.Close) { Invoke-StuckClose $S $Api $procs $d $Now }
}

function Invoke-StuckClose {
  param($S, $Api, $Processes, $Decision, [double]$Now)
  $id = [long]$Decision.Close
  $proc = @($Processes | Where-Object { $_.Pid -eq $id })[0]
  # one last look: the scan took a moment
  $before = Get-OwnRecord $proc $S.Alive
  $file = [IO.Path]::Combine($S.Folder, "alive_$id.txt")
  if ([IO.File]::Exists($file)) {
    $rec = ConvertTo-AliveRecord $id (Read-SharedText $file)
    if (-not $rec) { return }
    if ($rec.T -gt $proc.Start -and (-not $before -or $rec.T -ne $before.T -or $rec.State -ne $before.State)) { return }
  }
  if ([long](& $Api.Foreground) -eq $id) { return }
  $S.History = @(@($S.History | Where-Object { ($Now - $_) -lt 3600 }) + $Now)
  if ($Decision.Nobody) { $S.NobodyNext = $Now + $CL.NobodyEvery }
  else { $S.Pending = @(@($S.Pending) + [pscustomobject]@{ T = $Now; Target = (Get-NextTarget $S.Pending $Decision.Live) }) }
  $S.StuckSince.Remove($id)
  $err = & $Api.Kill $id $proc.Start
  $who = "pid $id"; if ($before -and $before.Acct) { $who = "$($before.Acct) ($who)" }
  if ($err) { $line = "COULD NOT CLOSE $who, $($Decision.Reason): $err" } else { $line = "closed $who, $($Decision.Reason)" }
  Write-Line $line
  Add-Log $S $Now $line
}

function Invoke-CloserRound {
  param($S, $Api)
  $now = & $Api.Now
  if ($S.LastNow -and [Math]::Abs($now - $S.LastNow) -gt $CL.JumpOver) {
    $gap = [long]($now - $S.LastNow)
    Reset-AfterGap $S $now
    $line = "The laptop slept, or this program was held up ($gap s): not judging any window for 4 min."
    Write-Line $line
    try { Add-Log $S $now $line } catch { $null = $_ }
  }
  $S.LastNow = $now
  try { if (-not (Find-Folder $S)) { return } } catch { Add-ErrorLog $S $now 'the folder' $_; return }
  try { Write-HelperFile $S $now } catch { Add-ErrorLog $S $now 'helper.txt' $_ }
  try { Invoke-CloseRequest $S $Api } catch { Add-ErrorLog $S $now 'the close requests' $_ }
  if ([Math]::Abs($now - $S.ScanAt) -ge $CL.ScanEvery) {
    $S.ScanAt = $now
    try { Invoke-Scan $S $Api (& $Api.Now) } catch { Add-ErrorLog $S $now 'the scan' $_ }
  }
  try { Save-Log $S } catch { Add-ErrorLog $S $now 'log.txt' $_ }
}

function Start-Closer {
  $created = $false
  $mutex = New-Object System.Threading.Mutex($true, 'Local\CHURN_closer', [ref]$created)
  if (-not $created) {
    Write-Host ''
    Write-Host '  CHURN closer is already running in another window. This one closes itself.'
    Start-Sleep -Seconds 5
    return
  }
  try {
    try {
      $ui = $Host.UI.RawUI
      $ui.WindowTitle = 'CHURN closer'
      $size = $ui.WindowSize
      if ($size.Width -gt 100) { $size.Width = 100 }
      if ($size.Height -gt 20) { $size.Height = 20 }
      $ui.WindowSize = $size
    } catch { $null = $_ }
    $native = Initialize-Native
    if ($native) { try { [ChurnCloser.Win]::NoQuickEdit() } catch { $null = $_ } }
    Write-Host ''
    Write-Host '  Closes Roblox windows that lost the game, so that Real opens them again.'
    Write-Host '  Leave this window open (minimized is fine). Close it to stop.'
    Write-Host ''
    if (-not $native) { Write-Line 'Note: cannot see which window is in front, so that check is skipped.' }
    $workspace = ''
    if ($env:LOCALAPPDATA) { $workspace = [IO.Path]::Combine($env:LOCALAPPDATA, 'Real', 'workspace') }
    $state = New-CloserState $workspace
    $provider = New-WindowsProvider
    Add-Log $state (& $provider.Now) "started, version $($CL.Version)"
    while ($true) {
      try { Invoke-CloserRound $state $provider } catch { Write-Line "error: $($_.Exception.Message)" }
      Start-Sleep -Milliseconds $CL.LoopMs
    }
  } finally {
    $mutex.ReleaseMutex()
    $mutex.Dispose()
  }
}

if ($env:CHURN_CLOSER_TEST -ne '1') { Start-Closer }
