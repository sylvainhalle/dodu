'-----------------------------------------------------------------------------
'    Dodu, an old-school QuickBasic game
'    Copyright (C) 1994-2026  Sylvain Hall…
'
'    This program is free software: you can redistribute it and/or modify
'    it under the terms of the GNU General Public License as published by
'    the Free Software Foundation, either version 3 of the License, or
'    (at your option) any later version.
'
'    This program is distributed in the hope that it will be useful,
'    but WITHOUT ANY WARRANTY; without even the implied warranty of
'    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
'    GNU General Public License for more details.
'
'    You should have received a copy of the GNU General Public License
'    along with this program.  If not, see <https://www.gnu.org/licenses/>.
'-----------------------------------------------------------------------------
' :mode=qb64:indentSize=4:tabWidth=4:encoding=windows-1252:

' Threshold to enable block holding/dropping (px)
Const CLIMB_THRESHOLD% = 1
Const TAKE_THRESHOLD% = 5
Const DROP_THRESHOLD% = 5
Const UNCLIMB_THRESHOLD% = 5

Const SLIP_AMOUNT% = 1

'**
'* The number of pixels of a block that need to be covered by
'* the Sun for it to melt.
Const SUN_THRESHOLD% = 5

'**
'* The maximum horizontal distance (in px) between the player and the Sun.
'* The Sun moves towards the player past this threshold.
Const SUN_DISTANCE% = 30

' Number of frames between ticks of the thermometer...

' ...during normal gameplay
Const THERMO_TICK_NORMAL% = 100

' ...when Dodu wears a tuque
Const THERMO_TICK_NORMAL_TUQUE% = 150

' ...when Dodu holds a block
Const THERMO_TICK_FAST% = 35

' ...when Dodu holds a block with mittens
Const THERMO_TICK_FAST_MITTENS% = 70

' ...?
Const THERMO_TICK_STEPS% = 10

' --------------------------
' Player
' --------------------------

Type Player
    LevPos As Point
    IsWalking As Integer
    HasBlock As Integer
    IsClimbing As Integer
    IsFalling As Integer
    IsPanting As Integer
    IsLooking As Integer
    IsThrowing As Integer
    IsReclaiming As Integer
    ToLeft As Integer
    Temp As Integer ' 0 to 10
    ThermoTick As Ticker
    ThermoFlash As Integer
    HasMittens As Integer
    HasTuque As Integer
    HasBoots As Integer
    HasBackpack As Integer ' 0: none, 1: empty, 2: rope
    InSnow As Integer
    SlipTick As Ticker
    SlipDir As Integer
End Type

' Game state
Dim Shared Dodu As Player, DoduPast As Player

' Array of tickers keeping track of melting blocks
Dim Shared MeltingTickers(MAP_HEIGHT, MAP_WIDTH) As Ticker

'**
'* Removes the block at square p from the map and gives it to the player.
'**
Declare Sub TakeBlock (m As LevelMap, p As Square)

'**
'* Removes the tuque at square p from the map and gives it to the player.
'* The tuque slows down the thermometer when the player carries no block.
'**
Declare Sub TakeTuque(m As LevelMap, p As Square)

'**
'* Removes the mittens at square p from the map and gives them to the player.
'* The mittens slow down the thermometer when the player carries a block.
'**
Declare Sub TakeMittens (m As LevelMap, p As Square)

'**
'* Removes the cookie at square p from the map and raises the player's
'* temperature by 5 (capped at 10).
'**
Declare Sub TakeCookie (m As LevelMap, p As Square)

'**
'* Removes the coffee at square p from the map and raises the player's
'* temperature by 7 (capped at 10).
'**
Declare Sub TakeCoffee (m As LevelMap, p As Square)

'**
'* Removes the hook at square p from the map and changes the player's
'* status accordingly.
'**
Declare Sub TakeRope (m As LevelMap, p As Square)

'**
'* Removes the boots at square p from the map and changes the player's
'* status accordingly.
'**
Declare Sub TakeBoots (m As LevelMap, p As Square)

'**
'* Puts the animated sprite for the rope being deployed.
'**
Declare Sub ThrowRope (m As LevelMap, p As Square, flipped As Integer)

'**
'* Puts the sprites for the deployed rope in the given
'* square.
'**
Declare Sub DeployRope (m As LevelMap, p As Square)

'**
'* Pulls back the rope attached to the hook block at square hook_p, towards
'* the player standing on square feet_p.
'**
Declare Sub PullRope (m As LevelMap, hook_p As Square, feet_p As Square, flipped As Integer)

'**
'* Resets a player to its initial state: full temperature, no block,
'* not moving, and stopped thermometer/slip tickers.
'**
Declare Sub Player_Reset (p As Player)

'**
'* Returns TRUE if any of the state flags that affect the player's sprite
'* (walking, panting, looking, block, mittens, tuque, snow) differ between
'* p_now and p_past.
'**
Declare Function PlayerChanged (p_now As Player, p_past As Player)
