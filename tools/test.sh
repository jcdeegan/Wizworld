#!/bin/zsh
# Plays the game by itself: every part, five at a time (JOBS=8 for more), then the frame rate on its own. Stops at once if the code does not compile.
# Usage: tools/test.sh /folder/for/pictures [parts...]     SAVE=/a/copy.save tools/test.sh folder old (or mine)   tries an older saved world
cd "${0:A:h}/../game"; out=${1:?folder}; shift; mkdir -p $out; G=/Applications/Godot.app/Contents/MacOS/Godot
$G --headless --path . --import > $out/import.log 2>&1
if grep -E "Parse Error|Compile Error|SHADER ERROR" -A2 $out/import.log; then exit 1; fi
run() { $G --path . --resolution 1280x720 --disable-vsync --max-fps ${FPS:-60} -- --tour=$out --part=$1 ${SAVE:+--save=$SAVE} > $out/$1.log 2>&1 & local pid=$!; for i in {1..60}; do sleep 1; grep -q "Failed to load script" $out/$1.log && { kill $pid; return 1; }; kill -0 $pid 2>/dev/null || return 0; done; echo "$1 took too long"; kill $pid; }
parts=($@); [[ -z $parts ]] && parts=(learn build magic pot brew night save hand wizard finish new beasts tame zoo map walk biomes1 biomes2 biomes3 fit worlds sites1 sites2 sites3 sites4 sail store birds crash faces hunt drown ride pets shroom nests1 nests2 nests3 spells1 spells2 spells3 spells4 farm goblin slide wares jars fishing stars tools runes sketch look look2 knacks couch stations steel photo flying limp wet dying air1 air2 air3 air4 air5 air6 air7 air8 air9 together duo1 duo2 duo3 duo4 duo5 duo6 duo7 duo8 way1 way2 way3 way4 way5 way6 way7 party1 party2 party3 party4 party5 party6 ossi hell1 hell2 hell3 hell4 hell5)
for p in $parts; do while (( ${#jobstates[(R)running*]} >= ${JOBS:-5} )); do sleep 0.3; done; run $p & done; wait
[[ $# == 0 ]] && { FPS=0 run speed; FPS=0 run fast; FPS=0 run hell6; parts+=(speed fast hell6); }
for p in $parts; do [[ -f $out/$p.log ]] && grep -vE "^Godot|^OpenGL|^$" $out/$p.log | head -120; done
