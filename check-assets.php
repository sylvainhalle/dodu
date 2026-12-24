<?php
$root = __DIR__ . "/Source/images";
$reference = "ega";
$modes = ["cga"];//, "mcga", "her"];

// Process command line arguments
$to_set = "";
$copy = false;
$toloc = false;
$dryrun = false;
foreach ($argv as $arg)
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
	}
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

$referenceAssets = getAssets("$root/$reference");
$missingCount = array_fill_keys($modes, 0);
$wrongCount = array_fill_keys($modes, 0);

printf("%-45s", "Asset");
foreach ($modes as $mode) {
    printf(" %-6s", strtoupper($mode));
}
echo "\n", str_repeat("-", 70), "\n";

$fallbacks = array(
	"ega" => array(),
	"cga" => array("ega"),
	"her" => array("cga", "ega"),
	"mcga" => array("her", "cga", "ega"),
);
if (!$toloc)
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
        	if (!$missing)
        	{
				$modeline = exec(sprintf("identify -verbose \"%s\" | grep -i Mode", "$root/$mode/$asset"));
				list($dummy, $mode) = explode(":", $modeline);
				if (trim(strtolower($mode)) !== $mode)
				{
					$wrongCount[$mode]++;
					$wrong[$mode] = true;
				}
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
        "  %-5s: %d / %d missing\n",
        strtoupper($mode),
        $missingCount[$mode],
        count($referenceAssets)
    );
}
?>
