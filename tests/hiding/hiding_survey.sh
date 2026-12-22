#!/usr/bin/env bash
# hiding_survey.sh [GAME ...] - hl-01: what Hiding does to each game (no window, 4 games at a time)
cd "$(dirname "$0")/../../.." || exit 1
[ $# -gt 0 ] || set -- $(ls LIB_GAMES/Vibecode3D_Games/Vibecode3D_Play_*.livecodescript | sed 's/.*Vibecode3D_Play_//;s/\.livecodescript$//')
printf '%s\n' "$@" | xargs -P 4 -I{} sh -c 'o=$(HIDE_GAME={} timeout 300 python3 -I OXT-BEYOND/tests/oxt_headless.py LIB_GAMES/tests/hiding/hiding_survey_headless.txt 2>&1); printf "#### %s\n%s\n" {} "$o"'
