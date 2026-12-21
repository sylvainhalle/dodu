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

Option Base 0
Option _Explicit
$ErrorLocation:On
$Console

' --------------------------
' Includes (declarations)
' --------------------------
'$IncludeOnce
'$Include:'Utils.bi'

' --------------------------
' Program constants (configurable at compile time)
' --------------------------

' Frame rate
Const FPS% = 25

' Window scaling factor
Const SCALE% = 6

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

' Number of frames during which Dodu is slipping when he stops walking
Const SLIP_TICK_STEPS% = 6

' Number of frames between ticks of the slip ticker
Const SLIP_TICK_NORMAL% = 2

' Number of *seconds* of the pan at the start of a level
Const INIT_SCROLL_DURATION% = 3

' Number of steps when panning back
Const PANBACK_STEPS% = 8

' Temperature threshold when Dodu starts freezing
Const THERMO_FREEZING% = 3

' Number of screen pixels per frame Dodu moves when walking on normal ground
Const WALKING_SPEED# = 1

' Number of screen pixels per frame Dodu moves when walking in snow
Const WALKING_SPEED_SNOW# = 0.5

' Number of *seconds* it takes for a melting block to change state
Const MELTING_TIME% = 3

' --------------------------
' "Semi-constants"
' Since QB does not allow non-primitive constants, these values
' are defined as shared variables but are not expected to be changed
' --------------------------

' The "unit" point, defined here as it is repeatedly used
Dim Shared PtUnit As Point
Point_Set PtUnit, 1, 1

' Position of level number on screen
Dim Shared PtLevelNb As Point
Point_Set PtLevelNb, 2, 20

' --------------------------
' Configurable parameters (at runtime)
' --------------------------

' Play music
Dim PlayMusic As Integer

' Show LIF splash screen
Dim Shared CfgSplash As Integer

' Show start screen
Dim Shared CfgIntroduction As Integer

' Show cutscenes
Dim Shared CfgCutscenes As Integer

' Tick the thermometer
Dim Shared CfgThermo As Integer

' Defaults
Let PlayMusic = TRUE
Let CfgCutscenes = TRUE
Let CfgSplash = TRUE
Let CfgThermo = TRUE
Let CfgIntroduction = TRUE

' --------------------------
' Global "objects"
' Declared as shared variables to avoid passing them to every Sub
' --------------------------

' Dummy variable, only used for debugging as the target of Input statements
Dim dummy As String

Dim Shared WalkingTicker As Ticker
Ticker_Init WalkingTicker, Ceil%(1 / WALKING_SPEED), 1, TRUE

' The current level being played
Dim Shared CurrentLevel As Integer

' The last level successfully completed by the player
Dim Shared LastLevel As Integer

' Whether Dodu has had a tuque since the start of the game
Dim Shared LastTuque As Integer

' Whether Dodu has had mittens since the start of the game
Dim Shared LastMittens As Integer

' The (absolute) position of the Sun in the window
Dim Shared SunPosition As Point

' --------------------------
' Other includes (declarations)
' --------------------------
'$Include:'Geometry.bi'
'$Include:'Ticker.bi'
'$Include:'Sprites.bi'
'$Include:'Fonts.bi'
'$Include:'Keyboard.bi'
'$Include:'Sounds.bi'
'$Include:'Levels.bi'
'$Include:'LevelMaps.bi'
'$Include:'Gameplay.bi'
'$Include:'Passwords.bi'

' --------------------------
' Level and password data
' --------------------------
LoadLevels
LoadSections
LoadPasswords

' --------------------------
' Initial state
' --------------------------

Let CurrentLevel = 0
Let LastLevel = -1
Let LastTuque = FALSE
Let LastMittens = FALSE
Let Dodu.HasBlock = FALSE
Let Dodu.IsClimbing = 0
Let Dodu.Temp = 10
Let Dodu.HasMittens = FALSE
Let Dodu.HasTuque = FALSE
Let Dodu.HasBackpack = 0
Point_Set ScreenOffset, 0, 0

' --------------------------
' Command line arguments
' Used to override defaults
' --------------------------

Dim argc As Integer, toset As String
For argc = 1 To _CommandCount
    Select Case Command$(argc)
        Case "--dev"
            Let PlayMusic = FALSE
            Let CfgCutscenes = FALSE
            Let CfgIntroduction = FALSE
            Let CfgSplash = FALSE
            Let CfgThermo = FALSE
        Case "--nomusic"
            Let PlayMusic = FALSE
        Case "--nocutscenes"
            Let CfgCutscenes = FALSE
        Case "--nosplash"
            Let CfgSplash = FALSE
        Case "--nothermo"
            Let CfgThermo = FALSE
        Case "--tuque"
            Let Dodu.HasTuque = TRUE
        Case "--mittens"
            Let Dodu.HasMittens = TRUE
        Case "--backpack"
            Let Dodu.HasBackpack = 2
        Case "--boots"
            Let Dodu.HasBoots = TRUE
        Case "--scanlines"
            Let toset = "scanlines"
        Case "--level"
            Let toset = "level"
        Case "--video"
            Let toset = "video"
        Case "--width"
            Let toset = "width"
        Case "--height"
            Let toset = "height"
        Case "--outfile"
            Let toset = "outfile"
        Case "--screen"
            Let toset = "screen"
        Case "--stereo"
            Let CfgStereoscopic = TRUE
        Case Else
            Select Case toset
                Case "level"
                    Let CurrentLevel = Val(Command$(argc)) - 1
                Case "width"
                    Point_Set ScreenDims, Val(Command$(argc)) - 1, ScreenDims.y
                    Point_Set ScreenOffset, (SCREEN_PC_X - ScreenDims.x) \ 2, ScreenOffset.y
                Case "height"
                    Point_Set ScreenDims, ScreenDims.x, Val(Command$(argc)) - 1
                    Point_Set ScreenOffset, ScreenOffset.x, (SCREEN_PC_Y - ScreenDims.y) \ 2
                Case "outfile"
                    Let CfgStereoTempfile = Command$(argc) + ".tmp.jpg"
                    Let CfgStereoOutfile = Command$(argc) + ".jpg"
                    Let CfgStereoTempfileC = CfgStereoTempfile + Chr$(0)
                    Let CfgStereoOutfileC = CfgStereoOutfile + Chr$(0)
                Case "video"
                    Select Case UCase$(Command$(argc))
                        Case "HER"
                            Let ImgMode$ = IMG_MODE_HER
                        Case "MCGA"
                            Let ImgMode$ = IMG_MODE_MCGA
                        Case "CGA"
                            Let ImgMode$ = IMG_MODE_CGA
                        Case "EGA"
                            Let ImgMode$ = IMG_MODE_EGA
                        Case "TI83"
                            Let ImgMode$ = IMG_MODE_TI83
                            Let Scanlines = SCANLINES_GRID
                            Let ScanlineWidth = 3
                            Let ScanlineColor = COLOR_TI83_SCANLINE
                    End Select
                Case "screen"
                    Select Case UCase$(Command$(argc))
                        Case "GAMEBUINO"
                            Point_Set ScreenDims, SCREEN_GAMEBUINO_X, SCREEN_GAMEBUINO_Y
                        Case "PC"
                            Point_Set ScreenDims, SCREEN_PC_X, SCREEN_PC_Y
                            Point_Set ScreenOffset, (SCREEN_PC_X - SCREEN_GAMEBUINO_X) \ 2, (SCREEN_PC_Y - SCREEN_GAMEBUINO_Y) \ 2
                        Case "SSD1306"
                            Point_Set ScreenDims, SCREEN_SSD1306_X, SCREEN_SSD1306_Y
                            Point_Set ScreenOffset, (SCREEN_SSD1306_X - SCREEN_GAMEBUINO_X) \ 2, (SCREEN_SSD1306_Y - SCREEN_GAMEBUINO_Y) \ 2
                    End Select
                Case "scanlines"
                    Select Case UCase$(Command$(argc))
                        Case "NONE"
                            Let Scanlines = SCANLINES_NONE
                        Case "VERT"
                            Let Scanlines = SCANLINES_VERT
                        Case "GRID"
                            Let Scanlines = SCASNLINES_GRID
                    End Select
            End Select
    End Select
Next

' Do we enlarge to handle two images?
If CfgStereoscopic Then
    Point_Set ScreenActualDims, ScreenDims.x * 2 + EYE_SEP, ScreenDims.y
Else
    Point_Set ScreenActualDims, ScreenDims.x, ScreenDims.y
End If

If ScreenDims.x = SCREEN_PC_X Then
    Point_Set ScreenOffset, (SCREEN_PC_X - SCREEN_GAMEBUINO_X) \ 2, (SCREEN_PC_Y - SCREEN_GAMEBUINO_Y) \ 2
End If

' Loading assets
'$Include:'Assets.bi'

' Application icon
$ExeIcon:'/home/sylvain/Workspaces/dodu/Source/images/ega/gui/Game_Icon.ico'
_Icon _LoadImage(EmbeddedImage$("ega/gui/Game_Icon.ico"), 32, "memory")
_Title "Dodu!"

' --------------------------
' Screen setup: 1 main screen and 1 buffer
' --------------------------
_AllowFullScreen _Off
Dim Shared MainScreen As Viewport, ImgBuffer As Viewport

' --------------------------
' Main loop
' --------------------------
Let Audio.PlaySong = PlayMusic%
Let Audio.PlayEffects = TRUE

Dim Shared CurrentTrajectory As Integer
Let CurrentTrajectory% = -1
Dim Shared CurrentSprite(5) As SpriteSequence

Dim Shared SpriteLevel(IMG_DEPTH, MAP_WIDTH, MAP_HEIGHT) As SpriteSequence

' Array of tickers keeping track of melting blocks
Dim Shared MeltingTickers(MAP_HEIGHT, MAP_WIDTH) As Ticker

MainLoop

Sub MainLoop
    Do
        Viewport_Init MainScreen, ScreenActualDims, PtOrigin, ScreenActualDims, SCALE, 1
        Let MainScreen.ScanlineWidth = ScanlineWidth
        Viewport_Init_Default ImgBuffer, ScreenDims, ScreenDims, IMG_DEPTH
        Dim rst As RestorePoint
        Screen MainScreen.Layers(0).Buffer
        Let MainScreen.Scanlines = Scanlines
        Let MainScreen.ScanlineWidth = ScanlineWidth
        Let MainScreen.ScanlineColor = ScanlineColor
        Let rst.Level = -1
        If CfgSplash Then
            DoLifSplash
        End If
        If CfgIntroduction Then
            DoIntroduction rst
        End If
        If rst.Level >= 0 Then
            Let CurrentLevel = rst.Level
            Let Dodu.HasMittens = rst.HasMittens
            Let Dodu.HasTuque = rst.HasTuque
        End If

        Viewport_FadeOut MainScreen, Ceil%(0.3 * FPS)
        If CfgIntroduction Then
            Viewport_Wait ImgBuffer, MainScreen, 2, FPS
        End If
        Do
            If Levels(CurrentLevel).CutScene >= 0 And CfgCutscenes Then
                SoundPlayer_StopSong Audio
                DoCutScene Levels(CurrentLevel).CutScene
                SoundPlayer_StopSong Audio
            End If
            If Not SoundPlayer_IsPlayingSong(Audio) Then
                SoundPlayer_PlaySong Audio, Levels(CurrentLevel).SongIndex
            End If
            Dim ws As Point
            Point_Set ws, Levels(CurrentLevel).Width * BLOCK_SIZE, Levels(CurrentLevel).Height * BLOCK_SIZE

            Viewport_Init_Default ImgBuffer, ScreenDims, ws, IMG_DEPTH
            Viewport_SetFont ImgBuffer, FntTinyC
            DoLevel
            If Levels(CurrentLevel + 1).CutScene < 0 Then
                SoundPlayer_PlayEffect Audio, SND_LEVELUP
            Else
                Viewport_Wait ImgBuffer, MainScreen, 0.7, FPS
            End If
            Let LastLevel = CurrentLevel
            Let CurrentLevel = CurrentLevel + 1
            Let LastMittens = Dodu.HasMittens
            Let LastTuque = Dodu.HasTuque
        Loop
    Loop
End Sub

Sub DoLevel
    Let CurrentTrajectory = -1

    ' --------------------------
    ' Level-local state variables
    ' --------------------------

    ' If the Ctrl key is pressed
    Dim CtrlPressed As Integer
    Dim panback_ticker As Ticker
    Dim dod_lastgrab As Point
    Dim sq_lastgrab As Square, sq_lastdrop As Square
    Dim center As Point, panbacktarget As Point
    Dim trjP As Point, lp As Point, moveP As Point, panP As Point
    Dim gfp As Interval

    ' --------------------------
    ' Squares of interest;
    ' determine wheter there is a valid square where Dodu can
    ' climb, take, drop, etc.
    ' --------------------------
    Dim climbP As Square, takeP As Square, dropP As Square
    Dim unclimbP As Square, blockingP As Square, poleP As Square
    Dim mittensP As Square, tuqueP As Square, cookieP As Square
    Dim coffeeP As Square, snowP As Square, feetP As Square
    Dim throwP As Square, pullP As Square, hookSquare As Square
    Dim bootsP As Square, ropeP As Square
    Square_Set hookSquare, -1, -1

    ' Defaults
    Let CtrlPressed = FALSE
    Player_Reset Dodu
    Player_Reset DoduPast
    Let DoduPast.IsWalking = TRUE
    Let DoduPast.InSnow = TRUE
    GetDoduSprite CurrentSprite(), Dodu, DoduPast

    Ticker_Init Dodu.ThermoTick, 1, THERMO_TICK_NORMAL, TRUE
    Ticker_Init Dodu.SlipTick, SLIP_TICK_STEPS, SLIP_TICK_NORMAL, FALSE
    Ticker_Init panback_ticker, PANBACK_STEPS, 1, FALSE
    InitializeMeltingTickers

    Viewport_SetBackground ImgBuffer, _
        Backgrounds(Levels(CurrentLevel%).Background), Levels(CurrentLevel%).BackgroundParallax

    Screen MainScreen.Layers(0).Buffer

    Let Dodu.LevPos.x = Levels(CurrentLevel).StartPoint.col * BLOCK_SIZE
    Let Dodu.LevPos.y = (Levels(CurrentLevel).StartPoint.row - 2) * BLOCK_SIZE

    PrepareLevel Levels(CurrentLevel), FALSE ' Back
    PrepareLevel Levels(CurrentLevel), TRUE ' Front

    Square_Set sq_lastgrab, -1, -1
    Square_Set sq_lastdrop, -1, -1
    Point_Set trjP, -1, -1

    ' Force initial animation selection
    Let DoduPast.HasBlock = 10
    Let DoduPast.IsWalking = 10
    Let DoduPast.HasBackpack = 10

    ' ---------------------------------------
    ' 0. Initial pan
    ' ---------------------------------------

    GetDoduCenter center
    Viewport_StopPan ImgBuffer
    Dim target_s As Square, target_p As Point
    Level_GoalSquare Levels(CurrentLevel%), target_s
    Square_ToPoint target_s, target_p
    Viewport_Clear ImgBuffer
    _Dest MainScreen.Layers(0).Buffer
    Cls
    DrawLevel ImgBuffer, Levels(CurrentLevel%), FALSE
    Viewport_SetCenter ImgBuffer, target_p
    DrawThermometer ImgBuffer, DEPTH_CONTROLS
    DrawLevelNumber ImgBuffer, DEPTH_CONTROLS
    Viewport_FadeIn MainScreen, Ceil%(0.5 * FPS)

    ' Panning of the level; enabled only if "splash screen" is enabled
    If CfgSplash Then
        'Viewport_Wait ImgBuffer, MainScreen, 0.8, FPS%
        Viewport_ScrollCenter ImgBuffer, center, INIT_SCROLL_DURATION * FPS
        Do
            _Limit FPS
            Viewport_Clear ImgBuffer
            DrawLevel ImgBuffer, Levels(CurrentLevel%), FALSE
            DrawPlayer ImgBuffer, CurrentSprite()
            DrawLevel ImgBuffer, Levels(CurrentLevel%), TRUE
            DrawThermometer ImgBuffer, DEPTH_CONTROLS
            DrawLevelNumber ImgBuffer, DEPTH_CONTROLS
            Viewport_Tick ImgBuffer
            Viewport_Copy ImgBuffer, MainScreen, EYE_LEFT
            Viewport_Copy ImgBuffer, MainScreen, EYE_RIGHT
            Viewport_Tick MainScreen
            Viewport_Display MainScreen, EYE_NONE
            If IsEsc% Or IsEnter% Then
                Ticker_Stop ImgBuffer.PanTick
                Exit Do
            End If
        Loop Until Ticker_IsFinished%(ImgBuffer.PanTick)
    End If

    Viewport_SetCenter ImgBuffer, center
    Dim hasfallen As Integer, hookReleased As Integer
    Dim lastClimbIndex As Integer, lastUnclimbIndex As Integer, lastFallIndex As Integer
    Let hookReleased = FALSE

    Do
        _Limit FPS

        ' ---------------------------------------
        ' 1. Input and ordinary simulation
        ' ---------------------------------------

        ReadJoystick
        Viewport_Tick ImgBuffer

        ' Thermometer
        If CfgThermo Then
            Ticker_Tick Dodu.ThermoTick

            If Dodu.ThermoTick.TickCnt = 0 Or _
                    (Dodu.Temp < THERMO_FREEZING And Dodu.ThermoTick.TickCnt Mod FPS = 0) Then
                SoundPlayer_PlayEffect Audio, SND_THERMO
            End If

            If Dodu.ThermoTick.TickCnt = 0 Then
                Let Dodu.Temp = Dodu.Temp - 1
                If CurrentTrajectory < 0 Then
                    Let CurrentTrajectory = TRJ_LOOKING_THERMO
                    Let Dodu.IsLooking = TRUE
                End If
            End If

            If Dodu.Temp = 0 Then
                If Dodu.HasMittens And Not Dodu.HasTuque Then
                    SoundPlayer_PlayEffect Audio, SND_POWERDOWN
                    Let Dodu.HasMittens = FALSE
                    Let Dodu.Temp = 5
                    If Dodu.HasBlock Then
                        Let Dodu.ThermoTick.Speed = THERMO_TICK_FAST
                    Else
                        Let Dodu.ThermoTick.Speed = THERMO_TICK_NORMAL
                    End If
                    Ticker_Reset Dodu.ThermoTick
                    Ticker_Start Dodu.ThermoTick
                ElseIf Not Dodu.HasMittens And Dodu.HasTuque Then
                    SoundPlayer_PlayEffect Audio, SND_POWERDOWN
                    Let Dodu.HasTuque = FALSE
                    Let Dodu.Temp = 5
                    If Dodu.HasBlock Then
                        Let Dodu.ThermoTick.Speed = THERMO_TICK_FAST
                    Else
                        Let Dodu.ThermoTick.Speed = THERMO_TICK_NORMAL
                    End If
                    Ticker_Reset Dodu.ThermoTick
                    Ticker_Start Dodu.ThermoTick
                ElseIf Dodu.HasMittens And Dodu.HasTuque Then
                    SoundPlayer_PlayEffect Audio, SND_POWERDOWN
                    If Dodu.HasBlock Then
                        Let Dodu.HasMittens = FALSE
                        Let Dodu.ThermoTick.Speed = THERMO_TICK_FAST
                    Else
                        Let Dodu.HasTuque = FALSE
                        Let Dodu.ThermoTick.Speed = THERMO_TICK_NORMAL
                    End If
                    Let Dodu.Temp = 5
                    Ticker_Reset Dodu.ThermoTick
                Else
                    GoTo GameOver:
                End If
            End If
        End If

        ' Modal commands
        If _KeyDown(KEY_ESC) Then GoTo Quit:

        If _KeyDown(KEY_SPACE) Then
            DoPause
            _Continue
        End If

        If _KeyDown(KEY_M_UC) Or _KeyDown(KEY_M_LC) Then
            DoMiniMap
            _Continue
        End If

        ' ---------------------------------------
        ' 2. Calculate squares of interest
        ' ---------------------------------------

        Let lp = Dodu.LevPos

        ' Must update orientation of Dodu *before* calculating the squares
        If IsLeft% Then
            Let Dodu.ToLeft = TRUE
        ElseIf IsRight% Then
            Let Dodu.ToLeft = FALSE
        End If

        ClimbableSquare Dodu.ToLeft, lp, Levels(CurrentLevel), climbP
        TakeableSquare Dodu.ToLeft, lp, Levels(CurrentLevel), takeP
        DroppableSquare Dodu.ToLeft, lp, Levels(CurrentLevel), dropP
        UnclimbableSquare Dodu.ToLeft, lp, Levels(CurrentLevel), unclimbP
        BlockingSquare Dodu.ToLeft, lp, Levels(CurrentLevel), blockingP
        PoleSquare Dodu.ToLeft, lp, Levels(CurrentLevel), poleP
        MittensSquare Dodu.ToLeft, lp, Levels(CurrentLevel), mittensP
        TuqueSquare Dodu.ToLeft, lp, Levels(CurrentLevel), tuqueP
        CookieSquare Dodu.ToLeft, lp, Levels(CurrentLevel), cookieP
        CoffeeSquare Dodu.ToLeft, lp, Levels(CurrentLevel), coffeeP
        RopeSquare Dodu.ToLeft, lp, Levels(CurrentLevel), ropeP
        BootsSquare Dodu.ToLeft, lp, Levels(CurrentLevel), bootsP
        SnowSquare Dodu.ToLeft, lp, Levels(CurrentLevel), snowP
        FeetSquare Dodu.ToLeft, lp, Levels(CurrentLevel), feetP
        ThrowSquare Dodu.ToLeft, lp, Dodu.HasBackpack, Levels(CurrentLevel), throwP
        PullSquare Dodu.ToLeft, lp, Dodu.HasBackpack, Levels(CurrentLevel), pullP
        GroundFootprint Dodu.ToLeft, lp, 4, gfp

        If CurrentTrajectory% = TRJ_CLIMBING_SNOW Then
            Let Dodu.InSnow = TRUE
        Else
            If IsPlayerInSnow(Dodu.LevPos, Levels(CurrentLevel)) Then
                Let Dodu.InSnow = TRUE
                If Not Dodu.HasBoots Then
                    Let WalkingTicker.Speed = Ceil%(1 / WALKING_SPEED_SNOW)
                End If
                If Dodu.IsWalking _AndAlso Square_IsValid(snowP) Then
                    SpriteSequence_Start SpriteLevel(DEPTH_SNOW_BACK, snowP.col, snowP.row)
                    SpriteSequence_Start SpriteLevel(DEPTH_SNOW_FRONT, snowP.col, snowP.row)
                End If
            Else
                Let Dodu.InSnow = FALSE
                Let WalkingTicker.Speed = Ceil%(1 / WALKING_SPEED)
            End If
        End If

        ' ---------------------------------------
        ' 3. Active movement trajectory
        ' ---------------------------------------

        If CurrentTrajectory% >= 0 And CurrentTrajectory% < 100 Then
            Tick_Trajectory trjP

            MovePlayer ImgBuffer, trjP

            If Ticker_IsFinished%(Trajectories(CurrentTrajectory%).Ticker) Then
                Select Case CurrentTrajectory
                    Case TRJ_UNCLIMBING
                        Let lastUnclimbIndex = Trajectories(CurrentTrajectory).Ticker.Index
                    Case TRJ_CLIMBING
                        Let lastClimbIndex = Trajectories(CurrentTrajectory).Ticker.Index
                    Case TRJ_FALLING
                        Let lastFallIndex = Trajectories(CurrentTrajectory).Ticker.Index
                    Case TRJ_THROWING
                        Let hookReleased = TRUE
                    Case TRJ_PULLING
                        SetSpriteSquare Levels(CurrentLevel), FALSE, hookSquare.col, hookSquare.row, TILE_BLOCK_B
                        Let Dodu.HasBackpack = 2
                End Select
                If Not (CurrentTrajectory% = TRJ_UNCLIMBING Or CurrentTrajectory% = TRJ_FALLING) Then
                    Let CurrentTrajectory% = -1
                    Let Dodu.IsPanting = FALSE
                    Let Dodu.IsLooking = FALSE
                    Let Dodu.IsThrowing = FALSE
                Else
                    If Not IsOnGround%(Dodu.ToLeft, Dodu.LevPos, Levels(CurrentLevel)) Then
                        Let CurrentTrajectory% = -1
                        '   Not reached the ground: fall
                        Initiate_Trajectory TRJ_FALLING, Dodu.ToLeft
                        Let hasfallen = TRUE
                    Else
                        Let CurrentTrajectory% = -1
                        Let Dodu.IsPanting = FALSE
                        Let Dodu.IsLooking = FALSE
                    End If
                End If
            End If
            'If CurrentTrajectory <> TRJ_UNCLIMBING And CurrentTrajectory <> TRJ_CLIMBING Then
            GoTo RenderFrame:
            'End If
        End If

        ' ---------------------------------------
        ' 4. Goal
        ' ---------------------------------------

        If Square_IsValid(poleP) Then Exit Sub

        ' ---------------------------------------
        ' 4'. Power-ups
        ' ---------------------------------------
        If Square_IsValid(mittensP) Then
            TakeMittens Levels(CurrentLevel), mittensP
            SoundPlayer_PlayEffect Audio, SND_POWERUP
        End If

        If Square_IsValid(tuqueP) Then
            TakeTuque Levels(CurrentLevel), tuqueP
            SoundPlayer_PlayEffect Audio, SND_POWERUP
        End If

        If Square_IsValid(cookieP) Then
            TakeCookie Levels(CurrentLevel), cookieP
            SoundPlayer_PlayEffect Audio, SND_COOKIE
        End If

        If Square_IsValid(coffeeP) Then
            TakeCoffee Levels(CurrentLevel), coffeeP
            SoundPlayer_PlayEffect Audio, SND_COOKIE
        End If

        If Square_IsValid(ropeP) Then
            TakeRope Levels(CurrentLevel), ropeP
            SoundPlayer_PlayEffect Audio, SND_POWERUP
        End If

        If Square_IsValid(bootsP) Then
            TakeBoots Levels(CurrentLevel), bootsP
            SoundPlayer_PlayEffect Audio, SND_POWERUP
        End If

        ' ---------------------------------------
        ' 5. Pan-back initiation
        ' ---------------------------------------

        If Not _KeyDown(KEY_CTRL) And CtrlPressed = TRUE And _
                CurrentTrajectory < 0 Then

            Let CtrlPressed = FALSE
            Let CurrentTrajectory% = TRJ_PANBACK
            Ticker_Reset panback_ticker
            Ticker_Start panback_ticker

            GetDoduCenter center

            Point_Set panbacktarget, _
                (center.x - ImgBuffer.Pan.x - ImgBuffer.Size.x / 2) / PANBACK_STEPS, _
                (center.y - ImgBuffer.Pan.y - ImgBuffer.Size.y / 2) / PANBACK_STEPS
        End If

        ' ---------------------------------------
        ' 6. Pan-back trajectory
        ' ---------------------------------------

        If CurrentTrajectory% = TRJ_PANBACK Then

            Ticker_Tick panback_ticker
            Viewport_MovePan ImgBuffer, panbacktarget

            If Ticker_IsFinished%(panback_ticker) Then
                Let CurrentTrajectory% = -1
                Ticker_Reset panback_ticker
            End If

            GoTo RenderFrame:
        End If

        ' ---------------------------------------
        ' 7. Manual viewport panning
        ' ---------------------------------------

        If _KeyDown(KEY_CTRL) Then

            If IsLeft% Then
                Point_Set panP, -3, 0
            ElseIf IsRight% Then
                Point_Set panP, 3, 0
            ElseIf IsUp% Then
                Point_Set panP, 0, -3
            ElseIf IsDown% Then
                Point_Set panP, 0, 3
            Else
                GoTo RenderFrame:
            End If

            Viewport_MovePan ImgBuffer, panP
            Let CtrlPressed = TRUE

            GoTo RenderFrame:
        End If

        ' ---------------------------------------
        ' 8. Ordinary player controls
        ' ---------------------------------------

        Dim slopetype As Integer
        Let slopetype = SLOPE_NONE
        If Square_IsValid(feetP) Then
            Let slopetype = GetSnowSlopeAt(feetP.col, feetP.row, Levels(CurrentLevel%))
        End If

        If IsLeft% Then

            Let Dodu.ToLeft = TRUE
            Let Dodu.SlipDir = -SLIP_AMOUNT

            If Square_IsValid(climbP) Then

                Let Dodu.IsWalking = TRUE
                If slopetype = SLOPE_R Or slopetype = SLOPE_R Or slopetype = SLOPE_C Then
                    Initiate_Trajectory TRJ_CLIMBING_SNOW, TRUE
                    SpriteSequence_Start SpriteLevel(0, climbP.col, climbP.row)
                    SpriteSequence_Start SpriteLevel(1, climbP.col, climbP.row)
                Else
                    Initiate_Trajectory TRJ_CLIMBING, TRUE
                End If

            Else

                If Not Square_IsValid(blockingP) Then
                    Point_Set moveP, -1, 0
                    Let Dodu.IsWalking = TRUE
                    Ticker_Tick WalkingTicker
                    MovePlayer ImgBuffer, moveP
                Else
                    Let Dodu.IsWalking = FALSE
                End If

            End If

            If Square_IsValid(unclimbP) Then
                Let Dodu.IsWalking = FALSE
                Initiate_Trajectory TRJ_UNCLIMBING, TRUE
            End If

        ElseIf IsRight% Then

            Let Dodu.ToLeft = FALSE
            Let Dodu.SlipDir = SLIP_AMOUNT

            If Square_IsValid(climbP) Then

                Let Dodu.IsWalking = TRUE
                If slopetype = SLOPE_R Or slopetype = SLOPE_R Or slopetype = SLOPE_C Then
                    Initiate_Trajectory TRJ_CLIMBING_SNOW, FALSE
                    SpriteSequence_Start SpriteLevel(0, climbP.col, climbP.row)
                    SpriteSequence_Start SpriteLevel(1, climbP.col, climbP.row)
                Else
                    Initiate_Trajectory TRJ_CLIMBING, FALSE
                End If
            Else

                If Not Square_IsValid(blockingP) Then
                    Point_Set moveP, 1, 0
                    Let Dodu.IsWalking = TRUE
                    Ticker_Tick WalkingTicker
                    MovePlayer ImgBuffer, moveP
                Else
                    Let Dodu.IsWalking = FALSE
                End If

            End If

            If Square_IsValid(unclimbP) Then
                Let Dodu.IsWalking = FALSE
                Initiate_Trajectory TRJ_UNCLIMBING, FALSE
            End If

        ElseIf IsUp% Then
            If Square_IsValid(takeP) Then

                SoundPlayer_PlayEffect Audio, SND_GRAB
                TakeBlock Levels(CurrentLevel), takeP

                Point_Set dod_lastgrab, Dodu.LevPos.x, Dodu.LevPos.y
                Let sq_lastgrab.col = takeP.col
                Let sq_lastgrab.row = takeP.row
                If Dodu.HasMittens Then
                    Let Dodu.ThermoTick.Speed = THERMO_TICK_FAST_MITTENS
                Else
                    Let Dodu.ThermoTick.Speed = THERMO_TICK_FAST
                End If

                Let Dodu.IsWalking = FALSE
            ElseIf Square_IsValid(pullP) Then
                Let Dodu.IsThrowing = FALSE
                Let Dodu.IsWalking = FALSE
                Let Dodu.IsPanting = FALSE
                Square_Set hookSquare, pullP.col, pullP.row
                Initiate_Trajectory TRJ_PULLING, Dodu.ToLeft
                PullRope Levels(CurrentLevel), pullP, feetP, Dodu.ToLeft
                SoundPlayer_PlayEffect Audio, SND_PULL_ROPE
            End If

        ElseIf IsDown% Then
            If Square_IsValid(dropP) Then

                SoundPlayer_PlayEffect Audio, SND_DROP

                Let sq_lastdrop.col = dropP.col
                Let sq_lastdrop.row = dropP.row

                DropBlock Levels(CurrentLevel), dropP
                If Dodu.HasTuque Then
                    Let Dodu.ThermoTick.Speed = THERMO_TICK_NORMAL_TUQUE
                Else
                    Let Dodu.ThermoTick.Speed = THERMO_TICK_NORMAL
                End If
                Let Dodu.IsWalking = FALSE
            ElseIf Square_IsValid(throwP) And Dodu.HasBackpack = 2 Then
                Let Dodu.IsThrowing = TRUE
                Let Dodu.IsWalking = FALSE
                Let Dodu.IsPanting = FALSE
                Let Dodu.HasBackpack = 1
                Initiate_Trajectory TRJ_THROWING, Dodu.ToLeft
                ThrowRope Levels(CurrentLevel), throwP, Dodu.ToLeft
                Square_Set hookSquare, throwP.col, throwP.row
                SoundPlayer_PlayEffect Audio, SND_THROW_ROPE
            End If

        ElseIf _KeyDown(KEY_BACKSPACE) And _
                Square_IsValid(sq_lastgrab) And _
                Square_IsValid(sq_lastdrop) Then

            ' Undo last block
            Let Dodu.LevPos.x = dod_lastgrab.x
            Let Dodu.LevPos.y = dod_lastgrab.y

            Let CurrentTrajectory% = TRJ_PANBACK

            Let Levels(CurrentLevel).Topo(sq_lastdrop.col, sq_lastdrop.row) = TILE_NOTHING
            Let Levels(CurrentLevel).Topo(sq_lastgrab.col, sq_lastgrab.row) = TILE_BLOCK_W

            Square_Set sq_lastgrab, -1, -1
            Square_Set sq_lastdrop, -1, -1

            GetDoduCenter center

            Point_Set panbacktarget, _
                (center.x - ImgBuffer.Pan.x - ImgBuffer.Size.x / 2) / PANBACK_STEPS, _
                (center.y - ImgBuffer.Pan.y - ImgBuffer.Size.y / 2) / PANBACK_STEPS

            Let Dodu.IsWalking = FALSE
            SoundPlayer_PlayEffect Audio, SND_UNDO

        Else

            ' No applicable control
            Let Dodu.IsWalking = FALSE

            If Dodu.SlipDir <> 0 Then
                Ticker_Start Dodu.SlipTick
                If CurrentTrajectory < 0 Then
                    Ticker_Tick Dodu.SlipTick
                End If
            End If

            If Ticker_IsRunning%(Dodu.SlipTick) Then

                If Dodu.SlipTick.TickCnt = 0 Then
                    Dim slipP As Point
                    Point_Set slipP, Dodu.SlipDir, 0
                    MovePlayer ImgBuffer, slipP
                End If

            Else

                Let Dodu.SlipDir = 0
                Ticker_Reset Dodu.SlipTick

            End If

        End If

        ' ---------------------------------------
        ' 8b. Make sure we detect
        ' ---------------------------------------

        If CurrentTrajectory = -1 Then
            If Not IsOnGround%(Dodu.ToLeft, Dodu.LevPos, Levels(CurrentLevel)) Then
                Initiate_Trajectory TRJ_UNCLIMBING, Dodu.ToLeft
            End If
        End If


        ' ---------------------------------------
        ' 9. Common animation and rendering
        ' ---------------------------------------

        RenderFrame:

        If CurrentTrajectory < 0 Then
            If DoduPast.InSnow And (Not Dodu.InSnow Or (DoduPast.IsWalking And Not Dodu.IsWalking)) Then
                If Not DoduPast.HasBoots Then
                    Initiate_Trajectory TRJ_PANTING, Dodu.ToLeft
                    Let Dodu.IsPanting = TRUE
                End If
                Let Dodu.IsWalking = FALSE
            End If
        End If

        GetDoduSprite CurrentSprite(), Dodu, DoduPast

        ' Advance exactly once per game frame.
        SpriteSequence_Tick CurrentSprite(0)
        SpriteSequence_Tick CurrentSprite(1)
        SpriteSequence_Tick CurrentSprite(2)
        SpriteSequence_Tick CurrentSprite(3)
        SpriteSequence_Tick CurrentSprite(4)

        If Dodu.IsWalking And CurrentSprite(2).Ticker.TickCnt = 0 And _
                CurrentSprite(2).Ticker.Index Mod 2 = 0 Then
            If Dodu.InSnow Then
                SoundPlayer_PlayEffect Audio, SND_STEP_SNOW
            Else
                SoundPlayer_PlayEffect Audio, SND_STEP
            End If
        End If

        ' Draw the complete frame.
        Viewport_Clear ImgBuffer

        DrawLevel ImgBuffer, Levels(CurrentLevel), FALSE
        TickLevel Levels(CurrentLevel)
        If hookReleased Then
            If SpriteSequence_IsFinished(SpriteLevel(DEPTH_LEVEL, hookSquare.col, hookSquare.row)) Then
                DeployRope Levels(CurrentLevel), hookSquare
                Square_Set hookSquare, -1, -1
                Let hookReleased = FALSE
            End If
        End If

        DrawPlayer ImgBuffer, CurrentSprite()
        'DrawLevel ImgBuffer, Levels(CurrentLevel), TRUE
        DrawThermometer ImgBuffer, DEPTH_CONTROLS
        DrawLevelNumber ImgBuffer, DEPTH_CONTROLS

        HighlightBlockKey ImgBuffer, Levels(CurrentLevel), takeP, TRUE
        HighlightBlockKey ImgBuffer, Levels(CurrentLevel), dropP, FALSE
        HighlightBlockKey ImgBuffer, Levels(CurrentLevel), throwP, FALSE
        HighlightBlockKey ImgBuffer, Levels(CurrentLevel), pullP, TRUE

        Viewport_Copy ImgBuffer, MainScreen, EYE_LEFT
        Viewport_Copy ImgBuffer, MainScreen, EYE_RIGHT
        Viewport_Display MainScreen, EYE_NONE
        Viewport_Tick ImgBuffer
        Viewport_Tick MainScreen

    Loop

    GameOver:
    DoGameOver
    End

    Quit:
    SoundPlayer_StopSong Audio
    Cls
    End
End Sub

Sub DoLifSplash
    Viewport_PutSpriteSequence ImgBuffer, TRUE, LifSplash, PtOrigin, FALSE, 0
    Viewport_FadeIn MainScreen, Ceil%(0.5 * FPS)
    Viewport_Wait ImgBuffer, MainScreen, 0.7, FPS
    SpriteSequence_Start LifSplash
    SoundPlayer_PlaySong Audio, SNG_LIF
    Do
        _Limit FPS
        SpriteSequence_Tick LifSplash
        Viewport_PutSpriteSequence ImgBuffer, TRUE, LifSplash, PtOrigin, FALSE, 0
        Viewport_Copy ImgBuffer, MainScreen, EYE_LEFT
        Viewport_Copy ImgBuffer, MainScreen, EYE_RIGHT
        Viewport_Display MainScreen, EYE_NONE
    Loop Until SpriteSequence_IsFinished(LifSplash)
    Viewport_Wait ImgBuffer, MainScreen, 2, FPS
    Viewport_FadeOut MainScreen, Ceil%(0.5 * FPS)
    Viewport_Wait ImgBuffer, MainScreen, 0.5, FPS
    Viewport_Clear MainScreen
    Viewport_Display MainScreen, EYE_NONE
    SoundPlayer_StopSong Audio
End Sub

Sub DoGameOver
    SoundPlayer_StopSong Audio
    SoundPlayer_PlayEffect Audio, SND_GAMEOVER
    Dim pw As Password
    GetPassword pw, CurrentLevel, LastMittens, LastTuque
    Viewport_PutSpriteSequence ImgBuffer, TRUE, Veil, PtOrigin, FALSE, 1
    Viewport_Print ImgBuffer, "GAME OVER", PtOrigin, 2
    Dim x As Integer, pws As String, cardP As Point
    For x = 0 To 3
        Point_Set cardP, 6 + x * 17, 20
        DisplayCard ImgBuffer, TRUE, cardP, pw.Elements(x)
    Next
    Viewport_Copy ImgBuffer, MainScreen, EYE_LEFT
    Viewport_Copy ImgBuffer, MainScreen, EYE_RIGHT
    Viewport_Display MainScreen, EYE_NONE
    Do
        _Limit FPS
    Loop While Not _KeyDown(KEY_ESC)
End Sub

Sub DoCutScene (nb As Integer)

    Viewport_Reset ImgBuffer
    Viewport_Reset MainScreen
    Viewport_SetBackground ImgBuffer, CutScenes(nb), PtOrigin
    Viewport_Clear ImgBuffer
    Viewport_Copy ImgBuffer, MainScreen, EYE_LEFT
    Viewport_Copy ImgBuffer, MainScreen, EYE_RIGHT

    '_PrintMode _KeepBackground , ImgBuffer.Buffer
    Viewport_FadeIn MainScreen, Ceil%(0.5 * FPS)
    'Screen MainScreen.Buffer

    SoundPlayer_PlaySong Audio, SNG_CUTSCENE1

    Dim ps As Ticker
    Ticker_Init ps, 7, FPS, FALSE
    Viewport_Start ImgBuffer
    Viewport_Start MainScreen
    Viewport_Wait ImgBuffer, MainScreen, 0.7, FPS
    Do
        _Limit FPS
        Ticker_Tick ps
        Viewport_Clear ImgBuffer
        Viewport_Tick ImgBuffer
        Viewport_Copy ImgBuffer, MainScreen, EYE_LEFT
        Viewport_Copy ImgBuffer, MainScreen, EYE_RIGHT
        Viewport_Display MainScreen, EYE_NONE
        If IsEsc% Or IsEnter% Then
            Exit Do
        End If
    Loop Until Ticker_IsFinished(ps)
    Viewport_FadeOut MainScreen, Ceil%(0.5 * FPS)
    Viewport_Wait ImgBuffer, MainScreen, 0.5, FPS
    Viewport_Clear ImgBuffer
    Viewport_Clear MainScreen
    Viewport_Display MainScreen, EYE_NONE
End Sub

Sub DoMiniMap
    Dim MapBuffer As Viewport
    Dim ws As Point
    Point_Set ws, Levels(CurrentLevel).Width * MINI_BLOCK_SIZE, Levels(CurrentLevel).Height * MINI_BLOCK_SIZE
    Viewport_Init_Default MapBuffer, ScreenDims, ws, IMG_DEPTH
    Viewport_SetBackground MapBuffer, Backgrounds(Levels(CurrentLevel).Background), PtOrigin
    Viewport_Clear MapBuffer
    DrawMinimap MapBuffer, Levels(CurrentLevel%)
    Viewport_Copy MapBuffer, MainScreen, EYE_LEFT
    Viewport_Copy MapBuffer, MainScreen, EYE_RIGHT
    Viewport_Display MainScreen, EYE_NONE

    ' Wait until key is released
    Kbd_WaitRelease FPS
    Do
        _Limit FPS
        Viewport_Display MainScreen, EYE_NONE
        If _KeyDown(KEY_LEFT) Then
            Let MapBuffer.Pan.x = MapBuffer.Pan.x - 2
        ElseIf _KeyDown(KEY_RIGHT) Then
            Let MapBuffer.Pan.x = MapBuffer.Pan.x + 2
        ElseIf _KeyDown(KEY_UP) Then
            Let MapBuffer.Pan.y = MapBuffer.Pan.y - 2
        ElseIf _KeyDown(KEY_DOWN) Then
            Let MapBuffer.Pan.y = MapBuffer.Pan.y + 2

        ElseIf _KeyDown(KEY_M_UC) Or _KeyDown(KEY_M_LC) Or _KeyDown(KEY_ESC) Then
            Exit Do
        End If
        Viewport_Clear MapBuffer
        DrawMinimap MapBuffer, Levels(CurrentLevel%)
        Viewport_Copy MapBuffer, MainScreen, EYE_NONE
    Loop
    Kbd_WaitRelease FPS
End Sub

Sub DoPause
    Dim p As Point
    Point_Set p, 30, 24
    Viewport_Print ImgBuffer, " PAUSE ", p, 0
    Viewport_Copy ImgBuffer, MainScreen, EYE_NONE
    Viewport_Display MainScreen, EYE_NONE

    ' Wait for the SPACE that invoked us to be released
    Dim k As Long
    Do
        _Limit FPS
        k = _KeyHit
    Loop While k <> KEY_SPACE
End Sub
' --------------------------
' Ticks animations
' --------------------------
Sub TickLevel (m As LevelMap)
    Dim col As Integer, row As Integer, layer As Integer
    For layer = 0 To IMG_DEPTH - 1
        For col = 0 To m.Width - 1
            For row = 0 To m.Height - 1
                SpriteSequence_Tick SpriteLevel(layer, col, row)
            Next
        Next
    Next
    If m.WithSun Then
        SpriteSequence_Tick Sun
        ' Update melting tickers only if the sun is there
        Dim sq As Square
        For col = 0 To m.Width - 1
            For row = 0 To m.Height - 1
                Square_Set sq, col, row
                If IsInSun(col, row, m) And CanMelt(col, row, m) Then
                    If Not Ticker_IsRunning(MeltingTickers(col, row)) Then
                        Ticker_Start MeltingTickers(col, row)
                        Select Case m.Topo(col, row)
                            Case TILE_BLOCK_W
                                Let m.Topo(col, row) = TILE_BLOCK_MELTING1
                            Case TILE_BLOCK_MELTING1_COLD
                                Let m.Topo(col, row) = TILE_BLOCK_MELTING1
                            Case TILE_BLOCK_MELTING2_COLD
                                Let m.Topo(col, row) = TILE_BLOCK_MELTING2
                            Case TILE_BLOCK_MELTING3_COLD
                                Let m.Topo(col, row) = TILE_BLOCK_MELTING3
                            Case Else
                                Let m.Topo(col, row) = TILE_BLOCK_MELTING1
                        End Select
                        ClearSpriteSquare sq
                        SetSpriteSquare Levels(CurrentLevel), FALSE, col, row, Levels(CurrentLevel).Topo(col, row)
                    Else
                        Ticker_Tick MeltingTickers(col, row)
                        If Ticker_IsFinished(MeltingTickers(col, row)) Then
                            Ticker_Reset MeltingTickers(col, row)
                            Select Case m.Topo(col, row)
                                Case TILE_BLOCK_MELTING1
                                    Let m.Topo(col, row) = TILE_BLOCK_MELTING2
                                Case TILE_BLOCK_MELTING2
                                    Let m.Topo(col, row) = TILE_BLOCK_MELTING3
                                Case TILE_BLOCK_MELTING3
                                    Let m.Topo(col, row) = TILE_NOTHING
                            End Select
                            ClearSpriteSquare sq
                            SetSpriteSquare Levels(CurrentLevel), FALSE, col, row, Levels(CurrentLevel).Topo(col, row)
                            Ticker_Start MeltingTickers(col, row)
                        End If
                    End If
                ElseIf Ticker_IsRunning(MeltingTickers(col, row)) Then
                    Select Case m.Topo(col, row)
                        Case TILE_BLOCK_MELTING1
                            Let m.Topo(col, row) = TILE_BLOCK_MELTING1_COLD
                        Case TILE_BLOCK_MELTING2
                            Let m.Topo(col, row) = TILE_BLOCK_MELTING2_COLD
                        Case TILE_BLOCK_MELTING3
                            Let m.Topo(col, row) = TILE_BLOCK_MELTING3_COLD
                    End Select
                    ClearSpriteSquare sq
                    SetSpriteSquare Levels(CurrentLevel), FALSE, col, row, Levels(CurrentLevel).Topo(col, row)
                    Ticker_Stop MeltingTickers(col, row)
                End If
            Next
        Next
    End If
End Sub

Sub MovePlayer (v As Viewport, p_to As Point)
    If CurrentTrajectory% = -1 And WalkingTicker.TickCnt <> 0 Then Exit Sub
    If p_to.x < 0 Then Dodu.ToLeft = TRUE
    If p_to.x > 0 Then Dodu.ToLeft = FALSE
    ' Otherwise, leave in its current state
    Let CurrentSprite(0).Flipped = Dodu.ToLeft
    Let CurrentSprite(1).Flipped = Dodu.ToLeft
    Let CurrentSprite(2).Flipped = Dodu.ToLeft
    Let CurrentSprite(3).Flipped = Dodu.ToLeft
    Let CurrentSprite(4).Flipped = Dodu.ToLeft
    Dim ScreenPos As Point
    Viewport_PointToScreen v, Dodu.LevPos, ScreenPos
    Let Dodu.LevPos.x = Dodu.LevPos.x + (p_to.x * WALKING_SPEED)
    Let Dodu.LevPos.y = Dodu.LevPos.y + (p_to.y * WALKING_SPEED)
    If p_to.x <> 0 Then
        Select Case Dodu.ToLeft
            Case FALSE ' Going right, x > 0
                If ScreenPos.x >= ScreenDims.x - (ScreenDims.x / 3 + PLAYER_WIDTH) Then
                    'Let v.Pan.x = _Min(v.Pan.x + (p_to.x * WALKING_SPEED#), M_W% * BLOCK_SIZE%)
                    Viewport_MovePan v, p_to
                End If
            Case TRUE ' Going left, x < 0
                If ScreenPos.x <= ScreenDims.x / 3 Then
                    Viewport_MovePan v, p_to
                End If
        End Select
    End If
    If p_to.y > 0 Then '   Going down, y > 0
        If ScreenPos.y >= ScreenDims.y - (ScreenDims.y / 3 + PLAYER_HEIGHT) Then
            Viewport_MovePan v, p_to
            'Let v.Pan.y = _Min(v.Pan.y + (p_to.y * WALKING_SPEED#), M_H% * BLOCK_SIZE%)
        End If
    ElseIf p_to.y < 0 Then '  Going up, y < 0
        If ScreenPos.y <= ScreenDims.y / 3 Then
            Viewport_MovePan v, p_to
        End If
    End If
End Sub


Sub GetDoduSprite (s() As SpriteSequence, DoduNow As Player, DoduPast As Player)
    If PlayerChanged(DoduNow, DoduPast) Then
        'Tuque
        Let s(0) = SprDodTuque(Abs(DoduNow.IsWalking), Abs(DoduNow.HasTuque))
        Let s(0).Flipped = DoduNow.ToLeft
        'Head
        If Dodu.Temp < 3 Then
            Let s(1) = SprDodHead(Abs(DoduNow.IsWalking), SPR_FREEZING)
        Else
            If DoduNow.IsPanting Then
                Let s(1) = SprDodHead(SPR_NOT_WALKING, SPR_PANTING)
                Let s(1).Flipped = DoduNow.ToLeft
            ElseIf DoduNow.IsLooking Then
                Dim screenpt As Point
                Viewport_PointToScreen ImgBuffer, Dodu.LevPos, screenpt
                Let s(1) = SprDodHead(SPR_NOT_WALKING, SPR_LOOKING_THERMO)
                'If screenpt.y >= 20 Then
                '  Let s(1) = SPR_DOD_HEAD(SPR_NOT_WALKING, SPR_LOOKING_THERMO)
                'Else
                '  Let s(1) = SPR_DOD_HEAD(SPR_NOT_WALKING, SPR_LOOKING_THERMO_UP)
                'End If
                Let s(1).Flipped = DoduNow.ToLeft
                SpriteSequence_Start s(1)
            Else
                'Adding Hasboots sets the index to 0 if set to true
                Let s(1) = SprDodHead(Abs(DoduNow.IsWalking), _Max(0, Abs(DoduNow.InSnow) + DoduNow.HasBoots))
                Let s(1).Flipped = DoduNow.ToLeft
            End If
        End If
        'Body
        Dim lastindex As Integer
        If DoduNow.IsPanting Then Let lastindex = 1
        If DoduNow.IsThrowing Then Let lastindex = 2
        Let s(2) = SprDodBody(Abs(DoduNow.IsWalking), Abs(DoduNow.HasBlock), Abs(DoduNow.HasMittens), lastindex)
        Let s(2).Flipped = DoduNow.ToLeft
        If DoduNow.IsThrowing Then
            SpriteSequence_Stop s(2)
            SpriteSequence_Start s(2)
        End If
        'Backpack
        If DoduNow.IsThrowing Then
            Let lastindex = 0 ' The backpack is included in the throwing sprites
        Else
            Let lastindex = DoduNow.HasBackpack
        End If
        Let s(3) = SprDodBackpack(Abs(DoduNow.IsWalking), lastindex)
        Let s(3).Flipped = DoduNow.ToLeft
        SpriteSequence_Start s(3)
        'Feet
        Dim idx As Integer
        If Dodu.IsWalking Then Let idx = 1
        If Dodu.IsPanting Then Let idx = 2
        If Dodu.IsThrowing Then Let idx = 3
        Let s(4) = SprDodFeet(idx, Abs(DoduNow.HasBlock), Abs(DoduNow.HasBoots))
        Let s(4).Flipped = DoduNow.ToLeft
        SpriteSequence_Start s(4)
        'Copy state
        Let DoduPast = DoduNow
    End If
End Sub


Sub GetDoduCenter (p As Point)
    Point_Set p, Dodu.LevPos.x + (PLAYER_WIDTH / 2), Dodu.LevPos.y + (PLAYER_HEIGHT / 2)
End Sub

Sub DoPasswordInput (rst As RestorePoint)
    SoundPlayer_StopSong Audio
    SoundPlayer_PlaySong Audio, SNG_CARDS
    Dim PwBuffer As Viewport, ws As Point
    Point_Set ws, ScreenDims.x, 1000
    Viewport_Init_Default PwBuffer, ScreenDims, ws, IMG_DEPTH
    Viewport_Clear PwBuffer
    Dim prlx As Point, scroffset As Point
    Point_Set prlx, 2, 2
    Viewport_SetBackground PwBuffer, Backgrounds(2), prlx
    Dim x As Integer, y As Integer, p As Point, q As Point
    Dim down As Point, up As Point
    Dim coord_row As Integer, coord_col As Integer
    Dim selection(4) As Integer
    Dim selindex As Integer
    Let selindex = 0
    Let coord_row = 0
    Let coord_col = 0
    Do
        _Limit FPS

        Viewport_Clear PwBuffer
        Viewport_Tick PwBuffer

        ' Show cards
        Point_Set up, 0, -4
        Point_Set down, 0, 4
        For y = 0 To 12
            For x = 0 To 3
                Point_Set p, ScreenOffset.x + x * (CARD_WIDTH + 2) + 5, ScreenOffset.y + y * CARD_HEIGHT
                DisplayCard PwBuffer, FALSE, p, x * 13 + y
            Next
        Next

        ' Show previously selected cards
        Dim n As Integer, scr As Integer, scc As Integer
        For n = 0 To selindex - 1
            Let scr = selection(n) Mod 13
            Let scc = selection(n) \ 13
            Point_Set p, ScreenOffset.x + scc * (CARD_WIDTH + 2) + 5, ScreenOffset.y + scr * CARD_HEIGHT
            Point_Set q, ScreenOffset.x + p.x + CARD_WIDTH, ScreenOffset.y + p.y + CARD_HEIGHT
            Viewport_Line PwBuffer, FALSE, p, q, ColorHighlight2, TRUE, FALSE, 1
        Next

        ' Show selected card
        Point_Set p, ScreenOffset.x + coord_col * (CARD_WIDTH + 2) + 5, ScreenOffset.y + coord_row * CARD_HEIGHT
        Point_Set q, ScreenOffset.x + p.x + CARD_WIDTH, ScreenOffset.y + p.y + CARD_HEIGHT
        Viewport_Line PwBuffer, FALSE, p, q, ColorHighlight, TRUE, FALSE, 1

        Viewport_Copy PwBuffer, MainScreen, EYE_NONE
        Viewport_Display MainScreen, EYE_NONE

        ReadJoystick
        Dim moves As Integer: Let moves = FALSE
        If IsDown% Then
            Let coord_row = Clamp%(coord_row + 1, 0, 12)
            SoundPlayer_PlayEffect Audio, SND_TICK
            Kbd_WaitRelease FPS
            Let moves = TRUE
        ElseIf IsUp% Then
            Let coord_row = Clamp%(coord_row - 1, 0, 12)
            SoundPlayer_PlayEffect Audio, SND_TICK
            Kbd_WaitRelease FPS
            Let moves = TRUE
        ElseIf IsLeft% Then
            Let coord_col = Clamp%(coord_col - 1, 0, 3)
            SoundPlayer_PlayEffect Audio, SND_TICK
            Kbd_WaitRelease FPS
            Let moves = TRUE
        ElseIf IsRight% Then
            Let coord_col = Clamp%(coord_col + 1, 0, 3)
            SoundPlayer_PlayEffect Audio, SND_TICK
            Kbd_WaitRelease FPS
            Let moves = TRUE
        End If
        If moves Then
            Point_Set p, ScreenOffset.x + coord_col * (CARD_WIDTH + 2) + 5, ScreenOffset.y + coord_row * 22
            Viewport_ScrollCenter PwBuffer, p, 6
        End If
        If _KeyDown(KEY_ENTER) Then
            Let selection(selindex) = coord_col * 13 + coord_row
            Let selindex = selindex + 1
            SoundPlayer_PlayEffect Audio, SND_TACK
            Kbd_WaitRelease FPS
            If selindex = 4 Then
                Screen 0
                LookupPassword rst, selection()
                If rst.Level < 0 Then
                    SoundPlayer_PlayEffect Audio, SND_WRONG1
                Else
                    SoundPlayer_PlayEffect Audio, SND_LEVELUP
                End If
                SoundPlayer_StopSong Audio
                Exit Sub
            End If
        End If
        If _KeyDown(KEY_SPACE) Then
            SoundPlayer_StopSong Audio
            Exit Sub
        End If
    Loop
    SoundPlayer_StopSong Audio
End Sub

Sub DoIntroduction (rst As RestorePoint)

    Dim p As Point
    Let rst.Level = -1
    Dim sel As Integer, n As Integer, h As Integer
    Dim Flakes(50) As Point, downP As Point
    Dim HeightsInit(ScreenDims.x) As Integer, Heights(ScreenDims.x) As Integer
    Dim FlakesTickers(50) As Ticker, ShakeTicker As Ticker
    Ticker_Init ShakeTicker, 15, 1, TRUE
    If ScreenDims.x = SCREEN_GAMEBUINO_X Then
        Restore SplashShape_GMB:
    Else
        Restore SplashShape_PC:
    End If
    For n = 0 To ScreenDims.x - 1
        Read h
        Let Heights(n) = h
        Let HeightsInit(n) = h
    Next
    Point_Set downP, 0, 1
    For n = 0 To 49
        Point_Set Flakes(n), Floor%(Rnd * ScreenDims.x), Floor%(Rnd * ScreenDims.y)
        Ticker_Init FlakesTickers(n), 2, Int(Rnd * 2) + 2, TRUE
    Next
    Viewport_Reset ImgBuffer
    Viewport_Reset MainScreen
    Viewport_SetBackground ImgBuffer, SplashScreen, PtOrigin
    SpriteSequence_Start SplashScreen
    SoundPlayer_PlaySong Audio, SNG_BIERE
    Dim yoffset As Integer
    Do
        _Limit FPS
        Viewport_Clear ImgBuffer
        Viewport_Clear MainScreen
        Ticker_Tick ShakeTicker
        If ShakeTicker.Index < 3 Then
            Let yoffset = 1
        Else
            Let yoffset = 0
        End If
        For n = 0 To 49
            If FlakesTickers(n).TickCnt = 0 Then
                Point_Add Flakes(n), downP
                If Heights(Flakes(n).x) >= 0 _AndAlso Flakes(n).y = Heights(Flakes(n).x) - 1 Then
                    If Flakes(n).x > 0 _AndAlso (Heights(Flakes(n).x - 1) = -1 _OrElse Heights(Flakes(n).x - 1) - Heights(Flakes(n).x) >= 3) Then
                        Let Flakes(n).x = Flakes(n).x - 1
                    ElseIf Flakes(n).x < ScreenDims.x - 1 _AndAlso (Heights(Flakes(n).x + 1) = -1 _OrElse Heights(Flakes(n).x + 1) - Heights(Flakes(n).x) >= 3) Then
                        Let Flakes(n).x = Flakes(n).x + 1
                    Else
                        Let Heights(Flakes(n).x) = Heights(Flakes(n).x) - 1
                        Point_Set Flakes(n), Int(Rnd * ScreenDims.x%), -Int(Rnd * 5)
                    End If
                End If
            ElseIf Heights(Flakes(n).x) < 0 Then
                Point_Add Flakes(n), downP
                If Flakes(n).y >= ScreenDims.y Then
                    Point_Set Flakes(n), Int(Rnd * ScreenDims.x%), -Int(Rnd * 5)
                End If
            End If
            Viewport_LineC ImgBuffer, TRUE, Flakes(n).x, Flakes(n).y + yoffset, Flakes(n).x, Flakes(n).y + yoffset, ColorSnow, FALSE, FALSE, 0
            Ticker_Tick FlakesTickers(n)
        Next
        For n = 0 To ScreenDims.x - 1
            Viewport_LineC ImgBuffer, TRUE, n, HeightsInit(n) + yoffset - 1, n, Heights(n) + yoffset, ColorSnow, TRUE, FALSE, 0
        Next
        If sel = 0 Then
            Viewport_LineC ImgBuffer, TRUE, 23 + ScreenOffset.x, 45 + ScreenOffset.y, 39 + ScreenOffset.x, 56 + ScreenOffset.y, ColorHighlight2, TRUE, FALSE, 0
        Else
            Viewport_LineC ImgBuffer, TRUE, 40 + ScreenOffset.x, 45 + ScreenOffset.y, 56 + ScreenOffset.x, 56 + ScreenOffset.y, ColorHighlight2, TRUE, FALSE, 0
        End If
        Viewport_Tick ImgBuffer
        Viewport_Copy ImgBuffer, MainScreen, EYE_LEFT
        Viewport_Copy ImgBuffer, MainScreen, EYE_RIGHT
        Viewport_Tick MainScreen
        Viewport_Display MainScreen, EYE_NONE
        If IsLeft% Or IsRight% Then
            Let sel = (sel + 1) Mod 2
            SoundPlayer_PlayEffect Audio, SND_TICK
            Kbd_WaitRelease FPS
        ElseIf IsEsc% Then
            SoundPlayer_StopSong Audio
            Cls
            End
        ElseIf IsButton1% Then
            If sel = 1 Then
                Kbd_WaitRelease FPS
                SoundPlayer_StopSong Audio
                DoPasswordInput rst
                If rst.Level < 0 Then
                    Exit Do
                Else ' Valid password
                    SoundPlayer_StopSong Audio
                    Exit Sub
                End If
            Else
                SoundPlayer_StopSong Audio
                Exit Sub
            End If
        End If
    Loop
End Sub

Sub Initiate_Trajectory (index As Integer, flipped As Integer)
    If CurrentTrajectory >= 0 Then
        Exit Sub 'Trajectory already running, ignore
    End If
    Let CurrentTrajectory = index
    Trajectory_Reset Trajectories(CurrentTrajectory)
    Trajectory_Start Trajectories(CurrentTrajectory)
    Let Trajectories(CurrentTrajectory).Flipped = flipped
End Sub

Sub Tick_Trajectory (p As Point)
    If CurrentTrajectory% >= 0 And CurrentTrajectory% < 100 Then
        Trajectory_Tick Trajectories(CurrentTrajectory), p
    End If
End Sub

Sub InitializeMeltingTickers
    Dim col As Integer, row As Integer
    For row = 0 To MAP_HEIGHT - 1
        For col = 0 To MAP_WIDTH - 1
            Ticker_Init MeltingTickers(col, row), MELTING_TIME, FPS, FALSE
            Ticker_Stop MeltingTickers(col, row)
        Next
    Next
End Sub

' --------------------------
' Includes (implementations)
' --------------------------
'$IncludeOnce
'$Include:'Utils.bm'
'$Include:'Geometry.bm'
'$Include:'Ticker.bm'
'$Include:'Sprites.bm'
'$Include:'Fonts.bm'
'$Include:'Sounds.bm'
'$Include:'Keyboard.bm'
'$Include:'LevelMaps.bm'
'$Include:'Levels.bm'
'$Include:'Gameplay.bm'
'$Include:'Passwords.bm'
'$Include:'Assets.bm'
