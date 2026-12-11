# ============================================================
#  NOEV 자동 설치 스크립트 (Windows)
#
#  하는 일
#   1. Flutter 설치 여부 확인
#   2. 플랫폼 폴더 생성 (android / ios)
#   3. AndroidManifest.xml 에 권한 자동 삽입
#   4. assets/fonts 폴더 생성 + 폰트 자동 내려받기
#   5. 패키지 내려받기
#   6. 연결된 기기 확인
#
#  사용법 — noev 폴더에서 PowerShell 을 열고
#     powershell -ExecutionPolicy Bypass -File setup\setup.ps1
# ============================================================

$ErrorActionPreference = "Continue"
$ok = "[완료]"; $ng = "[실패]"; $wn = "[확인]"

function Say($msg, $color = "White") { Write-Host $msg -ForegroundColor $color }
function Line() { Write-Host ("-" * 56) -ForegroundColor DarkGray }

Say ""
Say "  NOEV 자동 설치" Cyan
Say "  반려동물의 모든 순간을 위한 하나의 서비스" DarkGray
Line

# ---------- 0. 위치 확인 ----------
if (-not (Test-Path "pubspec.yaml")) {
    Say "$ng 여기는 noev 폴더가 아닙니다." Red
    Say "     pubspec.yaml 이 있는 폴더에서 다시 실행하세요." Yellow
    exit 1
}
Say "$ok 프로젝트 폴더 확인" Green

# ---------- 1. Flutter 확인 ----------
$flutter = Get-Command flutter -ErrorAction SilentlyContinue
if (-not $flutter) {
    Say "$ng Flutter 가 설치되어 있지 않습니다." Red
    Say ""
    Say "  먼저 아래를 순서대로 하세요:" Yellow
    Say "   1) docs.flutter.dev/get-started/install/windows 에서 zip 내려받기"
    Say "   2) C:\dev\flutter 에 압축 풀기  (경로에 한글·공백 금지)"
    Say "   3) 환경변수 Path 에  C:\dev\flutter\bin  추가"
    Say "   4) PowerShell 을 새로 열고 이 스크립트를 다시 실행"
    Say ""
    exit 1
}
$ver = (flutter --version 2>&1 | Select-Object -First 1)
Say "$ok Flutter 확인 — $ver" Green

# ---------- 2. 플랫폼 폴더 ----------
Line
if (Test-Path "android") {
    Say "$ok android 폴더가 이미 있습니다. 건너뜁니다." Green
} else {
    Say "  플랫폼 폴더를 만드는 중... (몇 분 걸립니다)" Cyan
    # main.dart 를 보호하기 위해 먼저 백업
    Copy-Item "lib\main.dart" "lib\main.dart.backup" -Force
    flutter create --org kr.noev --project-name noev . 2>&1 | Out-Null
    # flutter create 가 main.dart 를 덮어썼다면 되돌린다
    $cur = Get-Content "lib\main.dart" -Raw
    if ($cur -notmatch "NoevApp") {
        Copy-Item "lib\main.dart.backup" "lib\main.dart" -Force
        Say "$wn main.dart 가 덮어써져서 원본으로 복구했습니다." Yellow
    }
    Remove-Item "lib\main.dart.backup" -Force -ErrorAction SilentlyContinue
    Say "$ok 플랫폼 폴더 생성" Green
}

# ---------- 3. AndroidManifest 권한 ----------
Line
$manifest = "android\app\src\main\AndroidManifest.xml"
if (Test-Path $manifest) {
    $content = Get-Content $manifest -Raw
    if ($content -match "ACCESS_FINE_LOCATION") {
        Say "$ok 권한이 이미 설정되어 있습니다." Green
    } else {
        $perms = @"

    <!-- 위치: 근처 병원 찾기 -->
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>

    <!-- 인터넷: 카카오 지도 API -->
    <uses-permission android:name="android.permission.INTERNET"/>

    <!-- 카메라: 사진 첨부 -->
    <uses-permission android:name="android.permission.CAMERA"/>

    <!-- 알림 -->
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
    <uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>

    <!-- 전화·지도 앱 열기 -->
    <queries>
        <intent>
            <action android:name="android.intent.action.VIEW"/>
            <data android:scheme="https"/>
        </intent>
        <intent>
            <action android:name="android.intent.action.DIAL"/>
            <data android:scheme="tel"/>
        </intent>
        <intent>
            <action android:name="android.intent.action.VIEW"/>
            <data android:scheme="geo"/>
        </intent>
    </queries>
"@
        # <manifest ...> 여는 태그 바로 뒤에 삽입
        $new = $content -replace '(<manifest[^>]*>)', ('$1' + $perms)
        Set-Content $manifest $new -Encoding UTF8
        Say "$ok AndroidManifest.xml 에 권한 추가" Green
    }
} else {
    Say "$ng AndroidManifest.xml 을 찾지 못했습니다." Red
}

# ---------- 4. 폰트 ----------
Line
New-Item -ItemType Directory -Force -Path "assets\fonts" | Out-Null
$base = "https://raw.githubusercontent.com/google/fonts/main/ofl"
$fonts = @(
    @{n="SongMyung-Regular.ttf";      u="$base/songmyung/SongMyung-Regular.ttf"},
    @{n="IBMPlexSansKR-Light.ttf";    u="$base/ibmplexsanskr/IBMPlexSansKR-Light.ttf"},
    @{n="IBMPlexSansKR-Regular.ttf";  u="$base/ibmplexsanskr/IBMPlexSansKR-Regular.ttf"},
    @{n="IBMPlexSansKR-Medium.ttf";   u="$base/ibmplexsanskr/IBMPlexSansKR-Medium.ttf"},
    @{n="IBMPlexMono-Regular.ttf";    u="$base/ibmplexmono/IBMPlexMono-Regular.ttf"}
)
$got = 0
foreach ($f in $fonts) {
    $path = "assets\fonts\$($f.n)"
    if (Test-Path $path) { $got++; continue }
    try {
        Invoke-WebRequest -Uri $f.u -OutFile $path -UseBasicParsing -TimeoutSec 25
        $got++
        Say "  받음: $($f.n)" DarkGray
    } catch {
        Say "  못 받음: $($f.n)" DarkYellow
    }
}
if ($got -eq $fonts.Count) {
    Say "$ok 폰트 5개 준비 완료" Green
} else {
    Say "$wn 폰트를 다 받지 못했습니다 ($got/5)." Yellow
    Say "     폰트 설정을 잠시 꺼서 앱이 실행되도록 합니다." Yellow
    $pub = Get-Content "pubspec.yaml" -Raw
    if ($pub -notmatch "# fonts-disabled") {
        $pub = $pub -replace "(?ms)^  fonts:\r?\n(?:    .*\r?\n)+", "  # fonts-disabled: 폰트 파일을 assets/fonts 에 넣은 뒤 주석을 해제하세요`r`n"
        Set-Content "pubspec.yaml" $pub -Encoding UTF8
    }
}

# ---------- 5. 패키지 ----------
Line
Say "  패키지를 내려받는 중..." Cyan
flutter pub get 2>&1 | Out-Null
if ($LASTEXITCODE -eq 0) {
    Say "$ok 패키지 준비 완료" Green
} else {
    Say "$wn 버전이 맞지 않습니다. 자동으로 맞춰 봅니다..." Yellow
    flutter pub upgrade --major-versions 2>&1 | Out-Null
    flutter pub get 2>&1 | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Say "$ok 패키지 버전을 자동으로 맞췄습니다." Green
        Say "     라이브러리가 크게 바뀐 경우 코드 수정이 필요할 수 있습니다." DarkGray
    } else {
        Say "$ng 패키지 내려받기 실패." Red
        Say "     아래 명령을 직접 실행하고 나오는 메시지를 확인하세요:" Yellow
        Say "       flutter pub get" DarkGray
    }
}

# ---------- 6. 기기 확인 ----------
Line
Say "  연결된 기기를 확인합니다..." Cyan
$devices = flutter devices 2>&1 | Out-String
Write-Host $devices -ForegroundColor DarkGray

Line
Say ""
Say "  준비가 끝났습니다." Cyan
Say ""
Say "  이제 아래 명령으로 실행하세요:" White
Say "     flutter run" Yellow
Say ""
Say "  기기가 안 보이면:" DarkGray
Say "   - 폰: 설정 > 개발자 옵션 > USB 디버깅 켜기" DarkGray
Say "   - 또는 Android Studio 에서 에뮬레이터 실행" DarkGray
Say ""
