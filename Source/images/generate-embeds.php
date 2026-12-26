<?php
/**
 * Generates assets/Images.bm: the $Embed instructions and the lookup function
 * for every image that the game loads.
 *
 * Usage: php images/generate-embeds.php [--check] [--strict] [--missing]
 *   --check   don't write anything; exit with 1 if Images.bm is out of date
 *   --strict  exit with 1 if a video mode has missing images
 *   --missing list all the missing images (otherwise, only when 10 or fewer)
 *
 * The list of images comes from the source code. In all the .bas, .bi and .bm
 * files, the script looks for:
 *   - ImgDir$ + "/level/Pole.png"              -> one image per video mode
 *   - ImgDir$ + "/splash/Title" + SizeSuffix   -> same, once for each value
 *                                                 given to that variable
 *   - "ega/gui/Btn_L.png"                      -> that image only
 *
 * PNG and GIF are interchangeable: if the code asks for Card.gif and there is
 * a Card.png, the PNG is embedded (and the code still finds it as Card.gif).
 */

const MODES = ['cga', 'ega', 'her', 'mcga', 'ti83'];

$root   = dirname(__DIR__);              // the Source folder
$output = "$root/assets/Images.bm";
$check  = in_array('--check', $argv);
$strict = in_array('--strict', $argv);
$list   = in_array('--missing', $argv);
foreach (array_slice($argv, 1) as $arg)
{
    if (!in_array($arg, ['--check', '--strict', '--missing']))
        fail("Unknown option: $arg");
}

$wanted  = find_requested_images(read_sources($root, $output));
$embeds  = [];                           // mode => [handle => file]
$cases   = [];                           // mode => [handle => [keys]]
$missing = [];                           // mode => [keys]
$seen    = [];                           // lowercase handle => file

foreach (MODES as $mode)
{
    $embeds[$mode] = $cases[$mode] = $missing[$mode] = [];
    foreach ($wanted[$mode] as $key)
    {
        $file = find_image("$root/images", $key);
        if ($file === null)
        {
            $missing[$mode][] = $key;
            continue;
        }
        $handle = make_handle($file);
        $id = strtolower($handle);
        if (isset($seen[$id]) && $seen[$id] !== $file)
            fail("$file and {$seen[$id]} would both get the handle $handle; rename one of them");
        $seen[$id] = $file;
        $embeds[$mode][$handle] = $file;
        $cases[$mode][$handle][] = $key;
    }
}

$code = render($embeds, $cases);
$old  = file_exists($output) ? file_get_contents($output) : '';
$status = 0;

if ($old === $code)
    echo "assets/Images.bm is up to date\n";
elseif ($check)
{
    echo "assets/Images.bm is OUT OF DATE\n";
    $status = 1;
}
else
{
    if (file_put_contents($output, $code) === false)
        fail("Cannot write $output");
    echo "assets/Images.bm written\n";
}

foreach (MODES as $mode)
{
    printf("%-5s %3d embedded, %3d missing\n", $mode, count($embeds[$mode]), count($missing[$mode]));
    if ($list || count($missing[$mode]) <= 10)
        foreach ($missing[$mode] as $key)
            echo "        $key\n";
    if ($strict && $missing[$mode])
        $status = 1;
}
exit($status);

// ---------------------------------------------------------------------------

function fail($message)
{
    fwrite(STDERR, "ERROR: $message\n");
    exit(2);
}

/** Returns [relative path => array of lines], with the comments removed. */
function read_sources($root, $output)
{
    $sources = [];
    $it = new RecursiveIteratorIterator(
        new RecursiveDirectoryIterator($root, FilesystemIterator::SKIP_DOTS));
    foreach ($it as $file)
    {
        $path = $file->getPathname();
        if (!preg_match('/\.(bas|bi|bm)$/i', $path) || $path === $output)
            continue;
        $lines = preg_split('/\r\n|\r|\n/', file_get_contents($path));
        // A comment starts at the first ' that is not inside a string
        $sources[substr($path, strlen($root) + 1)] =
            preg_replace('/^((?:[^"\']|"[^"]*")*)\'.*$/', '$1', $lines);
    }
    ksort($sources);
    return $sources;
}

/** Returns [mode => sorted list of keys such as "ega/level/Pole.png"]. */
function find_requested_images($sources)
{
    // Every string given to a variable, for names built with SizeSuffix
    $values = [];
    foreach ($sources as $lines)
        foreach ($lines as $line)
            if (preg_match('/^\s*(?:Let\s+)?(\w+)\$?\s*=\s*"([^"]*)"\s*$/i', $line, $m))
                $values[strtolower($m[1])][$m[2]] = true;

    $keys = array_fill_keys(MODES, []);
    $modes = implode('|', MODES);
    foreach ($sources as $path => $lines)
    {
        foreach ($lines as $i => $line)
        {
            // Images of the current video mode
            $uses = preg_match_all('/\bImgDir\$?\s*\+/i', $line);
            $found = preg_match_all('/\bImgDir\$?\s*\+\s*"\/([^"]+)"(?:\s*\+\s*(\w++)\$?+)?+(?!\s*\+)/i',
                $line, $matches, PREG_SET_ORDER);
            if ($uses !== $found)
                fail("$path, line " . ($i + 1) . ": cannot tell which image this loads:\n  " . trim($line));
            foreach ($matches as $m)
            {
                $endings = [''];
                if (isset($m[2]))
                {
                    $name = strtolower($m[2]);
                    if (!isset($values[$name]))
                        fail("$path, line " . ($i + 1) . ": no string value found for {$m[2]}");
                    $endings = array_keys($values[$name]);
                }
                foreach (MODES as $mode)
                    foreach ($endings as $ending)
                        $keys[$mode]["$mode/{$m[1]}$ending"] = true;
            }
            // Images of one specific video mode
            preg_match_all("/\"(($modes)\/[^\"]+\.(?:png|gif|ico))\"/", $line, $matches, PREG_SET_ORDER);
            foreach ($matches as $m)
                $keys[$m[2]][$m[1]] = true;
        }
    }
    foreach ($keys as $mode => $set)
    {
        $list = array_keys($set);
        natcasesort($list);
        $keys[$mode] = array_values($list);
    }
    return $keys;
}

/** Returns the file to embed for a key, or null if there is none. */
function find_image($folder, $key)
{
    $candidates = [$key];
    if (preg_match('/^(.*)\.(png|gif)$/', $key, $m))
        $candidates = ["{$m[1]}.png", "{$m[1]}.gif"];
    foreach ($candidates as $file)
        if (is_file("$folder/$file"))
            return $file;
    return null;
}

/** ega/level/BlockBlue_hook_L.png -> egaLevelBlockBlueHookLPng */
function make_handle($file)
{
    $words = preg_split('/[^A-Za-z0-9]+/', $file);
    return $words[0] . implode('', array_map('ucfirst', array_slice($words, 1)));
}

function render($embeds, $cases)
{
    $out = <<<'BM'
'-----------------------------------------------------------------------------
'    Dodu, an old-school QuickBasic game
'    Copyright (C) 1994-2026  Sylvain Hall@EACUTE@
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

' GENERATED FILE, DO NOT EDIT: run "php images/generate-embeds.php" instead.
' Each image that the game loads is embedded in the executable with $Embed,
' and looked up by its path relative to images/.

BM;
    $out = str_replace('@EACUTE@', "\xE9", $out);      // windows-1252
    foreach (MODES as $mode)
    {
        $out .= "\n' " . strtoupper($mode) . "\n";
        foreach ($embeds[$mode] as $handle => $file)
            $out .= "\$Embed:'./images/$file','$handle'\n";
    }
    $out .= "\nFunction EmbeddedImage\$ (assetName As String)\n    Select Case assetName\n";
    foreach (MODES as $mode)
    {
        foreach ($cases[$mode] as $handle => $keys)
        {
            $out .= '        Case "' . implode('", "', $keys) . "\"\n";
            $out .= "            Let EmbeddedImage\$ = _Embedded\$(\"$handle\")\n";
        }
    }
    $out .= "        Case Else\n            Let EmbeddedImage\$ = \"\"\n    End Select\nEnd Function\n";
    return $out;
}
