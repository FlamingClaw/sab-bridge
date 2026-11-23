#!/bin/bash
# ping.sh <maxSeconds>: resend a ping until the game answers
T0=$(date +%s); MAX=${1:-1500}
while [ $(( $(date +%s) - T0 )) -lt $MAX ]; do
  echo 'print("alive", workspace:GetServerTimeNow(), game.JobId, getgenv().SAB and getgenv().SAB.VERSION, getgenv().SAB and getgenv().SAB.S.running, getgenv().SABMON and "mon" or "nomon")' > c_ping.lua
  out=$(./br.sh c_ping.lua 100 2>&1)
  if echo "$out" | grep -q "alive"; then echo "$out"; ./get.sh out/hello.txt | head -6; exit 0; fi
done
echo "NO ANSWER for $MAX s"; ./get.sh out/hello.txt | head -6
