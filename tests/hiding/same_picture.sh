#!/usr/bin/env bash
# same_picture.sh GAME [GIT_REF]        - hl-01: with Hiding off, the game draws the same segments as its script at GIT_REF (main)
# same_picture.sh --tool GAME [GIT_REF] - the same, the game's script as it is, LIB_EDITOR's building tool at GIT_REF
cd "$(dirname "$0")/../../.." || exit 1
TOOL=""; [ "$1" = "--tool" ] && { TOOL=1; shift; }
G="$1"; REF="${2:-main}"; T="$(mktemp -d)"
R=LIB_GAMES/tests/hiding/hiding_survey_headless.txt
if [ -n "$TOOL" ]; then
  git -C LIB_EDITOR show "$REF:iGame3D_XT/Tools/v3d_buildings.livecodescript" > "$T/v3d_buildings.livecodescript" || exit 1
  old=$(HIDE_GAME=$G HIDE_BLD="$T/v3d_buildings.livecodescript" timeout 300 python3 -I OXT-BEYOND/tests/oxt_headless.py $R 2>&1 | grep '^picture0:')
  new=$(HIDE_GAME=$G HIDE_BLD="$PWD/LIB_EDITOR/iGame3D_XT/Tools/v3d_buildings.livecodescript" timeout 300 python3 -I OXT-BEYOND/tests/oxt_headless.py $R 2>&1 | grep '^picture0:')
else
  git -C LIB_GAMES show "$REF:Vibecode3D_Games/Vibecode3D_Play_$G.livecodescript" > "$T/old.livecodescript" || exit 1
  old=$(HIDE_GAME=$G HIDE_SCRIPT="$T/old.livecodescript" timeout 300 python3 -I OXT-BEYOND/tests/oxt_headless.py $R 2>&1 | grep '^picture0:')
  new=$(HIDE_GAME=$G timeout 300 python3 -I OXT-BEYOND/tests/oxt_headless.py $R 2>&1 | grep '^picture0:')
fi
rm -rf "$T"
if [ -n "$new" ] && [ "$new" = "$old" ]; then echo "PASS $G${TOOL:+ (building tool)}: the same picture with Hiding off as at $REF"; else echo "FAIL $G${TOOL:+ (building tool)}: new [$new] old [$old]"; exit 1; fi
