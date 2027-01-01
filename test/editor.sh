#!/usr/bin/env bash
# Opens this project in a real Defold editor on a hidden screen and works its dialogs with the keyboard.
# editor.sh <folder of Defold> <folder for pictures>
set -uo pipefail
defold=$1 out=$2 port=8181
export DISPLAY=:99
fail() { shot failed; echo "NOT OK: $1"; curl -s "http://localhost:$port/console" | tail -c 3000; exit 1; }
ok() { echo "  ok: $1"; }
shot() { import -window root "$out/$1.png"; }
open() { curl -s "http://localhost:$port/test/$1" > "$out/$1.txt" & sleep 4; }
# The field is the last thing above the buttons.
typed=0
keys() {
  local x y w h
  read -r x y w h <<< "$(xwininfo -id "$(xdotool getactivewindow)" | awk '/Absolute/ {printf "%s ", $NF} /Width|Height/ {printf "%s ", $NF}')"
  xdotool mousemove $((x + w / 2)) $((y + h - 135)) click 1; sleep 0.5; xdotool type --delay 30 "$1"; sleep 0.5; shot "typed-$((++typed))"
  # Enter stays in the field: the editor takes the text over and leaves the dialog open. So the button is clicked.
  xdotool mousemove $((x + w - 50)) $((y + h - 41)) mousedown 1; sleep 0.1; xdotool mouseup 1; sleep 4
}
sent() { grep -c "\"$1\"" sent.txt; }

Xvfb :99 -screen 0 1400x900x24 > /dev/null 2>&1 &
sleep 2; openbox > /dev/null 2>&1 &
"$defold/Defold" --port $port "$PWD/game.project" > "$out/editor.log" 2>&1 &
for _ in $(seq 1 60); do curl -sf "http://localhost:$port/test/ready" > /dev/null && break; sleep 3; done
shot editor
curl -sf "http://localhost:$port/test/ready" > /dev/null || fail "the editor script is loaded"
ok "the editor script is loaded"

open key; shot key; keys "wrong-key"; shot wrong-key
grep -q '"key":"wrong-key"' sent.txt || fail "the key is checked"
xdotool key Return; sleep 2
curl -s "http://localhost:$port/test/ask" > "$out/ask.txt" & sleep 4; shot key-again
keys "test-key"; shot ask
keys "Which Defold version added panes for editor scripts?"
for _ in $(seq 1 20); do ls automatio-answers/*.md > /dev/null 2>&1 && break; sleep 2; done
ls automatio-answers/*.md > /dev/null 2>&1 || fail "the answer is a file"
sleep 5; shot answer
ok "a wrong key is refused, the right one is kept, and the answer is a file"
[ "$(sent POST)" = 1 ] || fail "it was asked once"
grep POST sent.txt | grep -q "player.script" && fail "nothing of the project went along"
ok "only the question went along"

open file; shot file; keys "Does it move faster on a slow computer?"; sleep 12
[ "$(sent POST)" = 2 ] || fail "the second question was asked"
grep POST sent.txt | tail -1 | grep -q "acquire_input_focus" || fail "the file went along"
ok "the file goes along when it is asked for"
# The commands themselves, in the menu and in a code file.
xdotool mousemove 262 60 click 1; sleep 2; shot menu; xdotool mousemove 288 487 click 1; sleep 4; shot project
keys "What is Defold?"; sleep 12
[ "$(sent POST)" = 3 ] || fail "the command in the menu asks"
ok "the command in the menu works"
curl -s "http://localhost:$port/test/open" > "$out/open.txt"; sleep 4
xdotool mousemove 700 250 click 1; sleep 1; xdotool click 3; sleep 2; shot code-menu; xdotool mousemove 795 359 click 1; sleep 4; shot code
keys "What does dt mean?"; sleep 12
[ "$(sent POST)" = 4 ] || fail "the command in a code file asks"
grep POST sent.txt | tail -1 | grep -q "acquire_input_focus" || fail "the command in a code file sends the file"
ok "the command in a code file works"
xdotool mousemove 188 402 click 1; sleep 1; xdotool click 3; sleep 2; shot assets-menu; xdotool key Escape; sleep 1

grep -rq "test-key" . --include=* --exclude=sent.txt --exclude-dir=.git --exclude-dir=test --exclude-dir=.github && fail "the key is not in the project"
ok "the key is not in the project"
curl -s "http://localhost:$port/console" > "$out/console.json"
echo PASS
