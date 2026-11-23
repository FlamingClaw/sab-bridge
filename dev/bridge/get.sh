#!/bin/bash
# usage: get.sh <path in repo>   e.g. out/hello.txt
gh api -H "Accept: application/vnd.github.raw" "repos/FlamingClaw/sab-bridge/contents/$1"
