$ErrorActionPreference = 'Stop'
$installRoot = 'C:\src'
$flutterDir = Join-Path $installRoot 'flutter'
$flutterBin = Join-Path $flutterDir 'bin'

Write-Host '1. Mengambil info Flutter Stable terbaru untuk Windows...' -ForegroundColor Cyan
$meta = Invoke-RestMethod -Uri 'https://storage.googleapis.com/flutter_infra_release/releases/releases_windows.json'
$stableHash = $meta.current_release.stable
$release = $meta.releases | Where-Object { $_.hash -eq $stableHash } | Select-Object -First 1
$zipUrl = "$($meta.base_url)/$($release.archive)"
$zipPath = Join-Path $env:TEMP 'flutter_windows_stable.zip'

Write-Host "2. Mengunduh Flutter $($release.version) dari $zipUrl ..." -ForegroundColor Cyan
New-Item -ItemType Directory -Force -Path $installRoot | Out-Null
Invoke-WebRequest -Uri $zipUrl -OutFile $zipPath

Write-Host "3. Mengekstrak ke $installRoot (mohon tunggu 1-2 menit)..." -ForegroundColor Cyan
if (Test-Path $flutterDir) {
  Write-Host "Folder $flutterDir sudah ada, melewati ekstrak." -ForegroundColor Yellow
} else {
  tar -xf $zipPath -C $installRoot
}

Write-Host "4. Menambahkan $flutterBin ke User PATH..." -ForegroundColor Cyan
$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
if ($userPath -notlike "*$flutterBin*") {
  $newPath = if ([string]::IsNullOrWhiteSpace($userPath)) { $flutterBin } else { "$userPath;$flutterBin" }
  [Environment]::SetEnvironmentVariable('Path', $newPath, 'User')
  Write-Host 'Berhasil ditambahkan ke User Environment Variables (PATH).' -ForegroundColor Green
} else {
  Write-Host 'Path sudah terdaftar sebelumnya.' -ForegroundColor Yellow
}

$env:Path = "$env:Path;$flutterBin"
Remove-Item $zipPath -Force -ErrorAction SilentlyContinue

Write-Host '5. Verifikasi instalasi Flutter...' -ForegroundColor Cyan
flutter --version
flutter doctor
