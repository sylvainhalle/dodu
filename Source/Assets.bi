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

' DependsOn: 'Sprites.bi'
' DependsOn: 'Sound.bi'

'$Include:'assets/Images.bi'

Const LVL_PLAYER = 0
Const LVL_BLOCK_B = 1
Const LVL_BLOCK_W = 2
Const LVL_POLE = 3
Const LVL_MITTENS = 4
Const LVL_TUQUE = 5
Const LVL_COFFEE = 6
Const LVL_COOKIE = 7
Const LVL_WATER = 8
Const LVL_SNOW = 9
Const LVL_SNOW_L = 10
Const LVL_SNOW_C = 11
Const LVL_SNOW_R = 12
Const LVL_SNOW_M = 13
Const LVL_THERMO = 14
Const LVL_ERASER = 15
Const LVL_HAND = 16
Const LVL_ROPE_M = 17
Const LVL_ROPE_E = 18
Const LVL_MARK = 19
Const LVL_HOOK_ITEM = 20
Const LVL_BLOCK_HOOK_L = 21
Const LVL_BLOCK_HOOK_R = 22
Const LVL_ROPE_H = 23
Const LVL_BOOTS = 24
Const LVL_ICE_CREAM = 25
Const LVL_BLOCK_FRAGILE = 26
Const LVL_BLOCK_MELT1 = 27
Const LVL_BLOCK_MELT2 = 28
Const LVL_BLOCK_MELT3 = 29
Const LVL_BLOCK_MELT1_COLD = 30
Const LVL_BLOCK_MELT2_COLD = 31
Const LVL_BLOCK_MELT3_COLD = 32

Dim Shared ColorHighlight As _Unsigned Long
Dim Shared ColorHighlight2 As _Unsigned Long
Dim Shared ColorSnow As _Unsigned Long
Dim Shared ColorSun As _Unsigned Long

If ImgMode$ = IMG_MODE_EGA Then
    Let ColorHighlight = COLOR_RED
    Let ColorHighlight2 = COLOR_YELLOW
    Let ColorSnow = COLOR_WHITE
    Let ColorSun = _RGB32(255, 255, 170)
ElseIf ImgMode$ = IMG_MODE_CGA Then
    Let ColorHighlight = COLOR_PINK
    Let ColorHighlight2 = COLOR_CYAN
    Let ColorSnow = COLOR_WHITE
    Let ColorSun = COLOR_WHITE
ElseIf ImgMode$ = IMG_MODE_HER Then
    Let ColorHighlight = COLOR_BLACK
    Let ColorHighlight2 = COLOR_BLACK
    Let ColorSnow = COLOR_WHITE
    Let ColorSun = COLOR_WHITE
ElseIf ImgMode$ = IMG_MODE_TI83 Then
    Let ColorHighlight = COLOR_BLACK
    Let ColorHighlight2 = COLOR_BLACK
    Let ColorSnow = COLOR_TI83
    Let ColorSun = COLOR_WHITE
ElseIf ImgMode$ = IMG_MODE_MCGA Then
    Let ColorHighlight = COLOR_GREEN_HI
    Let ColorHighlight2 = COLOR_GREEN_MD
    Let ColorSnow = COLOR_GREEN_HI
    Let ColorSun = COLOR_GREEN_HI
End If

Dim Shared ImgDir As String, FntDir As String, SndDir As String
' Images are embedded in the executable (see assets/Images.bm) and looked up
' by their path relative to images/, so ImgDir$ is just the video mode folder
Let ImgDir$ = ImgMode$
Let FntDir$ = "/home/sylvain/Workspaces/dodu/Source/fonts"
Let SndDir$ = "/home/sylvain/Workspaces/dodu/Source/music"


Dim Shared FntTinyC As _Unsigned Long, FntGrape As _Unsigned Long
Let FntTinyC = _LoadFont(FntDir$ + "/TinyAndChunkyRegular.ttf", 5, "MONOSPACE DONTBLEND")
Let FntGrape = _LoadFont(FntDir$ + "/GrapeSoda.ttf", 10, "MONOSPACE DONTBLEND")

Dim DefaultOffset As Point
Let DefaultOffset = PtOrigin

'$Include:'assets/Player.bi'
'$Include:'assets/Level.bi'
'$Include:'assets/Cards.bi'
'$Include:'assets/Minimap.bi'
'$Include:'assets/Counter.bi'
'$Include:'assets/Sounds.bi'
'$Include:'assets/Backgrounds.bi'
'$Include:'assets/Fonts.bi'

' Load the proper files depending on screen size
Dim SizeSuffix As String
If ScreenDims.x = SCREEN_PC_X Then
	Let SizeSuffix = "_160.png"
Else
	Let SizeSuffix = ".png"
End If

' Splash screen
Dim Shared SplashScreen As SpriteSequence
SpriteSequence_InitEmbedded SplashScreen, ImgDir$ + "/splash/Title" + SizeSuffix, 15, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT

Dim Shared LifSplash As SpriteSequence
SpriteSequence_InitEmbedded LifSplash, ImgDir$ + "/splash/LIF" + SizeSuffix, 24, 1, TRUE, FALSE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT

' ---------------------
' Cut scenes
' ---------------------
Dim Shared CutScenes(10) As SpriteSequence
SpriteSequence_InitEmbedded CutScenes(0), ImgDir$ + "/cutscenes/Cutscene_0" + SizeSuffix,1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded CutScenes(1), ImgDir$ + "/cutscenes/Cutscene_1" + SizeSuffix,1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded CutScenes(2), ImgDir$ + "/cutscenes/Cutscene_2" + SizeSuffix,4, 3, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded CutScenes(3), ImgDir$ + "/cutscenes/Cutscene_3" + SizeSuffix,1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded CutScenes(4), ImgDir$ + "/cutscenes/Cutscene_4" + SizeSuffix,1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded CutScenes(5), ImgDir$ + "/cutscenes/Cutscene_5" + SizeSuffix,1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded CutScenes(6), ImgDir$ + "/cutscenes/Cutscene_6" + SizeSuffix,1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded CutScenes(7), ImgDir$ + "/cutscenes/Cutscene_7" + SizeSuffix,6, 25, TRUE, FALSE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded CutScenes(8), ImgDir$ + "/cutscenes/Cutscene_8" + SizeSuffix,8, 4, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded CutScenes(9), ImgDir$ + "/cutscenes/Cutscene_9" + SizeSuffix,4, 4, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded CutScenes(10), ImgDir$ + "/cutscenes/Cutscene_10" + SizeSuffix,5, 35, TRUE, FALSE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
