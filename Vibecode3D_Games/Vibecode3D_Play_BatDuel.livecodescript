######################################################################################
## CARD SCRIPT: "Play.BatDuel"   BAT DUEL  (11 13 2026)
## Two bats and a ball. You hold the left edge, the computer the right. Spark's concept
## and level numbers (LIB_SPARK/arcade/out/01_Bat_Duel), script corrected by Claude.
## CONTROLS  Up/Down arrows: move your bat    Space: serve    Escape: pause
## UNDER A MENU  that has "shots on" (Menu Screen Maker): your bat follows the mouse and throws a ball at each clicked word
##           (Game.OnMenuAim, Game.OnMenuShot; ENGINE_CONTRACT.md). In the game itself nothing changes.
## RULES     the ball bounces off the top, the bottom and the bats; where it meets a
##           bat sets its angle. Past a bat is a point. First to the level's points
##           wins the level; lose a level and you play it again. 5 levels.
######################################################################################

global bPaused, bPlaying

local sBatL, sBatR, sBall, sLY, sRY, sBX, sBY, sDX, sDY, sServe
local sLevel, sYou, sCpu, sSpeed, sCpuSpeed, sBatH, sToWin, sOver, sTestKeys, sHUDWas

local sAimAt, sWordShot, sClickFire     -- under a menu: the place aimed at (x,y; empty: the player steers), shots at its words
local sServeT                               -- under a menu: steps the ball has waited

constant kZ = 600
constant kLeft = -450
constant kRight = 450
constant kTop = -300
constant kBottom = 300
constant kBatX = 420
constant kBatSpeed = 11

on Game.OnStart
   Camera.Reset
   Scene.ClearAll
   Particles.Clear
   HUD.Clear
   Collision.ClearRules
   put false into sOver
   put empty into sAimAt
   put empty into sWordShot
   put false into sClickFire
   put 0 into sServeT
   Duel.StartLevel 1
end Game.OnStart

-- Spark's table: ball speed | computer bat speed | bat height | points to win
-- a level change through the loading screen (LIB_LOADING_SCREEN: burn, green text, the player first,
-- then the level draws in) when the host has it; else at once, as before. p1-13, 23 Nov 2026
on Duel.GoLevel pLevel
   if "LIB_LOADING" is among the lines of the stacksInUse then
      Loading.Go pLevel
   else
      Duel.StartLevel pLevel
   end if
end Duel.GoLevel

on Duel.StartLevel pLevel
   local tRow
   put pLevel into sLevel
   put line pLevel of ("7,4,120,3" & cr & "8,5,110,3" & cr & "9,6,100,4" & cr & "10,7,90,4" & cr & "12,8.5,80,5") into tRow
   put item 1 of tRow into sSpeed
   put item 2 of tRow into sCpuSpeed
   put item 3 of tRow into sBatH
   put item 4 of tRow into sToWin
   put 0 into sYou
   put 0 into sCpu
   Duel.WordShots true
   Scene.ClearAll
   -- what they look like: BatDuel/Data/Scripts/Wireframe/<Kind_Name>/ (19 Dec 2026); the sizes are the rules' own
   Mesh.Define "Duel.Bat", Mesh.Drawn("Duel.Bat", 14, sBatH, 14)
   Mesh.Define "Duel.Ball", Mesh.Drawn("Duel.Ball", 16, 16, 16)
   Mesh.Define "Duel.Edge", Mesh.Drawn("Duel.Edge", kRight - kLeft, 4, 4)
   get Entity.Spawn("Duel.Edge", 0, kTop - 10, kZ, "#2E6F8E")
   get Entity.Spawn("Duel.Edge", 0, kBottom + 10, kZ, "#2E6F8E")
   put 0 into sLY
   put 0 into sRY
   put Entity.Spawn("Duel.Bat", -kBatX, 0, kZ, "cyan") into sBatL
   put Entity.Spawn("Duel.Bat", kBatX, 0, kZ, "orange") into sBatR
   put Entity.Spawn("Duel.Ball", 0, 0, kZ, "white") into sBall
   Sound.Play "Warp"
   Duel.Serve 1
end Duel.StartLevel

-- the ball waits in the middle until Space; pDir: 1 toward the computer, -1 toward you
on Duel.Serve pDir
   put 0 into sBX
   put 0 into sBY
   put sSpeed * pDir into sDX
   put (random(5) - 3) * 1.2 into sDY
   put true into sServe
   put 0 into sServeT
   put empty into sHUDWas
end Duel.Serve

function Duel.Keys
   if sTestKeys is not empty then return sTestKeys
   return the keysDown
end Duel.Keys

on Duel.TestKeys pKeys
   put pKeys into sTestKeys
end Duel.TestKeys

-------------------------------------------------------------------- under a menu (s1-34, 21 Dec 2026)

-- the mouse over the menu, in pixels; empty: the player steers again
on Game.OnMenuAim pX, pY
   put Duel.AtScreen(pX, pY) into sAimAt
   if sAimAt is empty then put false into sClickFire
end Game.OnMenuAim

-- shoot the word there: the bat is level with it at once (as far as it can go) and throws a ball
on Game.OnMenuShot pX, pY, pId
   local tAt
   put Duel.AtScreen(pX, pY) into tAt
   if tAt is empty then
      dispatch "Menu.ShotLands" to me with pId
      exit Game.OnMenuShot
   end if
   put tAt into sAimAt
   put max(kTop + sBatH / 2, min(kBottom - sBatH / 2, item 2 of tAt)) into sLY
   Entity.SetPosition sBatL, -kBatX, sLY, kZ
   Duel.WordShot 15 - kBatX, sLY, tAt, pId
end Game.OnMenuShot

-- a click beside the words, while the mouse has the bat: it serves a waiting ball
on Game.OnClick pX, pY, pButton
   if sAimAt is not empty and sServe and pButton is 1 then put true into sClickFire
end Game.OnClick

-- the place on the game's level under a point of the screen (the camera looks straight at it: two known points tell)
function Duel.AtScreen pX, pY
   local tA, tB
   if pX is not a number or pY is not a number then return empty
   put Camera.WorldToScreen(0, 0, kZ) into tA
   put Camera.WorldToScreen(100, 100, kZ) into tB
   if tA is empty or tB is empty or item 1 of tA is item 1 of tB or item 2 of tA is item 2 of tB then return empty
   return (pX - item 1 of tA) * 100 / (item 1 of tB - item 1 of tA) & comma & (pY - item 2 of tA) * 100 / (item 2 of tB - item 2 of tA)
end Duel.AtScreen

-- a shot at a word: there after 4 to 10 steps, straight
on Duel.WordShot pFromX, pFromY, pAt, pId
   local tA, tN
   put max(4, min(10, round(sqrt((item 1 of pAt - pFromX) ^ 2 + (item 2 of pAt - pFromY) ^ 2) / 32))) into tN
   put pFromX into tA["x"]
   put pFromY into tA["y"]
   put (item 1 of pAt - pFromX) / tN into tA["vx"]
   put (item 2 of pAt - pFromY) / tN into tA["vy"]
   put tN into tA["steps"]
   put Entity.Spawn("Duel.Ball", pFromX, pFromY, kZ, "cyan") into tA["key"]
   put tA into sWordShot[pId]
   Sound.Play "Throw"
end Duel.WordShot

-- the shots at words, one step. pAll: a level begins, everything goes: they are there now
on Duel.WordShots pAll
   local tId, tKeys
   if the number of elements of sWordShot is 0 then exit Duel.WordShots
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
end Duel.WordShots

on Game.OnUpdate
   local tKeys, tHalf, tAim, tAgain
   put Duel.Keys() into tKeys
   put sBatH / 2 into tHalf
   Duel.WordShots
   if sAimAt is not empty then
      -- under a menu the mouse has the bat, quicker than a key moves it; the ball is served by a click, or by itself after a second
      put (32 is among the items of tKeys) into tAgain
      put empty into tKeys
      add max(-4 * kBatSpeed, min(4 * kBatSpeed, item 2 of sAimAt - sLY)) to sLY
      if sServe then add 1 to sServeT
      if (sOver and tAgain) or (sServe and (sClickFire or sServeT > 30)) then put 32 into tKeys
      put false into sClickFire
   end if
   if 65362 is among the items of tKeys then subtract kBatSpeed from sLY
   if 65364 is among the items of tKeys then add kBatSpeed to sLY
   put max(kTop + tHalf, min(kBottom - tHalf, sLY)) into sLY
   Entity.SetPosition sBatL, -kBatX, sLY, kZ
   if sOver then
      if 32 is among the items of tKeys then
         put false into sOver
         Duel.GoLevel 1
      end if
      exit Game.OnUpdate
   end if
   if sServe then
      if 32 is among the items of tKeys then
         put false into sServe
         Sound.Play "Throw"
      end if
      Duel.ShowHUD
      exit Game.OnUpdate
   end if
   -- the computer follows the ball, only as fast as the level allows, and only when it comes
   put sBY into tAim
   if sDX < 0 then put 0 into tAim
   if tAim > sRY + 6 then add min(sCpuSpeed, tAim - sRY) to sRY
   if tAim < sRY - 6 then subtract min(sCpuSpeed, sRY - tAim) from sRY
   put max(kTop + tHalf, min(kBottom - tHalf, sRY)) into sRY
   Entity.SetPosition sBatR, kBatX, sRY, kZ
   -- the ball
   add sDX to sBX
   add sDY to sBY
   if sBY < kTop + 8 then
      put kTop + 8 into sBY
      put abs(sDY) into sDY
      Sound.Play "Bounce"
   end if
   if sBY > kBottom - 8 then
      put kBottom - 8 into sBY
      put -abs(sDY) into sDY
      Sound.Play "Bounce"
   end if
   if sDX < 0 and sBX <= -kBatX + 15 and sBX >= -kBatX - 12 and abs(sBY - sLY) <= tHalf + 8 then
      put abs(sDX) into sDX
      put (sBY - sLY) / tHalf * sSpeed * 0.9 into sDY
      FX.Sparks sBX, sBY, kZ, 5, "cyan"
      Sound.Play "Hit"
   end if
   if sDX > 0 and sBX >= kBatX - 15 and sBX <= kBatX + 12 and abs(sBY - sRY) <= tHalf + 8 then
      put -abs(sDX) into sDX
      put (sBY - sRY) / tHalf * sSpeed * 0.9 into sDY
      FX.Sparks sBX, sBY, kZ, 5, "orange"
      Sound.Play "Blip"
   end if
   Entity.SetPosition sBall, sBX, sBY, kZ
   if sBX > kRight + 20 then
      add 1 to sYou
      Sound.Play "Pickup"
      Duel.Point -1
   else if sBX < kLeft - 20 then
      if sAimAt is empty then add 1 to sCpu      -- under a menu nothing is lost
      Sound.Play "Hurt"
      Duel.Point 1
   end if
   Duel.ShowHUD
end Game.OnUpdate

on Duel.Point pDir
   if sYou >= sToWin then
      Sound.Play "Win"
      if sLevel >= 5 then
         put true into sOver
      else
         Duel.GoLevel sLevel + 1
      end if
   else if sCpu >= sToWin then
      Sound.Play "Lose"
      Duel.StartLevel sLevel
   else
      Duel.Serve pDir
   end if
   put empty into sHUDWas
end Duel.Point

on Duel.ShowHUD
   local tWords
   put sLevel & "|" & sYou & "|" & sCpu & "|" & sServe & "|" & sOver into tWords
   if tWords is sHUDWas then exit Duel.ShowHUD
   put tWords into sHUDWas
   HUD.Set "Duel.Score", "YOU" && sYou && "  COMPUTER" && sCpu && "  LEVEL" && sLevel && "  FIRST TO" && sToWin, 20, 120, 14
   HUD.Remove "Duel.Msg"
   if sOver then
      HUD.Set "Duel.Msg", "YOU WON ALL FIVE.  SPACE TO PLAY AGAIN", 200, 260, 16
   else if sServe then
      HUD.Set "Duel.Msg", "SPACE TO SERVE", 320, 260, 16
   end if
end Duel.ShowHUD

function Duel.State
   return sLevel & "|" & sYou & "|" & sCpu & "|" & round(sBX) & "," & round(sBY) & "|" & sServe & "|" & sOver
end Duel.State

on Game.OnStop
   HUD.Clear
end Game.OnStop

-- the arrows move you (read from the keysDown each frame); a focused menu or field must never get
-- them, nor the card navigation: Left would turn the play card away (ISSUES 0020, 23 Nov 2026)
on arrowKey pKey
end arrowKey
