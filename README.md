# NOEV

강아지나 고양이가 아플 때, 묻는 대로 누르면 수의사에게 보여줄 한 장이 되는 웹앱.

- `docs/` 배포용 웹앱. 저장소 Settings > Pages 에서 `main` 브랜치의 `/docs` 를 고르면 인터넷 주소가 생깁니다. 설치 없이 열리고, 휴대폰 홈 화면에 추가하면 앱처럼 쓸 수 있습니다.
- `web-src/` 웹앱 원본. 증상별 질문은 `symptoms.js`, 화면과 저장은 `app.js`, 스크롤 장면은 `motion.js`.
- 고친 뒤에는 `pip install fonttools brotli` 후 `python3 web-src/build.py` 를 실행하면 `docs/` 가 새로 만들어집니다. 로고 원본은 `web-src/logo/` 에 있습니다.
- `lib/` 이전에 만든 안드로이드 앱(Flutter, v0.5).

회원가입과 서버가 없고 기록은 사용하는 기기의 브라우저에만 남습니다. 질문과 안내는 아직 수의사 감수를 받지 않았습니다.

---

## 1. 지금 실행해 보기

### 자동 설치 (권장)

Flutter SDK 만 설치되어 있으면 아래 한 줄이 나머지를 전부 처리합니다.
플랫폼 폴더 생성, 권한 설정, 폰트 내려받기, 패키지 설치까지 자동입니다.

**Mac / Linux**
```bash
bash setup/setup.sh
```

**Windows** — PowerShell 에서
```powershell
powershell -ExecutionPolicy Bypass -File setup\setup.ps1
```

끝나면 아래로 실행합니다.
```bash
flutter run
flutter run --dart-define=KAKAO_KEY=발급받은키    # 실제 병원 데이터를 쓸 때
```

스크립트는 여러 번 실행해도 안전합니다. 이미 된 단계는 건너뜁니다.
Flutter 가 없으면 설치 방법을 안내하고 멈춥니다.

### 수동으로 하려면

```bash
flutter create --org kr.noev --project-name noev .   # main.dart 덮어쓰기 거부
flutter pub get
flutter run
```

이 경우 권한 설정과 폰트는 직접 넣어야 합니다.
자세한 단계별 안내는 함께 제공된 **VS Code 설치 안내**와 **실행·배포 안내서**를 보세요.

`flutter create` 를 `lib/` 가 있는 이 폴더에서 실행하면
**android/ ios/ 등 플랫폼 폴더만 만들어지고 기존 lib 코드는 유지됩니다.**
`main.dart` 를 덮어쓸지 물으면 **덮어쓰지 마세요.**

### Flutter 가 아직 없다면

1. https://docs.flutter.dev/get-started/install 에서 SDK 설치
2. `flutter doctor` 실행 → 빨간 항목을 먼저 해결
3. Android 는 Android Studio, iOS 는 Xcode 가 필요합니다
4. 실기기를 USB 로 연결하거나 에뮬레이터를 켜고 `flutter run`

### 폰트

`pubspec.yaml` 이 세 서체를 참조합니다.
`assets/fonts/` 에 아래 파일을 넣어 주세요. 모두 무료로 배포됩니다.

| 파일명 | 출처 |
|---|---|
| SongMyung-Regular.ttf | Google Fonts — Song Myung |
| IBMPlexSansKR-Light.ttf / Regular / Medium | Google Fonts — IBM Plex Sans KR |
| IBMPlexMono-Regular.ttf | Google Fonts — IBM Plex Mono |

폰트를 넣지 않으면 시스템 기본 서체로 대체되어 실행은 되지만
디자인 의도가 상당 부분 사라집니다.

---

## 2. 구조

```
lib/
  main.dart              앱 진입점. 저장된 상태를 불러오고 라우팅
  models.dart            데이터 모델. noev-schema.sql 과 1:1 대응
  store.dart             전역 상태 + 기기 저장 (shared_preferences)
  theme.dart             디자인 토큰과 공용 위젯
  logic/cards.dart       홈 카드 10단계 점수 규칙  ← 앱의 알고리즘 전부
  data/breeds.dart       품종 93종 (자동 생성)
  data/conditions.dart   질환 78항목 (자동 생성)
  widgets/breed_picker.dart
  screens/               화면 33개
  data/fees.dart         진료비 조사값 (평균·최저·최고)
  data/links.dart        연계 사이트 주소
```

### 화면 구성 (v0.4)

하단 탭 5개가 각각 한 가지 일만 맡습니다. 같은 기능이 두 군데에 나오지 않습니다.

| 탭 | 파일 | 들어 있는 것 |
|---|---|---|
| 홈 | home.dart | 지금 챙길 것 카드, 자주 쓰는 4가지, 품종 요약, 추모 모드 |
| 내 아이 | my_pet.dart | 프로필, 지금 상태(체중·다음 일정·알레르기), 건강 수첩, 생활·등록 정보 |
| 병원 | hospital.dart | 병원 찾기 / 진료비 / 병원 등록 (위쪽에서 전환) |
| 서비스 | services.dart | 산책 친구·반려견 놀이터 (강아지만), 미용실, 펫시터, 스토어, 보험, 작별 안내, 연계 사이트 |
| 더보기 | more.dart | 물어보기, 품종 가이드, 알림, 글자 크기, 데이터, 약관 |

| 파일 | 역할 |
|---|---|
| onboarding.dart | 4단계. 종만 필수이고 품종·나이는 건너뛸 수 있다 |
| shell.dart | 하단 탭 5개 |
| edit_pet.dart | 기본 프로필 (이름·품종·나이·중성화) |
| pet_info.dart | 생활·등록 정보 (성별·동물등록번호·다니는 병원·사료·약·보험·메모) |
| medical_history.dart | 진료 내역과 접종 기록. 낸 금액도 함께 적는다 |
| allergy.dart | 알레르기 기록, 주면 안 되는 음식, 대체 상품 |
| care.dart | 케어 일정 |
| log_entry.dart / records.dart | 매일 기록 입력 / 타임라인과 체중 그래프 |
| report.dart | 진료 준비 카드 |
| guide.dart | 품종 가이드 + 예방접종 |
| clinic.dart / clinic_detail.dart | 병원 찾기 (목록 ↔ 지도 전환) + 위치 권한 / 병원 상세 |
| place_map.dart | 공용 지도. 바탕은 OpenStreetMap, 장소는 카카오 로컬 API 검색 결과. 예시 데이터는 지도에 올리지 않는다 |
| fees.dart | 진료비. 4칸(항목별 · 가늠해 보기 · 미리 알아둘 것 · 내 진료비), 항목별은 분류를 골라 그 분류만 본다 |
| clinic_register.dart | 수의사·병원 등록 신청서 (접수 창구는 준비 중, 기기에 보관) |
| walk.dart | 산책 친구: 모임 찾기 · 내 모임 · 나가기 전에, 모임 만들기 |
| dog_park.dart | 근처 반려견 놀이터 (지도 키가 없으면 카카오맵 검색으로 넘김) |
| grooming.dart / sitter.dart / farewell.dart | 미용실 / 펫시터 / 장례 |
| shop_home.dart / shop_category.dart / shop.dart | 스토어 |
| insurance.dart | 보험 가입 전 확인할 것 |
| links.dart | 연계 사이트 바로가기 |
| assistant.dart | 앱 안 자료로 답하는 도우미 |
| legal.dart | 이용약관, 개인정보처리방침 |

### 숫자와 주소가 들어 있는 곳

| 파일 | 내용 | 고칠 때 |
|---|---|---|
| data/fees.dart | 진료비 20종의 전국 평균·최저·최고 (농식품부 2025.12.22 발표) | 새 조사가 **발표된 뒤에** 숫자와 `surveyLabel` 을 함께 바꾼다 |
| data/links.dart | 외부 사이트 주소 | 주소가 바뀌면 이 파일만 고친다 |
| logic/walk.dart | 산책 모임 판단 (크기 · 사회성 · 체력 · 시간대 · 접종 · 맹견), 법 기준 문구 | 법 문구는 동물보호법이 바뀔 때만 고친다 |

---

## 3. 반드시 지켜야 할 규칙

코드를 고칠 때 아래를 어기면 제품의 성격이 바뀝니다.

**앱은 진단하지 않는다.**
모든 안내는 "수의사에게 물어볼 질문"으로 끝납니다.
체중 급감을 감지한 최우선 알림조차 "병원에 가세요"라고 말하지 않습니다.
`log_entry.dart` 의 `_warnBox` 와 `cards.dart` 의 1순위 카드가 그 예입니다.

**정확도를 값과 함께 저장한다.**
`birthPrecision` 과 `breedConfidence` 를 지우면
"약 8세"와 "8세"를 구분할 수 없게 되고 온보딩 26개 케이스가 무너집니다.

**모름은 정상 경로다.**
"잘 모르겠어요"를 회색 작은 글씨로 숨기지 마세요.
숨기면 사용자가 거짓으로 답하고 데이터가 오염됩니다.

**감수 전 건강 정보를 공개하지 않는다.**
`conditions.dart` 의 모든 항목이 현재 `ReviewStatus.draft` 입니다.
`guide.dart` 상단의 경고 박스는 감수 완료 전까지 제거하면 안 됩니다.
감수 후에는 `approved` 항목만 노출하도록 필터를 추가하세요.

**근거 없는 금액을 만들지 않는다.**
진료비는 정부가 발표한 조사값만 씁니다. 수술비처럼 조사값이 없는 항목은
`FeeData.notDisclosed` 에 "없다"고 적어 두었습니다. 추정치를 채워 넣지 마세요.

**산책 모임에서 집 주소를 받지 않는다.**
만나는 장소는 공개 장소 이름만 받고(`WalkLogic.looksLikeHome` 로 거른다),
보호자 실명과 연락처는 모임 데이터에 두지 않습니다. 맞지 않는 모임도 숨기지 않고 이유만 보여줍니다.

**확인 전에는 "등록 병원"이라고 부르지 않는다.**
병원 등록 신청서는 지금 기기에만 보관됩니다. 면허 확인 절차가 붙기 전에
신청한 병원을 목록에 등록 병원으로 표시하면 안 됩니다.

**벽돌색은 건강 위험 전용이다.**
강조나 삭제 버튼에 쓰면 사용자가 경고를 알아보지 못하게 됩니다.

**추모 모드에서는 알림이 완전히 멈춰야 한다.**
`buildCards` 가 빈 배열을 반환하는 것만으로는 부족합니다.
실제 알림을 붙인 뒤에는 예약된 로컬 알림과 서버 푸시까지 취소되는지
반드시 직접 테스트하세요.

---

## 4. 붙어 있는 기능

| 기능 | 파일 | 상태 |
|---|---|---|
| 위치 권한 + 거부 시 대체 경로 | services/location_service.dart | 동작 |
| 근처 병원 검색 (카카오 로컬 API) | services/clinic_service.dart | 키 필요 · 없으면 예시 데이터 |
| 사진 첨부 (카메라·앨범) | services/photo_service.dart | 동작 |
| 예약 알림 + 추모 모드 취소 | services/notification_service.dart | 동작 |
| 전화·지도·판매처 링크 | services/link_service.dart | 동작 |
| 진료 준비 카드 공유 | services/link_service.dart | 동작 |
| 기록 내보내기 (파일) | services/link_service.dart | 동작 |
| 서버 연동 | store.dart | 미구현 — `save()` 안쪽만 교체하면 됨 |

### 카카오 API 키

키가 없어도 앱은 정상 동작하고 병원 목록이 예시 데이터로 나옵니다.
실제 병원을 띄우려면 `developers.kakao.com` 에서 **REST API 키**를 받아
아래처럼 실행합니다.

```bash
flutter run --dart-define=KAKAO_KEY=발급받은키
```

착수 전에 **상업적 이용 조건, 일일 무료 호출 한도,
검색 결과를 자체 DB 에 저장해도 되는지**를 확인하세요.
저장이 금지되면 매번 호출해야 하고 비용 구조가 달라집니다.

### 권한 설정

`android_snippets/` 폴더의 내용을 각각 붙여 넣어야 합니다.
빠뜨리면 위치·카메라·알림이 전부 동작하지 않습니다.

- `AndroidManifest-add.xml` → `android/app/src/main/AndroidManifest.xml`
- `Info-plist-add.xml` → `ios/Runner/Info.plist`

---

## 5. 반드시 손으로 테스트할 것

기능이 도는 것과 안전한 것은 다릅니다.

- [ ] 추모 모드 전환 후 예약 알림이 오지 않는가
- [ ] 계정 삭제 후 사진이 0개 남는가 (남으면 화면에 경고가 뜹니다)
- [ ] 품종·나이를 모두 건너뛰고 온보딩을 완주할 수 있는가
- [ ] 위치 권한을 거부해도 병원 목록이 뜨는가
- [ ] 체중을 5% 이상 줄여 기록했을 때 경고가 질문으로 끝나는가
- [ ] 접종 이력을 모름으로 두면 일정이 생성되지 않는가
- [ ] 앱을 완전히 종료 후 재실행해도 기록이 남아 있는가

---

## 6. 출시 전 남은 일

- [ ] 상표 확인 — NOEV, NOEVE, NOVE, 노에브, 노브 / 제9류·제42류 중심
- [ ] 수의사 감수 — 질환 78항목, 품종 연결 267건
- [ ] 개인정보처리방침·이용약관 게시 (법률 검토 후)
- [ ] 만 14세 미만 법정대리인 동의 절차 구현
- [ ] 사진을 오브젝트 스토리지로 (로컬 디스크 금지)
- [ ] 계정 삭제 시 사진까지 지워지는지 검증
- [ ] 사업자 등록 → 스토어 등록

---

## 7. 데이터 갱신

`data/breeds.dart` 와 `data/conditions.dart` 는 자동 생성 파일입니다.
직접 고치지 말고 원본을 수정한 뒤 다시 생성하세요.
감수 결과를 반영할 때는 `conditions.dart` 의 `review` 값을
`ReviewStatus.approved` 로 바꾸면 됩니다.
