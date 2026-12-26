'-----------------------------------------------------------------------------
'    Dodu, an old-school QuickBasic game
'    Copyright (C) 1994-2026  Sylvain Hallé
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

' Declarations shared by the game (Dodu.bas) and the level editor (Editor.bas).
' A global used by one of these modules is declared in that module, so that
' both programs always have it. The images and sounds are loaded separately, by
' including Assets.bi once the video mode and screen dimensions are known.

' Frame rate
Const FPS% = 25

' Number of screen pixels per frame Dodu moves when walking on normal ground
Const WALKING_SPEED# = 1

' The order matters: a type must be defined before a Declare mentions it
'$Include:'Utils.bi'
'$Include:'Ticker.bi'
'$Include:'Sprites.bi'
'$Include:'Levels.bi'
'$Include:'LevelMaps.bi'
'$Include:'Geometry.bi'
'$Include:'Gameplay.bi'
'$Include:'Fonts.bi'
'$Include:'Keyboard.bi'
'$Include:'Sounds.bi'
'$Include:'Passwords.bi'
