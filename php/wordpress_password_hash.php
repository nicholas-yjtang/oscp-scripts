<?php
$itoa64 = "./0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz";
$encode64 = function($src, $count) use ($itoa64) {
    $out = ""; $i = 0;
    while ($i < $count) {
        $val = ord($src[$i++]);
        $out .= $itoa64[$val & 0x3f];
        if ($i < $count) $val |= ord($src[$i]) << 8;
        $out .= $itoa64[($val >> 6) & 0x3f];
        if ($i++ >= $count) break;
        if ($i < $count) $val |= ord($src[$i]) << 16;
        $out .= $itoa64[($val >> 12) & 0x3f];
        if ($i++ >= $count) break;
        $out .= $itoa64[($val >> 18) & 0x3f];
    }
    return $out;
};

$pw = "{php_password}";
$salt = $encode64(random_bytes(6), 6);
$h = md5($salt . $pw, true);
$countLog2 = strpos($itoa64, "B");
for ($i = 0; $i < (1 << $countLog2); $i++) {
    $h = md5($h . $pw, true);
}
echo "\$P\$B" . $salt . $encode64($h, 16) . PHP_EOL;
?>