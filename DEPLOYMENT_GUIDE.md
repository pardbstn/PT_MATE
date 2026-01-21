# PTMATE 배포 가이드

## 현재 상태

| 항목 | Android | iOS |
|------|---------|-----|
| 번들 ID | `com.example.flutter_newhealth_app` ❌ | `com.example.flutterNewhealthApp` ❌ |
| 릴리즈 서명 | 미설정 ❌ | 자동 (Team: GB6X5JBK3Q) ✅ |
| Firebase | 설정됨 ✅ | 설정됨 ✅ |

**⚠️ 배포 전 번들 ID 변경 필수** (com.example은 스토어에서 거부됨)

---

## 1. 사전 준비

### 1.1 번들 ID 변경 (필수)

권장 형식: `com.ptmate.app` 또는 `kr.co.ptmate.app`

#### Android 변경
```bash
# android/app/build.gradle.kts
applicationId = "com.ptmate.app"  # 변경

# android/app/src/main/AndroidManifest.xml
package="com.ptmate.app"  # 변경
```

#### iOS 변경
```bash
# Xcode에서 Runner 프로젝트 열기
open ios/Runner.xcworkspace

# Runner > Signing & Capabilities > Bundle Identifier 변경
# com.ptmate.app
```

#### Firebase 재설정
번들 ID 변경 후 Firebase Console에서:
1. 새 앱 등록 (변경된 번들 ID로)
2. `google-services.json` (Android) 재다운로드
3. `GoogleService-Info.plist` (iOS) 재다운로드

---

## 2. Android 배포 (Google Play Store)

### 2.1 릴리즈 키 생성

```bash
# 키스토어 생성 (한 번만)
keytool -genkey -v -keystore ~/ptmate-release-key.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias ptmate-key

# 비밀번호 기록해둘 것!
```

### 2.2 키 설정

`android/key.properties` 파일 생성:
```properties
storePassword=<키스토어 비밀번호>
keyPassword=<키 비밀번호>
keyAlias=ptmate-key
storeFile=/Users/yunsu/ptmate-release-key.jks
```

`android/app/build.gradle.kts` 수정:
```kotlin
// 상단에 추가
import java.util.Properties
import java.io.FileInputStream

val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    // ... 기존 설정 ...

    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String
            keyPassword = keystoreProperties["keyPassword"] as String
            storeFile = file(keystoreProperties["storeFile"] as String)
            storePassword = keystoreProperties["storePassword"] as String
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
            isMinifyEnabled = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
}
```

### 2.3 앱 번들 빌드

```bash
cd /Users/yunsu/proj/flutter_newhealth_app

# 클린 빌드
flutter clean
flutter pub get

# App Bundle 빌드 (Play Store 권장)
flutter build appbundle --release

# 출력 위치
# build/app/outputs/bundle/release/app-release.aab
```

### 2.4 Google Play Console 업로드

1. [Google Play Console](https://play.google.com/console) 접속
2. 앱 만들기 → 앱 이름: PTMATE
3. 프로덕션 → 새 버전 만들기
4. `app-release.aab` 업로드
5. 스토어 등록정보 작성:
   - 앱 이름, 설명, 스크린샷
   - 개인정보처리방침 URL
   - 앱 카테고리: 건강/피트니스

---

## 3. iOS 배포 (App Store)

### 3.1 사전 요구사항

- Apple Developer Program 가입 ($99/년)
- Xcode 최신 버전
- 유효한 개발 인증서

### 3.2 Xcode 설정

```bash
# Xcode 열기
open /Users/yunsu/proj/flutter_newhealth_app/ios/Runner.xcworkspace
```

Xcode에서:
1. **Runner** 선택 → **Signing & Capabilities**
2. Team: 본인 개발자 계정 선택
3. Bundle Identifier: `com.ptmate.app`
4. Automatically manage signing: ✅ 체크

### 3.3 빌드 및 아카이브

```bash
cd /Users/yunsu/proj/flutter_newhealth_app

# 클린 빌드
flutter clean
flutter pub get

# iOS 빌드
flutter build ios --release

# Xcode에서 Archive
# Product → Archive (Xcode에서)
```

또는 CLI로:
```bash
cd ios
xcodebuild -workspace Runner.xcworkspace \
  -scheme Runner \
  -configuration Release \
  -archivePath build/Runner.xcarchive \
  archive

# App Store Connect 업로드
xcodebuild -exportArchive \
  -archivePath build/Runner.xcarchive \
  -exportPath build/ipa \
  -exportOptionsPlist ExportOptions.plist
```

### 3.4 App Store Connect 업로드

1. Xcode → Window → Organizer
2. Archives 탭 → 최신 아카이브 선택
3. **Distribute App** 클릭
4. App Store Connect → Upload 선택
5. 업로드 완료 후 [App Store Connect](https://appstoreconnect.apple.com)에서:
   - 앱 정보 작성
   - 스크린샷 업로드
   - 심사 제출

---

## 4. 빠른 배포 체크리스트

### Android
```
[ ] 번들 ID 변경 (com.ptmate.app)
[ ] 릴리즈 키 생성 및 설정
[ ] key.properties 생성
[ ] build.gradle.kts 서명 설정
[ ] Firebase google-services.json 재설정
[ ] flutter build appbundle --release
[ ] Play Console 업로드
[ ] 스토어 등록정보 작성
[ ] 심사 제출
```

### iOS
```
[ ] 번들 ID 변경 (com.ptmate.app)
[ ] Apple Developer 가입 확인
[ ] Xcode 서명 설정
[ ] Firebase GoogleService-Info.plist 재설정
[ ] flutter build ios --release
[ ] Xcode Archive → Distribute
[ ] App Store Connect 정보 작성
[ ] 심사 제출
```

---

## 5. 주요 명령어 요약

```bash
# 프로젝트 경로
cd /Users/yunsu/proj/flutter_newhealth_app

# 클린 및 의존성
flutter clean && flutter pub get

# Android 빌드
flutter build appbundle --release  # Play Store용 (.aab)
flutter build apk --release        # 직접 배포용 (.apk)

# iOS 빌드
flutter build ios --release
flutter build ipa --release        # .ipa 파일 직접 생성

# 버전 확인
flutter --version

# 빌드 출력 위치
# Android: build/app/outputs/bundle/release/app-release.aab
# iOS: build/ios/ipa/ptmate.ipa
```

---

## 6. 문제 해결

### CocoaPods 오류 (iOS)
```bash
cd ios
pod deintegrate
pod install --repo-update
```

### Gradle 빌드 오류 (Android)
```bash
cd android
./gradlew clean
cd ..
flutter build appbundle --release
```

### 서명 오류
- key.properties 경로 확인
- 키스토어 비밀번호 확인
- Xcode에서 인증서 갱신

---

*생성일: 2026-01-16*
