#!/usr/bin/env bash
# same_picture.sh GAME [GIT_REF] - hl-01: with Hiding off, the game draws the same picture as its script at GIT_REF (main)
cd "$(dirname "$0")/../../.." || exit 1
G="$1"; REF="${2:-main}"; T="$(mktemp -d)"
git -C LIB_GAMES show "$REF:Vibecode3D_Games/Vibecode3D_Play_$G.livecodescript" > "$T/old.livecodescript" || exit 1
new=$(HIDE_GAME=$G timeout 300 python3 -I OXT-BEYOND/tests/oxt_headless.py LIB_GAMES/tests/hiding/hiding_survey_headless.txt 2>&1 | grep '^picture0:')
old=$(HIDE_GAME=$G HIDE_SCRIPT="$T/old.livecodescript" timeout 300 python3 -I OXT-BEYOND/tests/oxt_headless.py LIB_GAMES/tests/hiding/hiding_survey_headless.txt 2>&1 | grep '^picture0:')
rm -rf "$T"
if [ -n "$new" ] && [ "$new" = "$old" ]; then echo "PASS $G: the same picture with Hiding off as at $REF"; else echo "FAIL $G: new [$new] old [$old]"; exit 1; fi
