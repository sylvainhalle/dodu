<?php
$root = __DIR__ . "/Source/images";
$reference = "mcga";
$modes = ["her"];//, "mcga", "her"];

// Process command line arguments. The reference and the modes to check can be
// given there instead of above, e.g.: check-assets.php --reference=ega cga mcga
$to_set = "";
$copy = false;
$toloc = false;
$dryrun = false;
$arg_modes = [];
foreach (array_slice($argv, 1) as $arg)
{
	switch ($arg)
	{
		case "--copy":
				$copy = true;
				break;
		case "--toloc":
				$toloc = true;
				break;
		case "--dryrun":
				$dryrun = true;
				break;
		default:
				if (preg_match('/^--reference=(\w+)$/', $arg, $matches))
					$reference = $matches[1];
				elseif (preg_match('/^\w+$/', $arg))
					$arg_modes[] = $arg;
				else
					exit("Unknown argument: $arg\n");
				break;
	}
}
if ($arg_modes)
	$modes = $arg_modes;
foreach (array_merge([$reference], $modes) as $mode)
{
	if (!is_dir("$root/$mode"))
		exit("Unknown video mode: $mode\n");
}

function getAssets(string $directory): array
{
    $assets = [];

    if (!is_dir($directory)) {
        return $assets;
    }

    $iterator = new RecursiveIteratorIterator(
        new RecursiveDirectoryIterator(
            $directory,
            FilesystemIterator::SKIP_DOTS
        )
    );

    foreach ($iterator as $file) {
        if (!$file->isFile()) {
            continue;
        }

        if (strtolower($file->getExtension()) !== "png") {
            continue;
        }

        $relative = substr(
            $file->getPathname(),
            strlen($directory) + 1
        );

        $assets[] = $relative;
    }

    sort($assets);
    return $assets;
}

/**
 * Returns the video mode written in the comment of a PNG file ("VideoMode: CGA"),
 * in lowercase, or an empty string if there is none.
 */
function getVideoMode(string $filename): string
{
    $data = file_get_contents($filename);
    $pos = 8; // Skip the PNG signature
    while ($pos + 8 <= strlen($data)) {
        $length = unpack("N", substr($data, $pos, 4))[1];
        $type = substr($data, $pos + 4, 4);
        if ($type === "tEXt" || $type === "iTXt") {
            $text = substr($data, $pos + 8, $length);
            if (preg_match('/^comment\0.*?Mode:\s*(\w+)/is', $text, $matches)) {
                return strtolower($matches[1]);
            }
        }
        $pos += $length + 12;
    }
    return "";
}

$referenceAssets = getAssets("$root/$reference");
$missingCount = array_fill_keys($modes, 0);
$wrongCount = array_fill_keys($modes, 0);

printf("%-45s", "Asset");
foreach ($modes as $mode) {
    printf(" %-7s", strtoupper($mode));
}
echo "\n", str_repeat("-", 70), "\n";

$fallbacks = array(
	"ega" => array(),
	"cga" => array("ega"),
	"her" => array("cga", "ega"),
	"mcga" => array("her", "cga", "ega"),
);
if ($copy && !$toloc && !$dryrun && !is_dir("/tmp/sprites"))
	mkdir("/tmp/sprites");
foreach ($referenceAssets as $asset) {
    $missing = [];
    $wrong = [];

    foreach ($modes as $mode) {
        $exists = is_file("$root/$mode/$asset");
        $copied = false;
        if (!$exists)
        {
            if ($copy)
            {
            	foreach ($fallbacks[$mode] as $fbmode)
            	{
            		if (is_file("$root/$fbmode/$asset"))
            		{
            			$asefile = str_replace("png", "ase", $asset);
            			$target_file = $toloc ? "$root/$mode/$asset" : "/tmp/sprites/".basename($asset);
            			if ($dryrun)
            			{
            				echo sprintf("%s -> %s\n", "$root/$fbmode/$asset", $target_file);
            			}
            			else
            			{
            				copy("$root/$fbmode/$asset", $target_file);
            				if (file_exists("$root/$fbmode/$asefile"))
            				{
            					copy("$root/$fbmode/$asefile", str_replace("png", "ase", $target_file));
            				}
            			}
            			break;
            		}
            	}
            }
            if (!$copied)
            {
            	$missingCount[$mode]++;
            	$missing[$mode] = true;
            }
        }
        else
        {
        	// The comment in the file must name the folder's video mode
        	if (getVideoMode("$root/$mode/$asset") !== $mode)
        	{
        		$wrongCount[$mode]++;
        		$wrong[$mode] = true;
        	}
        }
    }

    // Only display incomplete assets
    if (!$missing && !$wrong) {
        continue;
    }

    printf("%-45s", $asset);

    foreach ($modes as $mode) {
        printf(
            " %-7s",
            isset($missing[$mode]) ? "MISSING" : (isset($wrong[$mode]) ? "WRONG" : "OK")
        );
    }

    echo "\n";
}

echo "\nSummary:\n";

foreach ($modes as $mode) {
    printf(
        "  %-5s: %d missing, %d wrong, out of %d\n",
        strtoupper($mode),
        $missingCount[$mode],
        $wrongCount[$mode],
        count($referenceAssets)
    );
}
?>
