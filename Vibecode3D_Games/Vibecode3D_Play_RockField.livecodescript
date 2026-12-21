######################################################################################
## CARD SCRIPT: "Play.RockField"   ROCK FIELD  (11 13 2026)
## A ship among drifting rocks. Spark's concept and level numbers
## (LIB_SPARK/arcade/out/06_Rock_Field), script corrected by Claude.
## CONTROLS  Left/Right arrows: turn    Up: thrust    Space: fire    Escape: pause
## UNDER A MENU  that has "shots on" (Menu Screen Maker): the ship aims at the mouse and shoots the clicked words
##           (Game.OnMenuAim, Game.OnMenuShot; ENGINE_CONTRACT.md). In the game itself nothing changes.
## RULES     a shot splits a big rock into small ones; small ones vanish. Everything
##           that leaves one edge comes back on the other. A rock on the ship costs a
##           life; three lives. Clear the field to move on. 5 levels.
######################################################################################

global bPaused, bPlaying

local sShip, sX, sY, sVX, sVY, sA, sSafe, sFireWas
local sRock, sRockN, sShot, sShotN, sLevel, sLives, sScore, sSplit, sOver, sTestKeys, sHUDWas

local sAimAt, sWordShot, sClickFire     -- under a menu: the place aimed at (x,y; empty: the player steers), shots at its words

constant kZ = 600
constant kLeft = -450
constant kRight = 450
constant kTop = -300
constant kBottom = 300
constant kTurn = 0.11
constant kThrust = 0.35
constant kShotSpeed = 14

on Game.OnStart
   focus on nothing          -- arrow keys belong to the game, never to a menu or a field
   Camera.Reset
   Scene.ClearAll
   Particles.Clear
   HUD.Clear
   Collision.ClearRules
   put 3 into sLives
   put 0 into sScore
   put false into sOver
   put empty into sAimAt
   put empty into sWordShot
   put false into sClickFire
   Rock.StartLevel 1
end Game.OnStart

-- Spark's table: big rocks | rock speed | small rocks per split
-- a level change through the loading screen (LIB_LOADING_SCREEN: burn, green text, the player first,
-- then the level draws in) when the host has it; else at once, as before. p1-13, 23 Nov 2026
on Rock.GoLevel pLevel
   if "LIB_LOADING" is among the lines of the stacksInUse then
      Loading.Go pLevel
   else
      Rock.StartLevel pLevel
   end if
end Rock.GoLevel

on Rock.StartLevel pLevel
   local tRow, tN, tA
   put pLevel into sLevel
   put line pLevel of ("3,1.5,2" & cr & "4,1.9,2" & cr & "5,2.3,2" & cr & "5,2.7,3" & cr & "6,3.2,3") into tRow
   put item 3 of tRow into sSplit
   Rock.WordShots true
   Scene.ClearAll
   -- what they look like: RockField/Data/Scripts/Wireframe/<Kind_Name>/ (19 Dec 2026); here only how big
   Mesh.Define "Rock.Ship", Mesh.Drawn("Rock.Ship", 28, 30, 28)
   Mesh.Define "Rock.Big", Mesh.Drawn("Rock.Big", 80, 20, 80)
   Mesh.Define "Rock.Small", Mesh.Drawn("Rock.Small", 36, 14, 36)
   Mesh.Define "Rock.Shot", Mesh.Drawn("Rock.Shot", 5, 5, 5)
   put empty into sRock
   put 0 into sRockN
   repeat with tN = 1 to item 1 of tRow
      -- big rocks start on a ring, away from the ship
      put tN * 6.283 / item 1 of tRow + pLevel into tA
      Rock.Add true, cos(tA) * 300, sin(tA) * 220, item 2 of tRow
   end repeat
   put empty into sShot
   put 0 into sShotN
   put 0 into sX
   put 0 into sY
   put 0 into sVX
   put 0 into sVY
   put 0 into sA
   put 60 into sSafe
   put Entity.Spawn("Rock.Ship", 0, 0, kZ, "white") into sShip
   put empty into sHUDWas
end Rock.StartLevel

on Rock.Add pBig, pX, pY, pSpeed
   local tA
   add 1 to sRockN
   put random(628) / 100 into tA
   put pBig into sRock[sRockN]["big"]
   put pX into sRock[sRockN]["x"]
   put pY into sRock[sRockN]["y"]
   put cos(tA) * pSpeed into sRock[sRockN]["vx"]
   put sin(tA) * pSpeed into sRock[sRockN]["vy"]
   put pSpeed into sRock[sRockN]["speed"]
   if pBig then
      put Entity.Spawn("Rock.Big", pX, pY, kZ, "orange") into sRock[sRockN]["key"]
   else
      put Entity.Spawn("Rock.Small", pX, pY, kZ, "yellow") into sRock[sRockN]["key"]
   end if
   Entity.SetRotationSpeed sRock[sRockN]["key"], 0, 0, (random(7) - 4) * 0.01
end Rock.Add

function Rock.Wrap pV, pLow, pHigh
   if pV < pLow then return pV + (pHigh - pLow)
   if pV > pHigh then return pV - (pHigh - pLow)
   return pV
end Rock.Wrap

function Rock.Keys
   if sTestKeys is not empty then return sTestKeys
   return the keysDown
end Rock.Keys

on Rock.TestKeys pKeys
   put pKeys into sTestKeys
end Rock.TestKeys

-------------------------------------------------------------------- under a menu (s1-30, 21 Dec 2026)

-- the mouse over the menu, in pixels; empty: the player steers again
on Game.OnMenuAim pX, pY
   put Rock.AtScreen(pX, pY) into sAimAt
   if sAimAt is empty then put false into sClickFire
end Game.OnMenuAim

-- shoot the word there: the nose turns to it at once, the shot flies straight and is there after 4 to 10 steps
on Game.OnMenuShot pX, pY, pId
   local tAt, tA, tN, tFromX, tFromY
   put Rock.AtScreen(pX, pY) into tAt
   if tAt is empty then
      dispatch "Menu.ShotLands" to me with pId
      exit Game.OnMenuShot
   end if
   put tAt into sAimAt
   put Rock.AngleTo(tAt) into sA
   put sX + sin(sA) * 20 into tFromX
   put sY - cos(sA) * 20 into tFromY
   put max(4, min(10, round(sqrt((item 1 of tAt - tFromX) ^ 2 + (item 2 of tAt - tFromY) ^ 2) / 32))) into tN
   put tFromX into tA["x"]
   put tFromY into tA["y"]
   put (item 1 of tAt - tFromX) / tN into tA["vx"]
   put (item 2 of tAt - tFromY) / tN into tA["vy"]
   put tN into tA["steps"]
   put Entity.Spawn("Rock.Shot", tFromX, tFromY, kZ, "cyan") into tA["key"]
   put tA into sWordShot[pId]
   Entity.SetRotation sShip, 0, 0, sA
   Sound.Play "PlayerLaser"
end Game.OnMenuShot

-- a click beside the words, while the ship aims: a shot of the game's own, at the rocks
on Game.OnClick pX, pY, pButton
   if sAimAt is not empty and pButton is 1 then put true into sClickFire
end Game.OnClick

-- the place on the ship's level under a point of the screen (the camera looks straight at it: two known points tell)
function Rock.AtScreen pX, pY
   local tA, tB
   if pX is not a number or pY is not a number then return empty
   put Camera.WorldToScreen(0, 0, kZ) into tA
   put Camera.WorldToScreen(100, 100, kZ) into tB
   if tA is empty or tB is empty or item 1 of tA is item 1 of tB or item 2 of tA is item 2 of tB then return empty
   return (pX - item 1 of tA) * 100 / (item 1 of tB - item 1 of tA) & comma & (pY - item 2 of tA) * 100 / (item 2 of tB - item 2 of tA)
end Rock.AtScreen

-- the ship's angle toward a place; on top of it: as it is
function Rock.AngleTo pAt
   local dx, dy
   put item 1 of pAt - sX into dx
   put item 2 of pAt - sY into dy
   if dx * dx + dy * dy < 16 then return sA
   return atan2(dx, - dy)
end Rock.AngleTo

-- the shots at words, one step. pAll: a level begins, everything goes: they are there now
on Rock.WordShots pAll
   local tId, tKeys
   if the number of elements of sWordShot is 0 then exit Rock.WordShots
   put the keys of sWordShot into tKeys
   repeat for each line tId in tKeys
      add sWordShot[tId]["vx"] to sWordShot[tId]["x"]
      add sWordShot[tId]["vy"] to sWordShot[tId]["y"]
      subtract 1 from sWordShot[tId]["steps"]
      if sWordShot[tId]["steps"] > 0 and pAll is not true then
         Entity.SetPosition sWordShot[tId]["key"], sWordShot[tId]["x"], sWordShot[tId]["y"], kZ
         next repeat
      end if
      if pAll is not true then FX.Sparks sWordShot[tId]["x"], sWordShot[tId]["y"], kZ, 12, "yellow"
      Entity.Kill sWordShot[tId]["key"]
      delete variable sWordShot[tId]
      dispatch "Menu.ShotLands" to me with tId
   end repeat
end Rock.WordShots

on Game.OnUpdate
   local tKeys, tFire, tN, tS, tR, tHit, tK, tHitSound, tBigSound, tTurn
   put Rock.Keys() into tKeys
   Rock.WordShots
   if sAimAt is not empty then
      -- the nose follows the mouse, the short way round
      put Rock.AngleTo(sAimAt) - sA into tTurn
      put tTurn - 6.283185 * round(tTurn / 6.283185) into tTurn
      add max(-0.4, min(0.4, tTurn)) to sA
      if sOver then Entity.SetRotation sShip, 0, 0, sA
   end if
   if sOver then
      if 32 is among the items of tKeys and sFireWas is not true then
         put 3 into sLives
         put 0 into sScore
         put false into sOver
         Rock.GoLevel 1
      end if
      put (32 is among the items of tKeys) into sFireWas
      exit Game.OnUpdate
   end if
   -- under a menu the mouse has the ship: no key steers it, a click fires, and no rock hurts it
   if sAimAt is not empty then
      put empty into tKeys
      if sClickFire then put 32 into tKeys
      put false into sClickFire
      put max(2, sSafe) into sSafe
   end if
   -- the ship: its nose points along (sin a, -cos a); up the screen at a = 0
   if (65361 is among the items of tKeys or 97 is among the items of tKeys) then subtract kTurn from sA
   if (65363 is among the items of tKeys or 100 is among the items of tKeys) then add kTurn to sA
   if (65362 is among the items of tKeys or 119 is among the items of tKeys) then
      add sin(sA) * kThrust to sVX
      subtract cos(sA) * kThrust from sVY
   end if
   put sVX * 0.99 into sVX
   put sVY * 0.99 into sVY
   put Rock.Wrap(sX + sVX, kLeft, kRight) into sX
   put Rock.Wrap(sY + sVY, kTop, kBottom) into sY
   Entity.SetPosition sShip, sX, sY, kZ
   Entity.SetRotation sShip, 0, 0, sA
   put (32 is among the items of tKeys) into tFire
   if tFire and sFireWas is not true and the number of lines of the keys of sShot < 4 then
      add 1 to sShotN
      put sX + sin(sA) * 20 into sShot[sShotN]["x"]
      put sY - cos(sA) * 20 into sShot[sShotN]["y"]
      put sin(sA) * kShotSpeed into sShot[sShotN]["vx"]
      put -cos(sA) * kShotSpeed into sShot[sShotN]["vy"]
      put 40 into sShot[sShotN]["life"]
      Sound.Play "PlayerLaser"
      put Entity.Spawn("Rock.Shot", sShot[sShotN]["x"], sShot[sShotN]["y"], kZ, "cyan") into sShot[sShotN]["key"]
   end if
   put tFire into sFireWas
   -- rocks drift
   repeat for each key tN in sRock
      put Rock.Wrap(sRock[tN]["x"] + sRock[tN]["vx"], kLeft, kRight) into sRock[tN]["x"]
      put Rock.Wrap(sRock[tN]["y"] + sRock[tN]["vy"], kTop, kBottom) into sRock[tN]["y"]
      Entity.SetPosition sRock[tN]["key"], sRock[tN]["x"], sRock[tN]["y"], kZ
   end repeat
   -- shots fly, and split what they meet
   put false into tHitSound
   put false into tBigSound
   repeat for each key tS in sShot
      put Rock.Wrap(sShot[tS]["x"] + sShot[tS]["vx"], kLeft, kRight) into sShot[tS]["x"]
      put Rock.Wrap(sShot[tS]["y"] + sShot[tS]["vy"], kTop, kBottom) into sShot[tS]["y"]
      subtract 1 from sShot[tS]["life"]
      Entity.SetPosition sShot[tS]["key"], sShot[tS]["x"], sShot[tS]["y"], kZ
      put false into tHit
      repeat for each key tN in sRock
         put 20 into tR
         if sRock[tN]["big"] then put 42 into tR
         if abs(sShot[tS]["x"] - sRock[tN]["x"]) <= tR and abs(sShot[tS]["y"] - sRock[tN]["y"]) <= tR then
            put true into tHit
            put true into tHitSound
            FX.Sparks sRock[tN]["x"], sRock[tN]["y"], kZ, 8, "orange"
            if sRock[tN]["big"] then
               add 20 to sScore
               put true into tBigSound
               repeat with tK = 1 to sSplit
                  Rock.Add false, sRock[tN]["x"], sRock[tN]["y"], sRock[tN]["speed"] * 1.5
               end repeat
            else
               add 50 to sScore
            end if
            Entity.Kill sRock[tN]["key"]
            delete variable sRock[tN]
            put empty into sHUDWas
            exit repeat
         end if
      end repeat
      if tHit or sShot[tS]["life"] <= 0 then
         Entity.Kill sShot[tS]["key"]
         delete variable sShot[tS]
      end if
   end repeat
   if tHitSound then Sound.Play "Hit"
   if tBigSound then Sound.Play "Explode"
   -- a rock on the ship (not in the first two seconds after a start)
   if sSafe > 0 then
      subtract 1 from sSafe
   else
      repeat for each key tN in sRock
         put 26 into tR
         if sRock[tN]["big"] then put 48 into tR
         if abs(sX - sRock[tN]["x"]) <= tR and abs(sY - sRock[tN]["y"]) <= tR then
            subtract 1 from sLives
            FX.Sparks sX, sY, kZ, 16, "red"
            put 0 into sX
            put 0 into sY
            put 0 into sVX
            put 0 into sVY
            put 60 into sSafe
            put empty into sHUDWas
            Sound.Play "PlayerCrash"
            if sLives <= 0 then put true into sOver
            if sLives <= 0 then Sound.Play "Lose"
            exit repeat
         end if
      end repeat
   end if
   if the number of lines of the keys of sRock = 0 then
      if sLevel >= 5 then
         put true into sOver
         put empty into sHUDWas
         Sound.Play "Win"
      else
         Sound.Play "Warp"
         Rock.GoLevel sLevel + 1
      end if
   end if
   Rock.ShowHUD
end Game.OnUpdate

on Rock.ShowHUD
   local tWords
   put sLevel & "|" & sLives & "|" & sScore & "|" & sOver into tWords
   if tWords is sHUDWas then exit Rock.ShowHUD
   put tWords into sHUDWas
   HUD.Set "Rock.Score", "SCORE" && sScore && "  LIVES" && sLives && "  LEVEL" && sLevel, 20, 120, 14
   HUD.Remove "Rock.Msg"
   if sOver and sLives > 0 then
      HUD.Set "Rock.Msg", "THE FIELD IS CLEAR.  SPACE TO PLAY AGAIN", 200, 300, 16
   else if sOver then
      HUD.Set "Rock.Msg", "GAME OVER.  SPACE TO PLAY AGAIN", 250, 300, 16
   end if
end Rock.ShowHUD

function Rock.State
   return sLevel & "|" & sLives & "|" & sScore & "|rocks " & the number of lines of the keys of sRock & "|ship " & round(sX) & "," & round(sY) & "|" & sOver
end Rock.State

on Game.OnStop
   HUD.Clear
end Game.OnStop

-- the arrows move you; a focused menu or field must never get them
on arrowKey pKey
end arrowKey
