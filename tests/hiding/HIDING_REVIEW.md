# hl-01 Hiding review (21 Dec 2026)

The owner, 17 Dec: "couldn't actually see any differences in the back face modes, except on the SimpleTest1 game, so most
likely every map with a building needs a review for the hidden line removal."

## Why Hiding did nothing in most games
Hiding (gCullMode 1 back faces, 2 whole things behind a solid, 3 hidden lines) works only with **faces**, and only
**closed** ones (every edge shared by two faces). In XT the engine tests faces; in xRay the bench fills each closed part
in the background colour and the depth buffer hides what is behind it. A shape drawn only as lines (Mesh.AddLine, a
"lines" list) has nothing to hide with, in either engine.

The survey (`hiding_survey.sh`, every game in Vibecode3D_Games, started with no window, 30 steps, one frame drawn in
each mode) found the big building games drew their buildings as **lines only**:
DeadDays (154 of 155 objects), MeadowMarsh (145 of 145), uDead (walls), BlockCityHustle (28 of 30), FareDash (20 of 22).
First table: `survey_table_2026-12-21.txt` (raw: `survey_raw_2026-12-21.txt`).

## What changed (branches `hiding-review`)
| where | what |
|---|---|
| LIB_EDITOR `iGame3D_XT/Tools/v3d_buildings` | `Bld.Hull`: every building made from a name is a closed solid (walls, ground, a lid or the gable's slopes and ends); `Bld.Box` (steeple tower, plant room) gets its six faces. The faces run along lines the shell already drew, so with Hiding off the picture is the same. Covers DeadDays, MeadowMarsh and the iGame3D XT editor. |
| Vibecode3D engine source (Engine 1, XT) | `Mesh.CullLinesOnFaces`: a wire line lying on a flat convex face of a closed part (a window or a floor line on a wall) turns with that face. Without it a house's far windows still showed through its front in XT. xRay did not need it (its fill hides them). |
| xt3D bridge | `vibe_engine_xt3d` regenerated from that source (make_vibe_xt3d.py). |
| LIB_GAMES BlockCityHustle, FareDash | `Hust.AddBox` / `Fare.AddBox` add the box's six faces along its twelve lines: blocks, cars, booths are closed boxes. |
| LIB_GAMES uDead | The solid wall boxes of uDead_CullTest (`uDead.BuildSolids`), shown instead of the wire walls while the player's Hiding is 1-3, swapped back when off, also during play. No keys, no number line (those stay in uDead_CullTest). |

## Measured (no window, OXT-Beyond engine; points drawn, ms for one frame)
| game | mode 0 | mode 1 | mode 2 | mode 3 |
|---|---|---|---|---|
| DeadDays | 7744 pts 41 ms | 6388 38 ms | 5100 42 ms | 3920 96 ms |
| MeadowMarsh (4 houses in view) | 8644 44 ms | 8224 47 ms | 8224 46 ms | 7804 56 ms |
| BlockCityHustle | 3216 11 ms | 2380 11 ms | 2380 12 ms | 2064 67 ms |
| FareDash | 3408 11 ms | 2492 10 ms | 2492 11 ms | 2296 72 ms |
| one house alone (test) | 336 | 96 | 96 | 96 |

Mode 1 costs nothing; mode 3 (hidden lines, pure xTalk arithmetic) costs a lot in XT on busy scenes, as measured in
November. In xRay hidden lines cost ~1-1.5 ms.

## Tests (all pass, both engines unless said)
- `LIB_EDITOR/tests/hiding_buildings_headless.txt`: all 63 building names closed with hiding faces; Hiding off draws the
  same lines as the old tool (OLD_BLD); a box behind a house is hidden in 2 and 3; mode 1 halves the house and draws
  nothing new.
- `xt3D_Raylib_Livecode_Bridge/tests/hiding_buildings_bench_headless.txt`: xRay fills every kind of building (stand-in
  xt3d_ calls count the triangles), a gable house 16 triangles, an open grid none.
- `LIB_GAMES/tests/hiding/same_picture.sh GAME` / `--tool GAME`: with Hiding off the game draws the same segments as its
  script (or the building tool) on main, fixed random seed: BlockCityHustle, FareDash, uDead, DeadDays, MeadowMarsh pass.
  Shown able to fail: a broken copy of the tool gives another fingerprint.
- `LIB_GAMES/tests/hiding/udead_solid_walls_headless.txt`: wire walls when off, solid when on, back when off again; every
  solid chunk closed, those in sight 112 -> 64 points with back faces hidden.
- Every game again after the change: `survey_table_after_2026-12-21.txt` (the random seed is fixed since; the first table
  had none, so some games show other objects). Games other than the five: the same numbers with the old and the new engine
  (checked on CoastRoad, DodgeTunnel, BigBallOfVectors, VectorBlobApocalypse with $HIDE_ENGINE): the new rule only
  touches lines lying on closed faces.
- t116 (uDead robot run), t37, t51, t66 (editor, building tool), t70 on the five games: pass.
- Older ones: t54 culling passes; pick_games / shape_games on DeadDays and MeadowMarsh: no failures. t55 culling demo
  passes (seen but not drawn 0). t34 throws on main as well (ISSUES 0011); t56 too (ISSUES 0072: its stack was removed).

## Owner's answer (21 Dec, evening): City Editor, VectorMap, Hunter and Canyon stay as they are. Merged and pushed.

## Left as it is (not built)
- **LIB_CITY / City Editor**: buildings are 8 edges with no footprint on purpose (speed: the cost follows points), all
  buildings of a height band in one mesh. Closed boxes would add the footprint lines and a big one-time table. Worth it?
- **LIB_VectorMap**: made by Python (make_vectormap.py), not in the game folder; not looked at.
- **Open sheets**: Hunter's terrain, Canyon's walls (10 open meshes), Simple_Test1's floor: open surfaces hide nothing
  by design. An engine rule "open faces hide too" was not built: no building needed it.
- **Lines-only games with no buildings**: SquadBuggy, EagleDive, MeadowMarsh's ground, props and figures, DeadDays' props
  and doors (Bld.P* parts are flat frames on the walls). They do not change with Hiding.
- **CorridorLab, Thrmnlra**: draw without scene objects (raycaster, text): nothing for Hiding.
- **TabletopRacers**: mode 3 takes 120 ms a frame (10 ms off): worth a look if he uses Hiding there.
- Not seen in a real window. The Python window played DeadDays at mode 3 (no errors; houses without their far sides).
