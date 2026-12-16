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

' ---------------------
' Backgrounds
' ---------------------
Dim Shared Backgrounds(24) As SpriteSequence
SpriteSequence_InitEmbedded Backgrounds(0), ImgDir$ + "/backgrounds/Blue_1.png",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded Backgrounds(1), ImgDir$ + "/backgrounds/Blue_2.png",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded Backgrounds(2), ImgDir$ + "/backgrounds/Cards.png",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded Backgrounds(3), ImgDir$ + "/backgrounds/Cyan_1.png",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded Backgrounds(4), ImgDir$ + "/backgrounds/Cyan_2.png",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded Backgrounds(5), ImgDir$ + "/backgrounds/Snow_1_stacked.png", 20, 4, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded Backgrounds(6), ImgDir$ + "/backgrounds/Pizza_1.png", 1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded Backgrounds(7), ImgDir$ + "/backgrounds/Pizza_2.png", 1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded Backgrounds(8), ImgDir$ + "/backgrounds/Digits.png", 22, 14, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded Backgrounds(9), ImgDir$ + "/backgrounds/Snow_2b.png", 1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded Backgrounds(10), ImgDir$ + "/backgrounds/Editor.png", 1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded Backgrounds(11), ImgDir$ + "/backgrounds/Clouds1_animated.png", 160, 10, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded Backgrounds(12), ImgDir$ + "/backgrounds/Dusk.png", 1, 10, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded Backgrounds(13), ImgDir$ + "/backgrounds/Memphis_1.png", 1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded Backgrounds(14), ImgDir$ + "/backgrounds/Memphis_2.png", 1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded Backgrounds(15), ImgDir$ + "/backgrounds/XMas1.png", 6, 3, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded Backgrounds(16), ImgDir$ + "/backgrounds/XMas2.png", 5, 20, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded Backgrounds(17), ImgDir$ + "/backgrounds/Clouds2_animated.png", 160, 8, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded Backgrounds(18), ImgDir$ + "/backgrounds/Igloo1.png", 1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded Backgrounds(19), ImgDir$ + "/backgrounds/Igloo2.png", 22, 10, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded Backgrounds(20), ImgDir$ + "/backgrounds/Mondrian1.png", 1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded Backgrounds(21), ImgDir$ + "/backgrounds/Circles.png", 1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded Backgrounds(22), ImgDir$ + "/backgrounds/Spring.png", 104, 5, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT

Dim Shared Veil As SpriteSequence
SpriteSequence_InitEmbedded Veil, ImgDir$ + "/backgrounds/Veil.png",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT

Dim Shared Sun As SpriteSequence
SpriteSequence_InitEmbedded Veil, ImgDir$ + "/backgrounds/Sun.png",8, 32, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT

' ---------------------
' Foregrounds
' ---------------------
Dim Shared Foregrounds(10) As SpriteSequence
