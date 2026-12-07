<?php

$infile = "Clouds_2.png";
//for ($i = 0; $i < 160; $i++)
for ($i = 159; $i >= 0; $i--)
{
	exec(sprintf("magick %s -crop 160x128+%d+0 /tmp/cropped_%03d.png", $infile, $i, $i));
}
exec("convert +append /tmp/cropped*.png Clouds2_animated.png");

?>
