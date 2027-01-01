#!/usr/bin/env bash
# Takes this library into an empty project, as the README says, and looks whether the editor has the commands.
# library.sh <folder of Defold> <folder for pictures> <address of the archive>
set -uo pipefail
defold=$1 out=$2 port=8182
export DISPLAY=:98
project=$(mktemp -d)
printf '[project]\ntitle = Empty\ndependencies#0 = %s\n' "$3" > "$project/game.project"
cp test/routes.lua "$project/routes.editor_script"
Xvfb :98 -screen 0 1400x900x24 > /dev/null 2>&1 &
sleep 2; openbox > /dev/null 2>&1 &
"$defold/Defold" --port $port "$project/game.project" > "$out/library.log" 2>&1 &
for _ in $(seq 1 40); do curl -s "http://localhost:$port/console" > /dev/null && break; sleep 3; done
sleep 10; xdotool mousemove 262 60 click 1; sleep 2; xdotool mousemove 283 241 click 1 # Project, Fetch Libraries
for _ in $(seq 1 20); do curl -sf "http://localhost:$port/test/ready" > /dev/null && break; sleep 3; done
xdotool mousemove 262 60 click 1; sleep 2; import -window root "$out/library.png"
curl -sf "http://localhost:$port/test/ready" || { echo "NOT OK: the library works in another project"; exit 1; }
echo "  ok: the library works in another project"
