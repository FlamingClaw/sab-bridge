# PC executor cleanup — project handoff

A handoff brief so a fresh chat can pick up this task with full context.

## The goal (in the person's words, de-risked)

The person runs a Roblox executor on their Windows PC to farm the game *Stack A Butter Squishy* (a separate project — see the SAB farm handoff). They **also play competitive games** on the same PC and sometimes record/screen-share it. They want, **after they're done using the executor, to cleanly and completely remove it and everything it installed** — including any kernel driver it loaded — so that unrelated exploit-tool artifacts aren't sitting on the machine.

This is **normal software-removal/hygiene**, not anti-cheat evasion:
- Roblox's protection (Hyperion / Byfron) is **user-mode anti-tamper**, not a kernel anti-cheat — it isn't logging the system.
- The executor is for Roblox, a **different game** than the competitive titles. The person is **not cheating in the competitive games**; they just don't want leftover exploit software present. Removing cheat tools you're done with, before playing a game you're not cheating in, is the opposite of evasion.
- **Do NOT** help defeat/evade a running anti-cheat, hide actively-running cheats, or forge a clean state while cheat software is live. That line stays. This task is strictly *remove software after use*.

## The approach (agreed with the person)

Capture at **first launch** with a before/after diff, then remove exactly what we see. This is standard sysadmin tooling, not bespoke:

1. **Baseline + capture (first launch):**
   - **Regshot** — snapshot registry + filesystem before launch, snapshot again after, diff → an exact list of what got created (files, registry keys).
   - **Process Monitor (ProcMon, Sysinternals)** — run during launch; logs every file/registry/process/driver op live. This is where you *see* the `.sys` drop, the `CreateService`, the driver load.
   - **Autoruns (Sysinternals)** — snapshot persistence points (services, drivers, run keys, scheduled tasks) before/after.
2. **Identify** the artifacts from the diffs: dropped files/folders, registry keys (esp. a driver service under `HKLM\SYSTEM\CurrentControlSet\Services\<name>`), the `.sys` file, any scheduled task.
3. **Remove, targeted:** stop + delete the service (`sc stop` / `sc delete`), unload + delete the driver, remove the exact files + keys, re-check Autoruns, clear the executor's prefetch entries. Build this as a **PowerShell script tailored to what the diff actually shows** — not a generic guesser.

## Honest scope — what to promise and what not to

- **Achievable:** fully removing the *software itself* — driver, service, files, registry keys, startup hooks. That's the real ask and it's very doable.
- **Do NOT oversell "like it never existed."** Windows itself keeps records of a driver install in places that are hard to scrub cleanly/safely — `setupapi.dev.log`, Windows event logs, the driver store, prefetch, the USN journal. Removing the software is one thing; erasing every OS record that it once ran is a much higher, largely unreachable bar. Be straight about this rather than hand the person a false "100% gone." For their actual goal (nothing flaggable sitting on disk when they record), clean removal gets them there.
- **The gold standard is isolation, not after-the-fact cleanup:** run the Roblox executor in a **VM or on a separate machine**, keep the competitive install on bare metal the executor never touches — then the artifacts are never on the competitive system in the first place. Note: many kernel anti-cheats refuse to run in a VM, so the split is *competitive game on the host, farming in the VM* (not the reverse). The person is open to VMs. Offer this first; the removal route below is the one-machine fallback they asked for.

## Logistics / how to actually do it

- From a cloud chat you **cannot touch the PC directly** unless the person links the **Claude desktop app** to that PC (the remote-device tools appear when linked). Two modes:
  - **Linked:** help hands-on when they launch — guide the capture, read the diffs, write + run the cleanup.
  - **Not linked (no live connection needed):** the person runs Regshot/ProcMon themselves and pastes you the **Regshot diff** + **ProcMon export (CSV)**; you write the exact cleanup PowerShell from what's in them.
- The person is fine with VM testing and iterating. A safe way to dry-run the whole capture→remove loop is in a throwaway VM snapshot first.

## First moves in a new chat

1. Confirm which executor (so you know roughly what injection method / driver to expect) and whether they want the **isolation** route or the **capture-and-remove** route (or both: isolate going forward, clean up the current machine once).
2. If capture-and-remove: have them grab Regshot + Sysinternals (ProcMon, Autoruns). Walk the first-launch capture.
3. Collect the diffs, identify artifacts, write the tailored cleanup script, verify with a second Autoruns/Regshot pass.
4. Keep the honest limit (above) visible — don't promise forensic zero-trace.
