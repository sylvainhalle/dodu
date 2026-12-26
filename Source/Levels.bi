'-----------------------------------------------------------------------------
'    Dodu, an old-school QuickBasic game
'    Copyright (C) 1994-2026  Sylvain Hall�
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

' Max height/width of a level
Const MAP_WIDTH% = 50
Const MAP_HEIGHT% = 50

' Width/height of a level square (px)
Const BLOCK_SIZE% = 11

' Symbols designating level tiles
Const TILE_NOTHING = " "
Const TILE_BLOCK_B = "@"
Const TILE_BLOCK_W = "#"
Const TILE_POLE = "!"
Const TILE_COOKIE = "c"
Const TILE_COFFEE = "f"
Const TILE_MITTENS = "m"
Const TILE_TUQUE = "t"
Const TILE_SNOW = "S"
Const TILE_SNOWSHOES = "h"
Const TILE_BEAR = "B"
Const TILE_WATER = "~"
Const TILE_ROPE = "$"
Const TILE_END = "x"
Const TILE_ENDALL = "X"
Const TILE_MARK = "^"
Const TILE_HOOK_ITEM = "?"
Const TILE_BLOCK_HOOK = "%"
Const TILE_BLOCK_HOOK_L = "<"
Const TILE_BLOCK_HOOK_R = ">"
Const TILE_BOOTS = "b"
Const TILE_ICE_CREAM = "i"
Const TILE_BLOCK_FRAGILE = "="
Const TILE_BLOCK_MELTING3 = "3"
Const TILE_BLOCK_MELTING2 = "2"
Const TILE_BLOCK_MELTING1 = "1"
Const TILE_BLOCK_MELTING3_COLD = "6"
Const TILE_BLOCK_MELTING2_COLD = "5"
Const TILE_BLOCK_MELTING1_COLD = "4"

Type Square
    col As Integer
    row As Integer
End Type

Type LevelMap
	MapId As String
	Section As Integer
    CutScene As Integer
    SongIndex As Integer
    Width As Integer
    Height As Integer
    Topo(MAP_WIDTH, MAP_HEIGHT) As String
    StartPoint As Square
    Background As Integer
    Foreground As Integer
    BackgroundParallax As Point
    BackgroundOffset As Point
    PanX As Integer
    PanY As Integer
    WithSun As Integer
End Type

'**
'* Sets the coordinates of a square.
'**
Declare Sub Square_Set (s As Square, col As Integer, row As Integer)

'**
'* Determines if the coordinates of a square correspond to a valid location
'* in the level map.
'**
Declare Function Square_IsValid% (s As Square)

'**
'* Returns a printable representation "[col,row]" of a square (for debugging).
'**
Declare Function Square_ToString$ (s As Square)

'**
'* Returns TRUE if either of the player's feet, at level position lp, rests
'* on a snow square.
'**
Declare Function IsPlayerInSnow (lp As Point, l As LevelMap)

'**
'* Returns TRUE if a block is under the sun's rays.
'**
Declare Function IsInSun (col As Integer, row As Integer, m As LevelMap)

'**
'* Converts the coordinate of a square in the level map to the x,y
'* coordinates of the image buffer (representing the top-left corner of the
'* corresponding box.
'**
Declare Sub Square_ToPoint (s As Square, p As Point)

Const SLOPE_NONE% = 0
Const SLOPE_C% = 1
Const SLOPE_L% = 2
Const SLOPE_R% = 3

'**
'* Finds the square containing the goal (pole) in level l and stores it in s.
'* s is left unchanged if the level has no goal.
'**
Declare Sub Level_GoalSquare(l As LevelMap, s As Square)

'**
'* Returns TRUE if the square (col, row) of level l contains the goal (pole).
'**
Declare Function IsGoalAt (col As Integer, row As Integer, l As LevelMap)

'**
'* Returns TRUE if the square (col, row) of level l is empty.
'**
Declare Function IsEmptyAt (col As Integer, row As Integer, l As LevelMap)

'**
'* Returns TRUE if the square (col, row) of level l contains something solid
'* to stand on (black block, white block or snow).
'**
Declare Function IsBlockAt (col As Integer, row As Integer, l As LevelMap)

'**
'* Returns TRUE if the square (col, row) of level l contains an ice block.
'**
Declare Function IsIceBlockAt (col As Integer, row As Integer, l As LevelMap)

'**
'* Returns TRUE if the square (col, row) of level l contains a rope.
'**
Declare Function IsRopeAt (col As Integer, row As Integer, l As LevelMap)

'**
'* Returns TRUE if the square (col, row) of level l contains a white
'* (movable) block.
'**
Declare Function IsWhiteBlockAt (col As Integer, row As Integer, l As LevelMap)

'**
'* Returns TRUE if the square (col, row) of level l blocks the player from
'* walking (a block, snow or the pole).
'**
Declare Function IsObstacleAt (col As Integer, row As Integer, l As LevelMap)

'**
'* Returns TRUE if the square (col, row) of level l contains a cookie.
'**
Declare Function IsCookieAt (col As Integer, row As Integer, l As LevelMap)

'**
'* Returns TRUE if the square (col, row) of level l contains a coffee.
'**
Declare Function IsCoffeeAt (col As Integer, row As Integer, l As LevelMap)

'**
'* Returns TRUE if the square (col, row) of level l contains mittens.
'**
Declare Function IsMittenAt (col As Integer, row As Integer, l As LevelMap)

'**
'* Returns TRUE if the square (col, row) of level l contains a tuque.
'**
Declare Function IsTuqueAt (col As Integer, row As Integer, l As LevelMap)

'**
'* Returns TRUE if the square (col, row) of level l contains snow.
'**
Declare Function IsSnowAt (col As Integer, row As Integer, l As LevelMap)

'**
'* Returns the shape of the snow at square (col, row): SLOPE_C if it is
'* flanked on both sides, SLOPE_L or SLOPE_R if open on one side,
'* SLOPE_NONE otherwise.
'**
Declare Function GetSnowSlopeAt (col As Integer, row As Integer, m As LevelMap)

Declare Function SunOcclusionY (m As LevelMap, col As Integer)

Declare Function CanMelt% (col As Integer, row As Integer, l As LevelMap)

'**
'* Reads the next level from the DATA statements into l (background,
'* foreground, cut scene, song, parallax and map rows). Returns TRUE when
'* this was the last level (map terminated by TILE_ENDALL).
'**
Declare Sub LoadLevel (mapid As String, l As LevelMap)

'**
'* Loads all levels from the LevelData DATA block into the Levels array.
'**
Declare Sub LoadLevels ()

'**
'* Prints the map of level m on the text screen (for debugging).
'**
Declare Sub PrintLevel (m As LevelMap)

'**
'* Prints the map of level m at the console (if enabled).
'**
Declare Sub PrintLevelConsole (m As LevelMap)

' --------------------------
' Level loading
' --------------------------
Dim Shared Levels(42) As LevelMap

' Index in Levels() of the level being played (or edited)
Dim Shared CurrentLevel As Integer

' The (absolute) position of the Sun in the window
Dim Shared SunPosition As Point

Dim Shared Maps(42) As LevelMap
Dim Shared GameSections(24) As GameSection

Type GameSection
    Name As String
    Music As Integer
    Cutscene As Integer
    FirstLevel As Integer
    LastLevel As Integer
    Backgrounds(2) As Integer
    WithSun As Integer
End Type

Declare Function FindMap% (levelId As String)

Declare Sub LoadSections ()

Dim Shared NumLevels As Integer, NumSections As Integer, NumMaps As Integer
Let NumLevels = -1
Let NumSections = -1
Let NumMaps = -1
