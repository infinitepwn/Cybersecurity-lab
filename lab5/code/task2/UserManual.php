<?php
echo "You can read files in the Public directory using the parameter file<br>";
echo "Example: /UserManual.php?file=Notice.txt<br>";
if (isset($_GET['file'])) {
    $fullPath = __DIR__ . '/Public/' . $_GET['file'];
    if (file_exists($fullPath)) {
        echo htmlspecialchars(file_get_contents($fullPath), ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
    } else {
        http_response_code(404);
        echo 'File not found.';
    }
}
?>
