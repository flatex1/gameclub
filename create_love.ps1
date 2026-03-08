# Скрипт создания .love-файла для NetAdmin
# Запуск: powershell -ExecutionPolicy Bypass -File create_love.ps1

$projectRoot = $PSScriptRoot
$outputName = "NetAdmin.love"

# Папки и файлы для архива
$items = @(
    "main.lua",
    "conf.lua",
    "src",
    "lib"
)

# Добавить assets, если есть
if (Test-Path "$projectRoot\assets") {
    $items += "assets"
} else {
    Write-Host "ВНИМАНИЕ: Папка assets не найдена. Добавьте assets/font.ttf для шрифтов!" -ForegroundColor Yellow
}

$zipPath = "$projectRoot\NetAdmin.zip"
$lovePath = "$projectRoot\$outputName"

# Удалить старые файлы
if (Test-Path $zipPath) { Remove-Item $zipPath -Force }
if (Test-Path $lovePath) { Remove-Item $lovePath -Force }

# Создать архив
$toZip = $items | ForEach-Object { Join-Path $projectRoot $_ } | Where-Object { Test-Path $_ }
if ($toZip.Count -eq 0) {
    Write-Host "Ошибка: Не найдены файлы для архива" -ForegroundColor Red
    exit 1
}

Compress-Archive -Path $toZip -DestinationPath $zipPath -CompressionLevel Optimal
Rename-Item $zipPath $lovePath

Write-Host "Создан: $lovePath" -ForegroundColor Green
Write-Host ""
Write-Host "Запуск игры:" -ForegroundColor Cyan
Write-Host "  love `"$lovePath`""
Write-Host ""
Write-Host "Для создания exe используйте Build-Love или LoveShack (см. BUILD.md)" -ForegroundColor Cyan
