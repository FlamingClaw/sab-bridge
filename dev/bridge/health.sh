#!/bin/bash
# reads the farm's own health file (team.lua T.beatTick) without running anything in the game; exit 1 = stale or a problem
t=$(gh api -H "Accept: application/vnd.github.raw" repos/FlamingClaw/sab-bridge/contents/out/health.txt) || { echo "no health file"; exit 1; }
at=$(echo "$t" | head -1 | grep -oE 't=[0-9]+' | cut -c3-); age=$(( ($(date +%s) - ${at:-0}) / 60 ))
[ $age -gt 20 ] && { echo "STALE: last report $age min ago - all accounts, the laptop or the net are down"; echo "$t"; exit 1; }
echo "$t"; echo "(report $age min old)"; ! echo "$t" | grep -q '^! '
