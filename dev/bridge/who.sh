#!/bin/bash
# who.sh: every account that has connected with bridge v3 (out/hello/<Name>.txt), newest first
REPO=FlamingClaw/sab-bridge; now=$(date +%s)
for f in $(gh api "repos/$REPO/contents/out/hello" --jq '.[].name' 2>/dev/null); do
  body=$(gh api -H "Accept: application/vnd.github.raw" "repos/$REPO/contents/out/hello/$f")
  t=$(echo "$body" | sed -n 's/^time: //p'); job=$(echo "$body" | sed -n 's/.*job: //p')
  echo "$t ${f%.txt}  connected $(( (now - t) / 60 )) min ago  job ${job:0:8}  $(echo "$body" | sed -n 's/^executor: //p')"
done | sort -rn | cut -d' ' -f2-
