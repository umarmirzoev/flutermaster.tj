$file = 'c:\Users\HP\Desktop\flutter_windows_3.41.9-stable\flutter_app\lib\data\admins_db.dart'
$content = [System.IO.File]::ReadAllText($file)
$content = $content.Replace("import 'dart:html' as html;", "import 'storage_helper.dart';")
$content = $content.Replace("html.window.localStorage.remove(", "StorageHelper.remove(")
$content = $content -replace 'html\.window\.localStorage\[([^\]]+)\]\s*=\s*(.+);', 'StorageHelper.setString($1, $2);'
$content = $content -replace 'html\.window\.localStorage\[([^\]]+)\]', 'StorageHelper.getString($1)'
[System.IO.File]::WriteAllText($file, $content)
Write-Host "Done admins_db.dart"
