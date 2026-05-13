$file = 'c:\Users\HP\Desktop\flutter_windows_3.41.9-stable\flutter_app\lib\data\app_data.dart'
$content = [System.IO.File]::ReadAllText($file)
$content = $content.Replace("import 'dart:html' as html;", "import 'storage_helper.dart';")
$content = $content.Replace("html.window.localStorage.remove(", "StorageHelper.remove(")
# Replace assignments: html.window.localStorage[key] = value -> StorageHelper.setString(key, value)
# Replace reads: html.window.localStorage[key] -> StorageHelper.getString(key)
# We need to handle assignments first (they contain '=')
$lines = $content -split "`n"
$result = @()
foreach ($line in $lines) {
    if ($line -match 'StorageHelper' -or $line -notmatch 'html\.window\.localStorage') {
        $result += $line
    } else {
        $result += $line
    }
}
# Simple string replacements for the patterns
$content = $content -replace 'html\.window\.localStorage\[([^\]]+)\]\s*=\s*(.+);', 'StorageHelper.setString($1, $2);'
$content = $content -replace 'html\.window\.localStorage\[([^\]]+)\]', 'StorageHelper.getString($1)'
[System.IO.File]::WriteAllText($file, $content)
Write-Host "Done app_data.dart"
