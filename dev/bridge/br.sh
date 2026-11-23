#!/bin/bash
# usage: br.sh <file.lua|-> [timeout_seconds]   -> sends a command to the game, waits for its output
REPO=FlamingClaw/sab-bridge; D=/home/claude/sab-bridge
SRC="$1"; T="${2:-90}"
id=$(date +%s%3N)
tmp=$(mktemp); { echo "--id:$id"; if [ "$SRC" = "-" ]; then cat; else cat "$SRC"; fi; } > "$tmp"
ok=0
for a in 1 2 3 4; do
  git -C $D fetch -q --depth=1 origin main 2>/dev/null && git -C $D reset -q --hard origin/main
  cp "$tmp" $D/cmd.lua
  git -C $D add cmd.lua
  git -C $D -c user.name=Claude -c user.email=noreply@anthropic.com commit -q -m "cmd $id" >/dev/null
  if git -C $D -c push.negotiate=true push -q origin HEAD:main 2>/dev/null; then ok=1; break; fi
done
rm -f "$tmp"
[ $ok = 1 ] || { echo "push failed"; exit 1; }
echo "sent #$id, waiting up to ${T}s..." >&2
mkdir -p /home/claude/bridge/out
end=$((SECONDS + T))
while [ $SECONDS -lt $end ]; do
  if gh api -H "Accept: application/vnd.github.raw" "repos/$REPO/contents/out/$id.txt" > /home/claude/bridge/out/$id.txt 2>/dev/null; then
    cat /home/claude/bridge/out/$id.txt; exit 0
  fi
  timeout 3 tail -f /dev/null 2>/dev/null
done
echo "TIMEOUT: no output for #$id (is the game open with the bridge running?)"; exit 2
