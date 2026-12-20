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

' ** Card dimensions
Const CARD_WIDTH% = 16
Const CARD_HEIGHT% = 22

Dim Shared SprCard As SpriteSequence
Dim Shared SprCardsSuits(4) As SpriteSequence
Dim Shared SprCardsDigits(13) As SpriteSequence

Declare Sub DisplayCard (v As Viewport, absolute As Integer, p As Point, value As Integer)

' Playing cards

SpriteSequence_InitEmbedded SprCard, ImgDir$ + "/cards/Card.gif",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded SprCardsSuits(0), ImgDir$ + "/cards/Hearts.gif",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded SprCardsSuits(1), ImgDir$ + "/cards/Spades.gif",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded SprCardsSuits(2), ImgDir$ + "/cards/Diamonds.gif",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded SprCardsSuits(3), ImgDir$ + "/cards/Clubs.gif",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded SprCardsDigits(0), ImgDir$ + "/cards/Digit_A.gif",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded SprCardsDigits(1), ImgDir$ + "/cards/Digit_2.gif",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded SprCardsDigits(2), ImgDir$ + "/cards/Digit_3.gif",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded SprCardsDigits(3), ImgDir$ + "/cards/Digit_4.gif",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded SprCardsDigits(4), ImgDir$ + "/cards/Digit_5.gif",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded SprCardsDigits(5), ImgDir$ + "/cards/Digit_6.gif",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded SprCardsDigits(6), ImgDir$ + "/cards/Digit_7.gif",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded SprCardsDigits(7), ImgDir$ + "/cards/Digit_8.gif",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded SprCardsDigits(8), ImgDir$ + "/cards/Digit_9.gif",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded SprCardsDigits(9), ImgDir$ + "/cards/Digit_10.gif",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded SprCardsDigits(10), ImgDir$ + "/cards/Digit_J.gif",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded SprCardsDigits(11), ImgDir$ + "/cards/Digit_Q.gif",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
SpriteSequence_InitEmbedded SprCardsDigits(12), ImgDir$ + "/cards/Digit_K.gif",1, 1, TRUE, TRUE, DefaultOffset, DefaultOffset, COLOR_TRANSPARENT
