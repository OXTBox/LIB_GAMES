######################################################################################
## CARD SCRIPT: "Play.FireflyJar"   FIREFLY JAR  (12 23 2026)
## Catch fireflies in a jar before the lantern burns down. Written, started and checked entirely
## through the AI port of the downloaded Vibecode3D, by Claude.
## CONTROLS  Arrow keys or W A S D: move the jar    Space: play again    Escape: pause
## RULES     every firefly caught gives the lantern a little more light; a golden one gives more.
##           Each evening has more fireflies to catch, and they fly faster. 5 levels.
######################################################################################

global bPaused, bPlaying

local sJar, sX, sY, sFlies, sLeft, sLight, sScore, sLevel, sState, sSpaceWas, sTicks, sTestKeys

constant kZ = 500

on Game.OnStart
   focus on nothing
   Camera.Reset
   Scene.ClearAll
   Particles.Clear
   HUD.Clear
   Collision.ClearRules
   put 0 into sScore
   Jar.StartLevel 1
end Game.OnStart

on Jar.StartLevel pLevel
   local i, tGround
   put pLevel into sLevel
   Scene.ClearAll
   Mesh.Define "Jar.Glass", Mesh.Lathe("16,-34|24,-24|26,26|18,32", 10)
   Mesh.Define "Jar.Fly", Mesh.Sphere(7, 4, 6)
   Mesh.Define "Jar.Ground", Mesh.Grid(14, 10, 80)
   put Entity.Spawn("Jar.Ground", 0, 270, 700, "#1F5A3A") into tGround
   put 0 into sX
   put 100 into sY
   put Entity.Spawn("Jar.Glass", sX, sY, kZ, "#9FE8FF") into sJar
   put empty into sFlies
   put 6 + 2 * pLevel into sLeft
   repeat with i = 1 to sLeft
      put random(700) - 350 into sFlies[i]["x"]
      put random(380) - 250 into sFlies[i]["y"]
      put random(628) / 100 into sFlies[i]["a"]
      put (i mod 5 is 0) into sFlies[i]["gold"]
      put Entity.Spawn("Jar.Fly", sFlies[i]["x"], sFlies[i]["y"], kZ, "#C8FF4A") into sFlies[i]["id"]
      if sFlies[i]["gold"] then Entity.SetColor sFlies[i]["id"], "#FFC23A"
   end repeat
   put 100 into sLight
   put "play" into sState
   put 0 into sTicks
   Jar.HUD
end Jar.StartLevel

on Jar.HUD
   HUD.Set "jar1", "EVENING" && sLevel & "   CAUGHT" && sScore, 20, 20, 14
   HUD.Set "jar2", "LANTERN" && round(sLight) & "%   LEFT" && sLeft, 20, 42, 14
end Jar.HUD

function Jar.State
   return sState & "|level" && sLevel & "|left" && sLeft & "|light" && round(sLight) & "|score" && sScore & "|jar" && round(sX) & "," & round(sY)
end Jar.State

on Jar.TestKeys pKeys
   put pKeys into sTestKeys
end Jar.TestKeys

on Game.OnUpdate
   local tKeys, tSpace, tPress, i, tSpeed
   put the keysDown into tKeys
   if sTestKeys is not empty then put sTestKeys into tKeys
   put (32 is among the items of tKeys) into tSpace
   put (tSpace and sSpaceWas is not true) into tPress
   put tSpace into sSpaceWas
   if sState is not "play" then
      if tPress then
         HUD.Remove "jar3"
         if sState is "won" and sLevel < 5 then
            Jar.StartLevel sLevel + 1
         else
            put 0 into sScore
            Jar.StartLevel 1
         end if
      end if
      exit Game.OnUpdate
   end if
   add 1 to sTicks
   if 65361 is among the items of tKeys or 97 is among the items of tKeys then subtract 9 from sX
   if 65363 is among the items of tKeys or 100 is among the items of tKeys then add 9 to sX
   if 65362 is among the items of tKeys or 119 is among the items of tKeys then subtract 9 from sY
   if 65364 is among the items of tKeys or 115 is among the items of tKeys then add 9 to sY
   put max(-380, min(380, sX)) into sX
   put max(-250, min(230, sY)) into sY
   Entity.SetPosition sJar, sX, sY, kZ
   put 1.5 + 0.6 * sLevel into tSpeed
   repeat for each key i in sFlies
      add (random(60) - 30) / 100 to sFlies[i]["a"]
      add tSpeed * cos(sFlies[i]["a"]) to sFlies[i]["x"]
      add tSpeed * sin(sFlies[i]["a"]) to sFlies[i]["y"]
      if abs(sFlies[i]["x"]) > 370 then
         put max(-370, min(370, sFlies[i]["x"])) into sFlies[i]["x"]
         add 2 to sFlies[i]["a"]
      end if
      if sFlies[i]["y"] < -250 or sFlies[i]["y"] > 210 then
         put max(-250, min(210, sFlies[i]["y"])) into sFlies[i]["y"]
         add 2 to sFlies[i]["a"]
      end if
      Entity.SetPosition sFlies[i]["id"], sFlies[i]["x"], sFlies[i]["y"], kZ
      if abs(sFlies[i]["x"] - sX) < 28 and abs(sFlies[i]["y"] - sY) < 36 then
         FX.Sparks sFlies[i]["x"], sFlies[i]["y"], kZ, 6, "yellow"
         Sound.Play "Select"
         add 4 to sLight
         if sFlies[i]["gold"] then add 10 to sLight
         put min(100, sLight) into sLight
         add 1 to sScore
         subtract 1 from sLeft
         Entity.Kill sFlies[i]["id"]
         delete variable sFlies[i]
      end if
   end repeat
   subtract 0.09 + 0.015 * sLevel from sLight
   if sTicks mod 8 is 0 or sLeft is 0 then Jar.HUD
   if sLeft is 0 then
      put "won" into sState
      Sound.Play "Warp"
      HUD.Set "jar3", "ALL CAUGHT.  SPACE: NEXT EVENING", 270, 280, 18
   else if sLight <= 0 then
      put "dark" into sState
      HUD.Set "jar3", "THE LANTERN IS OUT.  SPACE: AGAIN", 270, 280, 18
   end if
end Game.OnUpdate
