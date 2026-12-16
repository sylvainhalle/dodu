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

Dim Shared SfFont As BitmapFont, SmFont As BitmapFont
BitmapFont_LoadEmbedded SfFont, ImgDir$ + "/fonts/Font1.png"
'BitmapFont_LoadEmbedded SM_FONT, IMG_DIR$ + "/fonts/Font2.png"
