#!/usr/bin/env bash
# ============================================================
#  NOEV 자동 설치 스크립트 (Mac / Linux)
#
#  사용법 — noev 폴더에서 터미널을 열고
#     bash setup/setup.sh
# ============================================================

G='\033[0;32m'; R='\033[0;31m'; Y='\033[0;33m'; C='\033[0;36m'; D='\033[0;90m'; N='\033[0m'
ok(){ echo -e "${G}[완료]${N} $1"; }
ng(){ echo -e "${R}[실패]${N} $1"; }
wn(){ echo -e "${Y}[확인]${N} $1"; }
line(){ echo -e "${D}--------------------------------------------------------${N}"; }

echo ""
echo -e "${C}  NOEV 자동 설치${N}"
echo -e "${D}  반려동물의 모든 순간을 위한 하나의 서비스${N}"
line

# ---------- 0. 위치 확인 ----------
if [ ! -f "pubspec.yaml" ]; then
  ng "여기는 noev 폴더가 아닙니다."
  echo -e "${Y}     pubspec.yaml 이 있는 폴더에서 다시 실행하세요.${N}"
  exit 1
fi
ok "프로젝트 폴더 확인"

# ---------- 1. Flutter 확인 ----------
if ! command -v flutter >/dev/null 2>&1; then
  ng "Flutter 가 설치되어 있지 않습니다."
  echo ""
  echo -e "${Y}  먼저 아래를 순서대로 하세요:${N}"
  echo "   1) docs.flutter.dev/get-started/install/macos 에서 내려받기"
  echo "      (Apple 칩이면 Apple Silicon 용, Intel 이면 Intel 용)"
  echo "   2) mkdir -p ~/dev && cd ~/dev && unzip ~/Downloads/flutter_macos_*.zip"
  echo "   3) echo 'export PATH=\"\$HOME/dev/flutter/bin:\$PATH\"' >> ~/.zshrc"
  echo "   4) source ~/.zshrc  후 이 스크립트를 다시 실행"
  echo ""
  exit 1
fi
ok "Flutter 확인 — $(flutter --version 2>/dev/null | head -1)"

# ---------- 2. 플랫폼 폴더 ----------
line
if [ -d "android" ]; then
  ok "플랫폼 폴더가 이미 있습니다. 건너뜁니다."
else
  echo -e "${C}  플랫폼 폴더를 만드는 중... (몇 분 걸립니다)${N}"
  cp lib/main.dart lib/main.dart.backup
  flutter create --org kr.noev --project-name noev . >/dev/null 2>&1
  # flutter create 가 main.dart 를 덮어썼다면 되돌린다
  if ! grep -q "NoevApp" lib/main.dart; then
    cp lib/main.dart.backup lib/main.dart
    wn "main.dart 가 덮어써져서 원본으로 복구했습니다."
  fi
  rm -f lib/main.dart.backup
  ok "플랫폼 폴더 생성"
fi

# ---------- 3. AndroidManifest 권한 ----------
line
MANIFEST="android/app/src/main/AndroidManifest.xml"
if [ -f "$MANIFEST" ]; then
  if grep -q "ACCESS_FINE_LOCATION" "$MANIFEST"; then
    ok "Android 권한이 이미 설정되어 있습니다."
  else
    python3 - <<'PYEOF'
import io,re
p="android/app/src/main/AndroidManifest.xml"
s=io.open(p,encoding='utf-8').read()
perms='''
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
'''
s=re.sub(r'(<manifest[^>]*>)', lambda m: m.group(1)+perms, s, count=1)
io.open(p,'w',encoding='utf-8').write(s)
PYEOF
    ok "AndroidManifest.xml 에 권한 추가"
  fi
fi

# ---------- 3-2. iOS Info.plist ----------
PLIST="ios/Runner/Info.plist"
if [ -f "$PLIST" ]; then
  if grep -q "NSLocationWhenInUseUsageDescription" "$PLIST"; then
    ok "iOS 권한이 이미 설정되어 있습니다."
  else
    python3 - <<'PYEOF'
import io
p="ios/Runner/Info.plist"
s=io.open(p,encoding='utf-8').read()
add='''
	<key>NSLocationWhenInUseUsageDescription</key>
	<string>근처 동물병원을 거리순으로 보여드리기 위해 위치를 사용합니다. 위치는 저장하지 않습니다.</string>
	<key>NSCameraUsageDescription</key>
	<string>증상이나 영수증을 기록에 남기기 위해 카메라를 사용합니다.</string>
	<key>NSPhotoLibraryUsageDescription</key>
	<string>기록에 첨부할 사진을 고르기 위해 앨범에 접근합니다.</string>
	<key>NSPhotoLibraryAddUsageDescription</key>
	<string>기록한 사진을 앨범에 저장하기 위해 사용합니다.</string>
	<key>LSApplicationQueriesSchemes</key>
	<array>
		<string>tel</string>
		<string>kakaomap</string>
		<string>nmap</string>
		<string>https</string>
	</array>
'''
i=s.rfind('</dict>')
s=s[:i]+add+s[i:]
io.open(p,'w',encoding='utf-8').write(s)
PYEOF
    ok "Info.plist 에 권한 추가"
  fi
fi

# ---------- 4. 폰트 ----------
line
mkdir -p assets/fonts
BASE="https://raw.githubusercontent.com/google/fonts/main/ofl"
declare -a NAMES=("SongMyung-Regular.ttf" "IBMPlexSansKR-Light.ttf" "IBMPlexSansKR-Regular.ttf" "IBMPlexSansKR-Medium.ttf" "IBMPlexMono-Regular.ttf")
declare -a URLS=("$BASE/songmyung/SongMyung-Regular.ttf" "$BASE/ibmplexsanskr/IBMPlexSansKR-Light.ttf" "$BASE/ibmplexsanskr/IBMPlexSansKR-Regular.ttf" "$BASE/ibmplexsanskr/IBMPlexSansKR-Medium.ttf" "$BASE/ibmplexmono/IBMPlexMono-Regular.ttf")
GOT=0
for i in "${!NAMES[@]}"; do
  F="assets/fonts/${NAMES[$i]}"
  if [ -f "$F" ]; then GOT=$((GOT+1)); continue; fi
  if curl -fsSL --max-time 25 -o "$F" "${URLS[$i]}" 2>/dev/null; then
    GOT=$((GOT+1)); echo -e "${D}  받음: ${NAMES[$i]}${N}"
  else
    rm -f "$F"; echo -e "${Y}  못 받음: ${NAMES[$i]}${N}"
  fi
done
if [ "$GOT" -eq 5 ]; then
  ok "폰트 5개 준비 완료"
else
  wn "폰트를 다 받지 못했습니다 ($GOT/5). 폰트 설정을 잠시 끕니다."
  python3 - <<'PYEOF'
import io,re
p="pubspec.yaml"
s=io.open(p,encoding='utf-8').read()
if "# fonts-disabled" not in s:
    s=re.sub(r"(?ms)^  fonts:\n(?:    .*\n)+",
             "  # fonts-disabled: 폰트를 assets/fonts 에 넣은 뒤 원래 설정을 되살리세요\n", s)
    io.open(p,'w',encoding='utf-8').write(s)
PYEOF
fi

# ---------- 5. 패키지 ----------
line
echo -e "${C}  패키지를 내려받는 중...${N}"
if flutter pub get >/dev/null 2>&1; then
  ok "패키지 준비 완료"
else
  wn "버전이 맞지 않습니다. 자동으로 맞춰 봅니다..."
  flutter pub upgrade --major-versions >/dev/null 2>&1
  if flutter pub get >/dev/null 2>&1; then
    ok "패키지 버전을 자동으로 맞췄습니다."
    echo -e "${D}     라이브러리가 크게 바뀐 경우 코드 수정이 필요할 수 있습니다.${N}"
  else
    ng "패키지 내려받기 실패. flutter pub get 을 직접 실행해 메시지를 확인하세요."
  fi
fi

# ---------- 5-2. iOS pod ----------
if [ -d "ios" ] && command -v pod >/dev/null 2>&1; then
  echo -e "${C}  iOS 라이브러리를 연결하는 중...${N}"
  (cd ios && pod install >/dev/null 2>&1) && ok "CocoaPods 완료" || wn "CocoaPods 는 나중에 해도 됩니다"
fi

# ---------- 6. 기기 확인 ----------
line
echo -e "${C}  연결된 기기를 확인합니다...${N}"
flutter devices 2>&1 | sed "s/^/  /"

line
echo ""
echo -e "${C}  준비가 끝났습니다.${N}"
echo ""
echo -e "  이제 아래 명령으로 실행하세요:"
echo -e "${Y}     flutter run${N}"
echo ""
echo -e "${D}  기기가 안 보이면:${N}"
echo -e "${D}   - 폰: 설정 > 개발자 옵션 > USB 디버깅 켜기${N}"
echo -e "${D}   - 또는 Android Studio 에서 에뮬레이터 실행${N}"
echo ""
