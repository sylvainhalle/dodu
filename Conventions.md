# Dodu source conventions (set Nov 2026)

- Indentation: 4 spaces per level. `Select Case` body: `Case` +1, statements +2. Continuation lines (` _`): +1 level (+2 when continuing an `If`/`ElseIf`/`While` condition). Labels and `Data` blocks at column 0.
- Keywords and QB64 built-ins in Title Case as the QB64 IDE writes them (`Sub`, `End If`, `ElseIf`, `_KeyDown`, `UBound`).
- Constants: UPPER_SNAKE_CASE. Type suffix only on the `Const` line (`Const BLOCK_SIZE% = 11`); every reference uses the bare name (`BLOCK_SIZE`).
- Constant prefixes: `KEY_*` (keyboard codes), `JOY_*` (joystick buttons), `TILE_*` (level map symbols), `SLOPE_*` (snow slopes), `MAP_WIDTH`/`MAP_HEIGHT`, plus existing `LVL_`, `SPR_`, `SND_`, `SNG_`, `TRJ_`, `COLOR_`, `DEPTH_`, `IMG_MODE_`, `SCANLINES_`, `EYE_`.
- Global (`Dim Shared`) variables: PascalCase (`ScreenDims`, `CurrentLevel`, `ImgDir$`, `PtOrigin`). Editor clipboard: `ClipboardLevel`, `ClipboardTopLeft`, `ClipboardBotRight`.
- `CurrentLevel` is a variable in both Dodu.bas and Editor.bas (Editor keeps it at 0), because shared assets/Counter.bm reads it.
- Every Sub/Function in a .bi file has a doc block:
  ```
  '**
  '* Description.
  '**
  Declare Sub Name (...)
  ```
  Declare lines mirror the actual .bm signatures (QB64 ignores non-library Declares, so stale ones don't cause errors — keep them in sync by hand).
- Images (Dec 2026): all graphics are embedded with `$Embed` in assets/Images.bm. Each image is keyed by its path relative to images/ (e.g. `"ega/level/Pole.png"`); handle = that path in camelCase with separators dropped (`egaLevelPolePng`). `EmbeddedImage$(key)` maps key → `_Embedded$("handle")`; loaders are `SpriteSequence_InitEmbedded` and `BitmapFont_LoadEmbedded` (`_LoadImage(..., "memory")`). `ImgDir$` is just the video-mode folder name (`ImgMode$`). Adding an image = one `$Embed` line + one `Case` in Images.bm.

---

Written with the help of _Claude_ from an analysis of the existing source code.