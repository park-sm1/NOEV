# NOEV setup script (ASCII only - safe on any PowerShell)
# Usage:  powershell -ExecutionPolicy Bypass -File setup\setup-en.ps1

$ErrorActionPreference = "Continue"
Write-Host ""
Write-Host "  NOEV setup" -ForegroundColor Cyan
Write-Host "  ----------------------------------------" -ForegroundColor DarkGray

if (-not (Test-Path "pubspec.yaml")) {
    Write-Host "  [FAIL] Not the noev folder. Run where pubspec.yaml is." -ForegroundColor Red
    exit 1
}
Write-Host "  [OK] project folder" -ForegroundColor Green

if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
    Write-Host "  [FAIL] Flutter not found. Install Flutter SDK first." -ForegroundColor Red
    exit 1
}
Write-Host "  [OK] flutter found" -ForegroundColor Green

# --- platform folders ---
if (Test-Path "android") {
    Write-Host "  [OK] platform folders already exist" -ForegroundColor Green
} else {
    Write-Host "  creating platform folders (a few minutes)..." -ForegroundColor Cyan
    Copy-Item "lib\main.dart" "lib\main.dart.bak" -Force
    flutter create --org kr.noev --project-name noev . 2>&1 | Out-Null
    if ((Get-Content "lib\main.dart" -Raw) -notmatch "NoevApp") {
        Copy-Item "lib\main.dart.bak" "lib\main.dart" -Force
        Write-Host "  [INFO] main.dart restored from backup" -ForegroundColor Yellow
    }
    Remove-Item "lib\main.dart.bak" -Force -ErrorAction SilentlyContinue
    Write-Host "  [OK] platform folders" -ForegroundColor Green
}

# --- android permissions ---
$m = "android\app\src\main\AndroidManifest.xml"
if (Test-Path $m) {
    $c = Get-Content $m -Raw
    if ($c -match "ACCESS_FINE_LOCATION") {
        Write-Host "  [OK] permissions already set" -ForegroundColor Green
    } else {
        $p = @"

    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
    <uses-permission android:name="android.permission.INTERNET"/>
    <uses-permission android:name="android.permission.CAMERA"/>
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
    <uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>
    <queries>
        <intent><action android:name="android.intent.action.VIEW"/><data android:scheme="https"/></intent>
        <intent><action android:name="android.intent.action.DIAL"/><data android:scheme="tel"/></intent>
        <intent><action android:name="android.intent.action.VIEW"/><data android:scheme="geo"/></intent>
    </queries>
"@
        Set-Content $m ($c -replace '(<manifest[^>]*>)', ('$1' + $p)) -Encoding UTF8
        Write-Host "  [OK] AndroidManifest.xml patched" -ForegroundColor Green
    }
}

# --- fonts ---
New-Item -ItemType Directory -Force -Path "assets\fonts" | Out-Null
$b = "https://raw.githubusercontent.com/google/fonts/main/ofl"
$fonts = @(
  @{n="SongMyung-Regular.ttf";     u="$b/songmyung/SongMyung-Regular.ttf"},
  @{n="IBMPlexSansKR-Light.ttf";   u="$b/ibmplexsanskr/IBMPlexSansKR-Light.ttf"},
  @{n="IBMPlexSansKR-Regular.ttf"; u="$b/ibmplexsanskr/IBMPlexSansKR-Regular.ttf"},
  @{n="IBMPlexSansKR-Medium.ttf";  u="$b/ibmplexsanskr/IBMPlexSansKR-Medium.ttf"},
  @{n="IBMPlexMono-Regular.ttf";   u="$b/ibmplexmono/IBMPlexMono-Regular.ttf"}
)
$got = 0
foreach ($f in $fonts) {
    $path = "assets\fonts\$($f.n)"
    if (Test-Path $path) { $got++; continue }
    try {
        Invoke-WebRequest -Uri $f.u -OutFile $path -UseBasicParsing -TimeoutSec 30
        $got++
        Write-Host "    got $($f.n)" -ForegroundColor DarkGray
    } catch {
        Write-Host "    miss $($f.n)" -ForegroundColor DarkYellow
    }
}
if ($got -eq 5) {
    Write-Host "  [OK] fonts ready" -ForegroundColor Green
} else {
    Write-Host "  [INFO] fonts incomplete ($got/5) - disabling font config" -ForegroundColor Yellow
    $pub = Get-Content "pubspec.yaml" -Raw
    if ($pub -notmatch "# fonts-disabled") {
        $pub = $pub -replace "(?ms)^  fonts:\r?\n(?:    .*\r?\n)+", "  # fonts-disabled`r`n"
        Set-Content "pubspec.yaml" $pub -Encoding UTF8
    }
}

# --- packages ---
Write-Host "  downloading packages..." -ForegroundColor Cyan
flutter pub get 2>&1 | Out-Null
if ($LASTEXITCODE -ne 0) {
    Write-Host "  [INFO] version conflict - fixing automatically..." -ForegroundColor Yellow
    flutter pub upgrade --major-versions 2>&1 | Out-Null
    flutter pub get 2>&1 | Out-Null
}
if ($LASTEXITCODE -eq 0) { Write-Host "  [OK] packages ready" -ForegroundColor Green }
else { Write-Host "  [FAIL] run 'flutter pub get' manually to see the error" -ForegroundColor Red }

Write-Host "  ----------------------------------------" -ForegroundColor DarkGray
flutter devices
Write-Host ""
Write-Host "  Done. Now run:  flutter run" -ForegroundColor Cyan
Write-Host ""
