#!/bin/bash
# watch.sh <monId> <maxSeconds>: poll the in-game monitor; exit (waking Claude) on anything new and notable
ID=$1; MAX=${2:-900}; T0=$(date +%s)
SEEN=/home/claude/bridge/seen_$ID.txt; touch $SEEN
while true; do
  ./get.sh out/${ID}_mon.txt > /tmp/mon_now.txt 2>/dev/null
  posted=$(grep -o "^posted [0-9.]*" /tmp/mon_now.txt | awk '{print int($2)}')
  nowt=$(date +%s)
  new=$(sed -n '/^--- events ---/,/^posted/p' /tmp/mon_now.txt | grep -v "^---\|^posted" | grep -vxFf $SEEN)
  if [ -n "$new" ]; then echo "$new" >> $SEEN; fi
  hot=$(echo "$new" | grep -E "PHASE|ADMIN|SHOWER|DISCOVERED|BEST BUTTER|INDEX ROW|ATTR (Money|Wax|Glaze|Speed|Luck|Sale|Weather)|ERROR" | grep -v "^$")
  if grep -q "FARM NOT LOADED" /tmp/mon_now.txt; then hot="$hot
FARM NOT LOADED"; fi
  if [ -n "$posted" ] && [ $((nowt - posted)) -gt 240 ]; then hot="$hot
MONITOR STALE ($((nowt - posted)) s since last post - rejoin/shutdown?)"; fi
  if [ -n "$(echo "$hot" | tr -d '[:space:]')" ] || [ $((nowt - T0)) -gt $MAX ]; then
    echo "=== NEW ==="; echo "$hot"; echo "=== SNAPSHOT ==="; sed -n '1,/^--- events ---/p' /tmp/mon_now.txt | tail -32
    exit 0
  fi
  sleep 45
done
