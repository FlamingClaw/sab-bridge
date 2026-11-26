#!/bin/bash
# usage: br.sh <file.lua|-> [timeout_seconds] [to]
#   to = all (default) | name1,name2   -> which accounts run it (bridge v3)
# prints every account's result. v4: several accounts -> one out/<id>/ALL.txt (posts ALL.<post>.txt, saved
# under /home/claude/bridge/out/<id>/); v3: out/<id>/<Name>.txt; v2: out/<id>.txt
REPO=FlamingClaw/sab-bridge
# its own clone: every send hard-resets it to origin/main (this one used to be the working copy, and
# uncommitted dev/ work was lost to it - Nov 26)
D=/home/claude/sab-bridge-chan
[ -d $D/.git ] || git clone -q --depth=1 https://github.com/$REPO.git $D
SRC="$1"; T="${2:-90}"; TO="${3:-all}"
id=$(date +%s%3N)
tmp=$(mktemp); { echo "--id:$id"; echo "--to:$TO"; if [ "$SRC" = "-" ]; then cat; else cat "$SRC"; fi; } > "$tmp"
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
echo "sent #$id to $TO, waiting up to ${T}s..." >&2
O=/home/claude/bridge/out/$id; mkdir -p $O
want=""; [ "$TO" != "all" ] && want=$(echo "$TO" | tr ',' '\n' | sed 's/ //g' | tr 'A-Z' 'a-z' | sort -u)
end=$((SECONDS + T)); lastn=-1; stable=0
while [ $SECONDS -lt $end ]; do
  listing=$(gh api "repos/$REPO/contents/out/$id" --jq '.[].name' 2>/dev/null)
  if echo "$listing" | grep -qE '^ALL(_[A-Za-z0-9_]+)?\.txt$'; then   # bridge v4: combined file(s), one per PC
    fetchall() { for f in $(gh api "repos/$REPO/contents/out/$id" --jq '.[].name' 2>/dev/null | grep -E '^ALL(_[A-Za-z0-9_]+)?(\..+)?\.txt$'); do
      gh api -H "Accept: application/vnd.github.raw" "repos/$REPO/contents/out/$id/$f" > $O/$f 2>/dev/null; done
      cat $O/ALL*.txt 2>/dev/null | grep -v '^$' > /dev/null; ls $O/ALL*.txt 2>/dev/null | grep -E '/ALL(_[A-Za-z0-9_]+)?\.txt$' | xargs cat > $O/combined.txt 2>/dev/null; }
    fetchall
    if [ -n "$want" ]; then   # wait for every named account (a collector re-sends when a late one lands)
      while [ $SECONDS -lt $end ]; do
        have=$(grep -oE "^#$id [A-Za-z0-9_]+" $O/combined.txt | awk '{print tolower($2)}' | sort -u)
        [ -z "$(comm -23 <(echo "$want") <(echo "$have"))" ] && break
        sleep 4; fetchall
      done
    else
      n1=$(grep -c "^#$id " $O/combined.txt); sleep 12; fetchall; n2=$(grep -c "^#$id " $O/combined.txt)
      while [ "$n2" -gt "$n1" ] && [ $SECONDS -lt $end ]; do n1=$n2; sleep 8; fetchall; n2=$(grep -c "^#$id " $O/combined.txt); done
    fi
    cat $O/combined.txt; echo; exit 0
  fi
  names=$(echo "$listing" | grep -E '^[A-Za-z0-9_]+\.txt$' | grep -v '^ALL' | sed 's/\.txt$//')
  legacy=0; [ -z "$names" ] && gh api "repos/$REPO/contents/out/$id.txt" >/dev/null 2>&1 && legacy=1
  if [ $legacy = 1 ]; then
    gh api -H "Accept: application/vnd.github.raw" "repos/$REPO/contents/out/$id.txt" | tee $O/legacy.txt; exit 0
  fi
  n=$(echo "$names" | grep -c . )
  done_=0
  if [ -n "$want" ]; then
    have=$(echo "$names" | tr 'A-Z' 'a-z' | sort -u)
    [ -z "$(comm -23 <(echo "$want") <(echo "$have"))" ] && done_=1
  elif [ $n -gt 0 ]; then
    if [ $n = $lastn ]; then stable=$((stable+1)); else stable=0; fi
    [ $stable -ge 3 ] && done_=1   # nobody new for ~9s after the first answer
  fi
  lastn=$n
  if [ $done_ = 1 ]; then
    for nm in $names; do
      gh api -H "Accept: application/vnd.github.raw" "repos/$REPO/contents/out/$id/$nm.txt" > $O/$nm.txt 2>/dev/null
      cat $O/$nm.txt; echo
    done
    exit 0
  fi
  timeout 3 tail -f /dev/null 2>/dev/null
done
echo "TIMEOUT after ${T}s. answered: ${names:-nobody}"; for nm in $names; do gh api -H "Accept: application/vnd.github.raw" "repos/$REPO/contents/out/$id/$nm.txt"; echo; done; exit 2
