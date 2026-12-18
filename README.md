# 추억앨범 (memory_jin)

핸드폰 사진정리 앱 · Flutter · Android · 조직 `com.jin`

## 주요 기능
| 탭 | 기능 |
|---|---|
| 타임라인 | 휴대폰 사진을 월별로 묶어 보기, **몇 년 전 오늘** 카드, 당겨서 새로고침, 길게 눌러 앨범에 추가 |
| 앨범 | 즐겨찾기 앨범 + 나만의 앨범 만들기/이름 변경/삭제, 여러 장 골라 담기 (사진 원본은 그대로) |
| 정리 | 카드 스와이프 정리 — 왼쪽: 삭제 후보, 오른쪽: 보관, 되돌리기, 삭제 후보 한꺼번에 삭제 |
| 설정 | 오늘의 추억 알림(시간 선택), 주간 정리 알림(일요일 20:00), 테스트 알림, 권한, 정리 초기화 |
| 카메라 버튼 | 시스템 카메라로 촬영 → 갤러리에 저장 → 타임라인에 바로 표시 |

- 상태 관리: `ChangeNotifier` (`lib/state/app_state.dart`) + provider 주입
- 저장: 앨범·즐겨찾기·정리 기록·알림 설정은 `shared_preferences`로 휴대폰에만 저장

## 폴더 구조
```
lib/
  main.dart                  앱 시작, 권한 상태에 따라 화면 전환
  theme.dart                 보라·핑크 그라데이션 테마
  state/app_state.dart       ChangeNotifier (사진·앨범·정리·알림 상태)
  services/notification_service.dart
  screens/                   타임라인, 앨범, 정리, 설정, 뷰어, 선택, 삭제 후보
  widgets/common.dart        공통 위젯 (썸네일, 그라데이션 버튼 등)
android/app/
  build.gradle.kts           desugaring, minSdk 24, R8 + proguard, 서명
  proguard-rules.pro
  src/main/AndroidManifest.xml
  src/main/res/              하트 아이콘(적응형 포함), 알림 아이콘, 스플래시
.github/workflows/build-apk.yml
```

## GitHub에서 APK 빌드
1. 새 저장소를 만들고 이 폴더 내용을 **그대로** 올립니다 (`pubspec.yaml`이 저장소 최상위에 있어야 함).
2. `main` 브랜치에 push 하면 **Actions → Build APK** 가 자동 실행됩니다. (수동 실행: Run workflow)
3. 완료 후 실행 기록 아래 **Artifacts → memory_jin-apk** 에서 APK를 받습니다.

> `gradlew`, `settings.gradle.kts` 같은 Android 기본 파일은 빌드 때 `flutter create`가 자동으로 만들어 줍니다.
> 이미 올린 파일(매니페스트, 아이콘, build.gradle.kts 등)은 덮어쓰지 않습니다.

### (선택) 내 키로 서명
Secrets가 없으면 debug 키로 서명된 APK가 나옵니다(설치·사용에는 문제없음).
업데이트 설치를 계속하려면 저장소 **Settings → Secrets and variables → Actions** 에 아래 4개를 등록하세요.

| 이름 | 값 |
|---|---|
| `KEYSTORE_BASE64` | `base64 -w 0 release.jks` 결과 |
| `KEYSTORE_PASSWORD` | 키스토어 비밀번호 |
| `KEY_ALIAS` | 키 별칭 |
| `KEY_PASSWORD` | 키 비밀번호 |

## 권한 정리 (AndroidManifest)
| 권한 | 이유 |
|---|---|
| `READ_MEDIA_IMAGES` (13+) / `READ_EXTERNAL_STORAGE` (≤12) | 사진 읽기 |
| `READ_MEDIA_VISUAL_USER_SELECTED` (14+) | '일부 사진만 허용' 지원 |
| `WRITE_EXTERNAL_STORAGE` (≤9) | 촬영 사진 저장 |
| `POST_NOTIFICATIONS` (13+) | 알림 |
| `RECEIVE_BOOT_COMPLETED` | 재부팅 후 예약 알림 복원 |
| ~~CAMERA~~ | **넣지 않음** — 시스템 카메라 앱으로 촬영하므로 불필요 (선언하면 오히려 오류) |

- 동영상 권한은 요청하지 않습니다 (사진만 정리).
- 정확한 알람 권한(`SCHEDULE_EXACT_ALARM`) 없이 `inexactAllowWhileIdle`로 예약 → 몇 분 오차가 있을 수 있음.
- iOS는 대상이 아니므로 Info.plist가 없습니다. iOS를 추가하면 `NSPhotoLibraryUsageDescription`, `NSPhotoLibraryAddUsageDescription`, `NSCameraUsageDescription`이 필요합니다.
- WorkManager를 쓰는 패키지는 없지만, `proguard-rules.pro`에 WorkManager 규칙을 미리 넣어 두었습니다 (home_widget 추가 대비).
