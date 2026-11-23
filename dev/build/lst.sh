#!/bin/bash
# normalised instruction + constant listing (no names, no addresses, no line numbers)
texluac -l -l -s -o /dev/null "$1" | sed -E 's/0x[0-9a-f]+//g; s/^(\s+[0-9]+)\s+\[[0-9]+\]/\1/; s/;.*$//' | awk '
/^(main|function) </ { sub(/<[^>]*>/, "<>"); print; mode="code"; next }
/^(constants|locals|upvalues) / { mode=$1; if (mode=="constants") print; next }
mode=="code" || mode=="constants" { print }'
