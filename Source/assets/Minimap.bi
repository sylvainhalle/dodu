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

Dim Shared SprMinimap(32) As SpriteSequence

' Player
SpriteSequence_InitEmbedded SprMinimap(LVL_PLAYER), ImgDir$ + "/minimap/Player.png", 1,  1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT

' Blocks
SpriteSequence_InitEmbedded SprMinimap(LVL_BLOCK_B), ImgDir$ + "/minimap/BlockBlue.png",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded SprMinimap(LVL_BLOCK_W), ImgDir$ + "/minimap/BlockWhite.png",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded SprMinimap(LVL_WATER), ImgDir$ + "/minimap/Water.png",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded SprMinimap(LVL_ROPE_M), ImgDir$ + "/minimap/Rope_M.png",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded SprMinimap(LVL_ROPE_E), ImgDir$ + "/minimap/Rope_E.png",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded SprMinimap(LVL_ROPE_E), ImgDir$ + "/minimap/Rope_H.png",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT

' Pole
Dim MiniPoleOffset As Point, MiniPoleOffsetFlip As Point
Point_Set MiniPoleOffset, 1, -2
Point_Set MiniPoleOffsetFlip, 1, 2
SpriteSequence_InitEmbedded SprMinimap(LVL_POLE), ImgDir$ + "/minimap/Pole.png",1, 1, TRUE, TRUE, MiniPoleOffset, MiniPoleOffsetFlip, COLOR_TRANSPARENT

' Cookie
SpriteSequence_InitEmbedded SprMinimap(LVL_COOKIE), ImgDir$ + "/minimap/Cookie.png",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT

' Coffee
SpriteSequence_InitEmbedded SprMinimap(LVL_COFFEE), ImgDir$ + "/minimap/Coffee.png",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT

' Mittens
SpriteSequence_InitEmbedded SprMinimap(LVL_MITTENS), ImgDir$ + "/minimap/Mitten.png",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT

' Tuque
SpriteSequence_InitEmbedded SprMinimap(LVL_TUQUE), ImgDir$ + "/minimap/Tuque.png",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT

' Snow
SpriteSequence_InitEmbedded SprMinimap(LVL_SNOW_C), ImgDir$ + "/minimap/Snow_C.png",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT

' Eraser
SpriteSequence_InitEmbedded SprMinimap(LVL_ERASER), ImgDir$ + "/minimap/Eraser.png",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT

' Hand
SpriteSequence_InitEmbedded SprMinimap(LVL_HAND), ImgDir$ + "/minimap/Hand.png",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT

' Mark
SpriteSequence_InitEmbedded SprMinimap(LVL_MARK), ImgDir$ + "/minimap/Mark.png",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT

' Hook
SpriteSequence_InitEmbedded SprMinimap(LVL_HOOK_ITEM), ImgDir$ + "/minimap/Hook_Item.png",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT

' Rope
SpriteSequence_InitEmbedded SprMinimap(LVL_ROPE_H), ImgDir$ + "/minimap/Rope_H.png",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT

' Block with hook
SpriteSequence_InitEmbedded SprMinimap(LVL_BLOCK_HOOK_L), ImgDir$ + "/minimap/BlockHook_L.png",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded SprMinimap(LVL_BLOCK_HOOK_R), ImgDir$ + "/minimap/BlockHook_R.png",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT

' Boots
SpriteSequence_InitEmbedded SprMinimap(LVL_BOOTS), ImgDir$ + "/minimap/Boots.png",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT

' Ice cream
SpriteSequence_InitEmbedded SprMinimap(LVL_ICE_CREAM), ImgDir$ + "/minimap/IceCream.png",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT

' Fragile block
SpriteSequence_InitEmbedded SprMinimap(LVL_BLOCK_FRAGILE), ImgDir$ + "/minimap/BlockFragile.png",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
