# "Closer": a small Windows helper that ends Roblox windows so that Real opens them again
Facts (live, Dec 28): laptop Windows 11, user "dilly", six Roblox clients (RobloxPlayerBeta.exe) started by the executor
Real from an account group with a private server link. Real relaunches a client whose PROCESS is gone. game:Shutdown()
only goes back to Roblox's home screen (process stays, sometimes without a window), so nothing is relaunched.
Real gives scripts getpid() = the Windows process id. Script files live in %LOCALAPPDATA%\Real\workspace\ (all six share it).
A client can also hang at "Join Error (529)": no farm script ever loads there.
Folder: %LOCALAPPDATA%\Real\workspace\SAB\closer\  (either side creates it). All times: unix seconds, UTC. Files: "key=value" lines.
FARM writes
- alive_<pid>.txt every 10 s: pid, acct, t, state (ok | cut | off). "off" once when the farm is shut down by hand: leave that window alone.
- close_<pid>.txt: pid, acct, t, why = "end this process now".
- ..\team_reopen.txt "on=1 gb=8" = automatic mode is armed. ..\going_offline.txt "t=<unix> by=.." younger than 1200 s = the user is closing down.
HELPER writes
- helper.txt every 5 s: t, v. The farm only asks for a close while this is younger than 30 s.
- look.txt once a minute: one line per Roblox process: pid, acct, age, window yes/no, udp, tcp, private MB, working set MB, parent process name, state. NEVER command lines (they hold login tickets).
- log.txt: what it closed and why (last 200 lines).
HELPER rules
1. close request: not older than 120 s, the pid is RobloxPlayerBeta, the process started before t -> end it, delete the file. Stale or wrong ones: delete, log, do nothing.
2. stuck windows, only when armed and not closing down: a RobloxPlayerBeta older than 4 min without an alive file younger than 90 s, that has no game connection, while at least one account is alive (= key and internet work) and fewer than 6 accounts are alive -> end it. A process with a game connection is only ended when its own alive file says ok and is older than 10 min (frozen). Never state=off, never the window the user has in front.
3. Limits: at most 3 stuck closes in 15 min and 6 an hour; when 2 stuck closes in a row did not raise the number of live accounts within 5 min: pause rule 2 for an hour and say so.
It touches nothing except RobloxPlayerBeta processes, needs no admin rights, no internet, installs nothing.
