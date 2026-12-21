######################################################################################
## CARD SCRIPT: "Play.CityShield"   CITY SHIELD  (11 13 2026)
## Streaks fall on six city blocks; your bursts stop them. Spark's concept and level
## numbers (LIB_SPARK/arcade/out/11_City_Shield), script corrected by Claude.
## CONTROLS  arrows: move the aiming cross    Space: fire a burst there    Escape: pause
## UNDER A MENU  that has "shots on" (Menu Screen Maker): the cross is at the mouse, a shot goes up from the nearest block to each
##           clicked word (Game.OnMenuAim, Game.OnMenuShot; ENGINE_CONTRACT.md). In the game itself nothing changes.
## RULES     a burst grows for a second and destroys every streak inside it. Bursts
##           are counted: each level gives so many. A streak that lands takes its city
##           block. Survive the level's streaks to move on; no blocks left ends the
##           game. 5 levels.
######################################################################################

global bPaused, bPlaying

local sCross, sAX, sAY, sCity, sStreak, sStreakN, sToCome, sNextAt, sBurst, sBurstN, sBursts
local sLevel, sScore, sSpeed, sRadius, sT, sOver, sWon, sTestKeys, sHUDWas, sSpaceWas

local sAimAt, sWordShot, sClickFire     -- under a menu: the place aimed at (x,y; empty: the player steers), shots at its words

constant kZ = 600
constant kLeft = -450
constant kRight = 450
constant kTop = -300
constant kGround = 270
constant kAimSpeed = 12

on Game.OnStart
   focus on nothing          -- arrow keys belong to the game, never to a menu or a field
   Camera.Reset
   Scene.ClearAll
   Particles.Clear
   HUD.Clear
   Collision.ClearRules
   put 0 into sScore
   put false into sOver
   put false into sWon
   put empty into sAimAt
   put empty into sWordShot
   put false into sClickFire
   put empty into sCity
   City.StartLevel 1
end Game.OnStart

-- Spark's table: streaks | streak speed | bursts allowed | burst radius
-- a level change through the loading screen (LIB_LOADING_SCREEN: burn, green text, the player first,
-- then the level draws in) when the host has it; else at once, as before. p1-13, 23 Nov 2026
on City.GoLevel pLevel
   if "LIB_LOADING" is among the lines of the stacksInUse then
      Loading.Go pLevel
   else
      City.StartLevel pLevel
   end if
end City.GoLevel

on City.StartLevel pLevel
   local tRow, tN
   put pLevel into sLevel
   put line pLevel of ("10,1.6,16,70" & cr & "14,2.0,20,65" & cr & "18,2.4,24,60" & cr & "22,2.8,27,55" & cr & "26,3.3,30,50") into tRow
   put item 1 of tRow into sToCome
   put item 2 of tRow into sSpeed
   put item 3 of tRow into sBursts
   put item 4 of tRow into sRadius
   City.WordShots true
   Scene.ClearAll
   -- what they look like: CityShield/Data/Scripts/Wireframe/<Kind_Name>/ (19 Dec 2026); here only how big
   Mesh.Define "City.Block", Mesh.Drawn("City.Block", 70, 40, 20)
   Mesh.Define "City.Streak", Mesh.Drawn("City.Streak", 6, 18, 6)
   Mesh.Define "City.Cross", Mesh.Drawn("City.Cross", 28, 4, 28)
   Mesh.Define "City.Burst", Mesh.Drawn("City.Burst", 20, 4, 20)
   -- the blocks still standing carry over from level to level
   repeat with tN = 1 to 6
      if pLevel = 1 then put true into sCity[tN]["up"]
      put (tN - 3.5) * 140 into sCity[tN]["x"]
      put empty into sCity[tN]["key"]
      if sCity[tN]["up"] then put Entity.Spawn("City.Block", sCity[tN]["x"], kGround - 20, kZ, "cyan") into sCity[tN]["key"]
   end repeat
   put empty into sStreak
   put 0 into sStreakN
   put empty into sBurst
   put 0 into sBurstN
   put 0 into sT
   put 30 into sNextAt
   put 0 into sAX
   put 0 into sAY
   put Entity.Spawn("City.Cross", 0, 0, kZ, "white") into sCross
   put empty into sHUDWas
end City.StartLevel

function City.Keys
   if sTestKeys is not empty then return sTestKeys
   return the keysDown
end City.Keys

on City.TestKeys pKeys
   put pKeys into sTestKeys
end City.TestKeys

-------------------------------------------------------------------- under a menu (s1-34, 21 Dec 2026)

-- the mouse over the menu, in pixels; empty: the player steers again
on Game.OnMenuAim pX, pY
   put City.AtScreen(pX, pY) into sAimAt
   if sAimAt is empty then put false into sClickFire
end Game.OnMenuAim

-- shoot the word there: from the nearest block that stands (none: from the middle of the ground)
on Game.OnMenuShot pX, pY, pId
   local tAt, tN, tFrom
   put City.AtScreen(pX, pY) into tAt
   if tAt is empty then
      dispatch "Menu.ShotLands" to me with pId
      exit Game.OnMenuShot
   end if
   put tAt into sAimAt
   repeat with tN = 1 to 6
      if not sCity[tN]["up"] then next repeat
      if tFrom is empty or abs(sCity[tN]["x"] - item 1 of tAt) < abs(tFrom - item 1 of tAt) then put sCity[tN]["x"] into tFrom
   end repeat
   if tFrom is empty then put 0 into tFrom
   City.WordShot tFrom, kGround - 45, tAt, pId
   Entity.SetPosition sCross, item 1 of tAt, item 2 of tAt, kZ
end Game.OnMenuShot

-- a click beside the words, while the mouse has the cross: a burst of the game's own there
on Game.OnClick pX, pY, pButton
   if sAimAt is not empty and pButton is 1 then put true into sClickFire
end Game.OnClick

-- the place on the game's level under a point of the screen (the camera looks straight at it: two known points tell)
function City.AtScreen pX, pY
   local tA, tB
   if pX is not a number or pY is not a number then return empty
   put Camera.WorldToScreen(0, 0, kZ) into tA
   put Camera.WorldToScreen(100, 100, kZ) into tB
   if tA is empty or tB is empty or item 1 of tA is item 1 of tB or item 2 of tA is item 2 of tB then return empty
   return (pX - item 1 of tA) * 100 / (item 1 of tB - item 1 of tA) & comma & (pY - item 2 of tA) * 100 / (item 2 of tB - item 2 of tA)
end City.AtScreen

-- a shot at a word: there after 4 to 10 steps, straight
on City.WordShot pFromX, pFromY, pAt, pId
   local tA, tN
   put max(4, min(10, round(sqrt((item 1 of pAt - pFromX) ^ 2 + (item 2 of pAt - pFromY) ^ 2) / 32))) into tN
   put pFromX into tA["x"]
   put pFromY into tA["y"]
   put (item 1 of pAt - pFromX) / tN into tA["vx"]
   put (item 2 of pAt - pFromY) / tN into tA["vy"]
   put tN into tA["steps"]
   put Entity.Spawn("City.Streak", pFromX, pFromY, kZ, "cyan") into tA["key"]
   Entity.SetRotation tA["key"], 0, 0, atan2(tA["vx"], - tA["vy"])
   put tA into sWordShot[pId]
   Sound.Play "PlayerLaser"
end City.WordShot

-- the shots at words, one step. pAll: a level begins, everything goes: they are there now
on City.WordShots pAll
   local tId, tKeys
   if the number of elements of sWordShot is 0 then exit City.WordShots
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
end City.WordShots

on Game.OnUpdate
   local tKeys, tSpace, tN, tB, tTo, tD, tDX, tDY, tR, tHit, tUp, tList, tHitSound, tHitCity
   put City.Keys() into tKeys
   put (32 is among the items of tKeys) into tSpace
   City.WordShots
   if sAimAt is not empty then Entity.SetPosition sCross, item 1 of sAimAt, item 2 of sAimAt, kZ
   if sOver then
      if tSpace and sSpaceWas is not true then
         put 0 into sScore
         put false into sOver
         put false into sWon
         City.GoLevel 1
      end if
      put tSpace into sSpaceWas
      exit Game.OnUpdate
   end if
   -- under a menu the mouse has the cross: no key moves it, a click fires, bursts are free, no streak takes a block
   if sAimAt is not empty then
      put empty into tKeys
      put sClickFire into tSpace
      put false into sClickFire
      if tSpace then add 1 to sBursts
   end if
   if (65361 is among the items of tKeys or 97 is among the items of tKeys) then subtract kAimSpeed from sAX
   if (65363 is among the items of tKeys or 100 is among the items of tKeys) then add kAimSpeed to sAX
   if (65362 is among the items of tKeys or 119 is among the items of tKeys) then subtract kAimSpeed from sAY
   if (65364 is among the items of tKeys or 115 is among the items of tKeys) then add kAimSpeed to sAY
   put max(kLeft, min(kRight, sAX)) into sAX
   put max(kTop, min(kGround - 60, sAY)) into sAY
   if sAimAt is not empty then
      -- also beyond where the keys can take it: the next key brings it back
      put item 1 of sAimAt into sAX
      put item 2 of sAimAt into sAY
   end if
   Entity.SetPosition sCross, sAX, sAY, kZ
   if tSpace and sSpaceWas is not true and sBursts > 0 then
      subtract 1 from sBursts
      add 1 to sBurstN
      put sAX into sBurst[sBurstN]["x"]
      put sAY into sBurst[sBurstN]["y"]
      put 0 into sBurst[sBurstN]["age"]
      Sound.Play "PlayerLaser"
      put Entity.Spawn("City.Burst", sAX, sAY, kZ, "orange") into sBurst[sBurstN]["key"]
      put empty into sHUDWas
   end if
   put tSpace into sSpaceWas
   add 1 to sT
   -- a new streak now and then, aimed at a block still standing
   if sToCome > 0 and sT >= sNextAt then
      put empty into tList
      repeat with tN = 1 to 6
         if sCity[tN]["up"] then put tN & cr after tList
      end repeat
      if tList is not empty then
         put line random(the number of lines of tList) of tList into tTo
         subtract 1 from sToCome
         add 1 to sStreakN
         put random(kRight - kLeft) + kLeft into sStreak[sStreakN]["x"]
         put kTop - 10 into sStreak[sStreakN]["y"]
         put tTo into sStreak[sStreakN]["to"]
         put sCity[tTo]["x"] - sStreak[sStreakN]["x"] into tDX
         put kGround - 20 - (kTop - 10) into tDY
         put sqrt(tDX * tDX + tDY * tDY) into tD
         put tDX / tD * sSpeed into sStreak[sStreakN]["vx"]
         put tDY / tD * sSpeed into sStreak[sStreakN]["vy"]
         put Entity.Spawn("City.Streak", sStreak[sStreakN]["x"], sStreak[sStreakN]["y"], kZ, "red") into sStreak[sStreakN]["key"]
         Sound.Play "Enemy"
         put sT + 25 + random(max(10, 70 - sLevel * 10)) into sNextAt
         put empty into sHUDWas
      end if
   end if
   -- bursts grow for 30 steps, then go
   repeat for each key tB in sBurst
      add 1 to sBurst[tB]["age"]
      if sBurst[tB]["age"] > 30 then
         Entity.Kill sBurst[tB]["key"]
         delete variable sBurst[tB]
      else if sBurst[tB]["age"] mod 6 = 0 then
         FX.Sparks sBurst[tB]["x"], sBurst[tB]["y"], kZ, 6, "orange"
      end if
   end repeat
   put false into tHitSound
   put false into tHitCity
   repeat for each key tN in sStreak
      add sStreak[tN]["vx"] to sStreak[tN]["x"]
      add sStreak[tN]["vy"] to sStreak[tN]["y"]
      Entity.SetPosition sStreak[tN]["key"], sStreak[tN]["x"], sStreak[tN]["y"], kZ
      put false into tHit
      repeat for each key tB in sBurst
         put sRadius * min(1, sBurst[tB]["age"] / 15) into tR
         put sStreak[tN]["x"] - sBurst[tB]["x"] into tDX
         put sStreak[tN]["y"] - sBurst[tB]["y"] into tDY
         if tDX * tDX + tDY * tDY <= tR * tR then
            put true into tHit
            add 25 to sScore
            put true into tHitSound
            FX.Sparks sStreak[tN]["x"], sStreak[tN]["y"], kZ, 8, "yellow"
            exit repeat
         end if
      end repeat
      if not tHit and sStreak[tN]["y"] >= kGround - 30 then
         put true into tHit
         put sStreak[tN]["to"] into tTo
         if sAimAt is not empty then
            FX.Sparks sStreak[tN]["x"], sStreak[tN]["y"], kZ, 6, "cyan"
         else if sCity[tTo]["up"] then
            put false into sCity[tTo]["up"]
            Entity.Kill sCity[tTo]["key"]
            FX.Sparks sCity[tTo]["x"], kGround - 20, kZ, 20, "red"
            put true into tHitCity
         end if
      end if
      if tHit then
         Entity.Kill sStreak[tN]["key"]
         delete variable sStreak[tN]
         put empty into sHUDWas
      end if
   end repeat
   if tHitSound then Sound.Play "Hit"
   if tHitCity then Sound.Play "Explode"
   put 0 into tUp
   repeat with tN = 1 to 6
      if sCity[tN]["up"] then add 1 to tUp
   end repeat
   if tUp = 0 then
      put true into sOver
      Sound.Play "Lose"
      put empty into sHUDWas
   else if sToCome <= 0 and the number of lines of the keys of sStreak = 0 then
      add tUp * 100 + sBursts * 5 to sScore
      if sLevel >= 5 then
         put true into sOver
         put true into sWon
         Sound.Play "Win"
         put empty into sHUDWas
      else
         Sound.Play "Warp"
         City.GoLevel sLevel + 1
      end if
   end if
   City.ShowHUD
end Game.OnUpdate

on City.ShowHUD
   local tWords
   put sLevel & "|" & sScore & "|" & sBursts & "|" & sToCome & "|" & sOver into tWords
   if tWords is sHUDWas then exit City.ShowHUD
   put tWords into sHUDWas
   HUD.Set "City.Score", "SCORE" && sScore && "  BURSTS" && sBursts && "  STREAKS TO COME" && sToCome && "  LEVEL" && sLevel, 20, 120, 14
   HUD.Remove "City.Msg"
   if sOver and sWon then
      HUD.Set "City.Msg", "THE CITY STANDS.  SPACE TO PLAY AGAIN", 210, 200, 16
   else if sOver then
      HUD.Set "City.Msg", "THE CITY IS GONE.  SPACE TO PLAY AGAIN", 210, 200, 16
   end if
end City.ShowHUD

function City.State
   local tN, tUp
   put 0 into tUp
   repeat with tN = 1 to 6
      if sCity[tN]["up"] then add 1 to tUp
   end repeat
   return sLevel & "|" & sScore & "|blocks " & tUp & "|bursts " & sBursts & "|to come " & sToCome & "|in the air " & the number of lines of the keys of sStreak & "|" & sOver
end City.State

on Game.OnStop
   HUD.Clear
end Game.OnStop

-- the arrows move you; a focused menu or field must never get them
on arrowKey pKey
end arrowKey
