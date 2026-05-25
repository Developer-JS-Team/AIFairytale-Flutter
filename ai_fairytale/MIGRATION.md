# AIFairytale iOS → Flutter (BLoC) 마이그레이션 보고서

이 문서는 `AIFairytale-ios`(SwiftUI + Moya/Alamofire + `@Observable` ViewModel) 프로젝트를
`AIFairytale-Flutter/ai_fairytale`(Flutter + flutter_bloc + Dio)로 1:1 포팅한 작업의
전체 변경 내역을 기록합니다.

## 1. 핵심 결정 사항

| 항목 | iOS 원본 | Flutter 신규 | 비고 |
|------|----------|--------------|------|
| 아키텍처 | MVVM (`@Observable` ViewModel) | **BLoC** (`flutter_bloc`) | 사용자 요청으로 BLoC 채택 |
| 상태 변화 | `@Observable` 속성 변경 | `Bloc<Event, State>` + `copyWith` | 단방향 데이터 흐름 |
| 네트워크 | Moya + Alamofire | Dio + Interceptor | 인터셉터에서 401 → 토큰 갱신 |
| DI | `static` 싱글톤 (Service.provider) | `get_it` 싱글톤 | `getIt<T>()`로 주입 |
| 보안 저장소 | Keychain (`KeychainManager`) | `flutter_secure_storage` | 안드로이드는 EncryptedSharedPreferences |
| 최초 실행 플래그 | `UserDefaults` | `shared_preferences` | `hasLaunchedBefore` 키 동일 |
| 네비게이션 | `NavigationStack` + 라우터 | `MaterialPageRoute` + `AuthBloc` | 인증 상태로 화면 분기 |
| 이미지 캐싱 | `AsyncImage` | `cached_network_image` | 디스크 캐시 |
| 이미지 선택 | `PhotosPicker` | `image_picker` | 갤러리 한정 |

기능/UX는 1:1 유지, 상태 관리만 ViewModel → BLoC로 교체했습니다.

## 2. 폴더 구조

```
lib/
├── main.dart                       — 부트스트랩 (DI → AuthBloc → runApp)
├── app/
│   └── app.dart                    — MaterialApp + AuthBloc 상태로 LoginPage/RootPage 분기
├── core/
│   ├── di/injection.dart           — get_it 싱글톤 등록
│   ├── network/
│   │   ├── api_constants.dart      — baseUrl + endpoint 경로
│   │   ├── api_client.dart         — public/authenticated Dio 분리
│   │   └── auth_interceptor.dart   — accessToken 자동 첨부 + 401 시 refresh
│   ├── storage/token_storage.dart  — secure_storage 래퍼
│   └── theme/app_colors.dart       — 공통 컬러 상수
├── data/
│   ├── models/
│   │   ├── api_response.dart       — 공통 `ApiResponse<T>` + `EmptyResponse`
│   │   ├── auth_models.dart        — Login/SignUp/TokenRefresh/DuplicateCheck
│   │   ├── user_model.dart         — UserProfileResponse
│   │   ├── story_model.dart        — StoryResponse (+ statusText)
│   │   └── chapter_model.dart      — ChapterResponse
│   └── services/
│       ├── auth_service.dart       — signIn/signUp/checkLoginId/checkNickname/checkEmail
│       ├── user_service.dart       — getMyProfile/updateProfile/changePassword/uploadProfileImage
│       ├── story_service.dart      — getMyStories/createStory/getStory/updateStory/deleteStory
│       └── chapter_service.dart    — getChapters/getChapter/generateChapter/finishStory
└── presentation/
    ├── auth/
    │   ├── bloc/                   — AuthBloc (앱 전역 인증 상태)
    │   ├── login/{bloc,view}       — LoginBloc + LoginPage
    │   └── signup/{bloc,view}      — SignUpBloc + SignUpPage
    ├── home/{bloc,view}            — HomeBloc + HomePage (목록/생성/수정/삭제)
    ├── story_detail/{bloc,view}    — StoryDetailBloc + StoryDetailPage (페이징/생성/마무리)
    ├── setting/{bloc,view}         — SettingBloc + SettingPage (프로필/비번/이미지)
    ├── root/root_page.dart         — TabCase 기반 BottomNavigationBar
    └── common/
        ├── enums/                  — TabCase, LoginTextFieldType
        └── widgets/login_text_field.dart
```

## 3. iOS ↔ Flutter 파일 1:1 매핑

| iOS 파일 | Flutter 대응 파일 |
|----------|--------------------|
| `App/AIFairytaleApp.swift` | `lib/main.dart`, `lib/app/app.dart` |
| `Navigation/AuthState.swift` | `lib/presentation/auth/bloc/auth_bloc.dart` |
| `Navigation/NavigationRouter.swift` | `Navigator.push/pop` (별도 라우터 미사용) |
| `Navigation/{Auth,Main}NavigationRoutingView.swift` | `AIFairytaleApp` `BlocBuilder` 분기 |
| `Navigation/NavigationDestination.swift` | (불필요 — 화면 직접 push) |
| `Models/Model.swift` (빈 파일) | (생략) |
| `Models/AuthModel.swift` | `lib/data/models/auth_models.dart`, `api_response.dart` |
| `Models/UserModel.swift` | `lib/data/models/user_model.dart` |
| `Models/StoryModel.swift` | `lib/data/models/story_model.dart` |
| `Models/ChapterModel.swift` | `lib/data/models/chapter_model.dart` |
| `Network/NetworkService.swift` (AuthAPI) | `core/network/api_constants.dart` + `data/services/auth_service.dart` |
| `Network/UserAPI.swift` + `UserService.swift` | `data/services/user_service.dart` |
| `Network/StoryAPI.swift` + `StoryService.swift` | `data/services/story_service.dart` |
| `Network/ChapterAPI.swift` + `ChapterService.swift` | `data/services/chapter_service.dart` |
| `Network/NetworkProvider.swift` | `core/network/api_client.dart` |
| `Network/AuthInterceptor.swift` | `core/network/auth_interceptor.dart` |
| `Network/TokenStorage.swift` + `Service/KeychainManager.swift` | `core/storage/token_storage.dart` |
| `Common/Enum/LoginTextFieldType.swift` | `presentation/common/enums/login_text_field_type.dart` |
| `Common/Enum/TabCase.swift` | `presentation/common/enums/tab_case.dart` |
| `Common/UIComponents/LoginTextFieldView.swift` | `presentation/common/widgets/login_text_field.dart` |
| `Presentations/RootView.swift` | `presentation/root/root_page.dart` |
| `Presentations/Login/{ViewModels,Views}` | `presentation/auth/login/{bloc,view}` |
| `Presentations/SignUp/{ViewModels,Views}` | `presentation/auth/signup/{bloc,view}` |
| `Presentations/Home/{ViewModels,Views}` | `presentation/home/{bloc,view}` |
| `Presentations/StoryDetail/{ViewModels,Views}` | `presentation/story_detail/{bloc,view}` |
| `Presentations/Setting/{ViewModels,Views}` | `presentation/setting/{bloc,view}` |

## 4. 의존성 추가 (`pubspec.yaml`)

```yaml
dependencies:
  flutter_bloc: ^9.1.0          # BLoC 패턴
  bloc: ^9.0.0
  equatable: ^2.0.7             # 상태 동등성
  get_it: ^8.0.3                # DI 컨테이너
  dio: ^5.7.0                   # HTTP (Moya 대체)
  flutter_secure_storage: ^9.2.4 # Keychain 대체
  shared_preferences: ^2.3.4    # UserDefaults 대체
  image_picker: ^1.1.2          # PhotosPicker 대체
  cached_network_image: ^3.4.1  # AsyncImage 대체
```

## 5. ViewModel → BLoC 변환 패턴

### iOS (@Observable)

```swift
@Observable
final class LoginViewModel {
  var loginId: String = ""
  var password: String = ""
  var isLoading: Bool = false

  func signIn(authState: AuthState) async { ... }
}
```

### Flutter (BLoC)

```dart
class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc({...}) : super(const LoginState()) {
    on<LoginIdChanged>((e, emit) => emit(state.copyWith(loginId: e.value)));
    on<LoginPasswordChanged>(...);
    on<LoginSubmitted>(_onSubmitted);
  }
}
```

- `@Observable` 속성 변경 → `Event` 추가 + `state.copyWith(...)` `emit`
- `func signIn()` → `on<LoginSubmitted>(_onSubmitted)` 핸들러
- `authState.login()` 직접 호출 → `BlocListener`가 success 상태 감지 시 `AuthBloc.add(AuthLoggedIn())`

각 BLoC가 받는 이벤트 / 발행하는 상태는 다음 표 참고.

### 5.1 AuthBloc — 앱 전역 인증

| Event | 처리 |
|-------|------|
| `AuthStarted` | 최초 실행 플래그 점검 → 키체인 초기화 → 토큰 존재 시 authenticated |
| `AuthLoggedIn` | authenticated |
| `AuthLoggedOut` | 토큰 삭제 → unauthenticated |

`AuthStatus { unknown, authenticated, unauthenticated }` 3-state로 부트스트랩 중 깜빡임 방지.

### 5.2 LoginBloc

| Event | State 영향 |
|-------|-----------|
| `LoginIdChanged` / `LoginPasswordChanged` | 폼 입력 |
| `LoginSubmitted` | `isFormValid` 검증 → `signIn()` → 토큰 저장 → success/failure |

DioException은 401 / 그 외 / 네트워크 에러로 한글 메시지 매핑 (iOS와 동일).

### 5.3 SignUpBloc — 가장 복잡

iOS의 SwiftUI `FocusState onChange` 콜백을 BLoC 이벤트로 치환:

- `SignUpLoginIdFocusLost`/`SignUpNicknameFocusLost`/`SignUpEmailFocusLost`
  → 정규식 검증 후 중복 확인 API 호출 → `is*Available` 갱신
- `SignUp{Field}Changed` → `clear*Available: true`로 이전 결과 무효화

유효성 규칙은 iOS와 동일:
- 아이디: `^[a-zA-Z][a-zA-Z0-9]{3,19}$`
- 닉네임: 2~20자
- 이메일: 일반 RFC 정규식 (선택 입력)
- 비밀번호: 4~30자

### 5.4 HomeBloc

iOS `showCreateSheet`/`showEditSheet`/`showDeleteAlert` 플래그를 그대로 사용,
View 쪽에서 `BlocListener`가 플래그 변경을 감지해 modal bottom sheet / dialog를 띄움.

### 5.5 StoryDetailBloc

- 페이징 (`currentPage`, `isLastPage`, `currentChapter`) getter는 그대로 상태 위에서 계산
- `StoryDetailRequested`가 chapters와 storyStatus를 같이 불러옴 (iOS 동작 동일)
- `generateChapter` / `selectChoice` / `finishStory` 분기 유지
- 마무리 입력창 토글 → `showFinishInput`

### 5.6 SettingBloc

- 펼침/접힘 두 섹션(profile/password)은 `is*Expanded` 토글
- `image_picker`로 갤러리에서 이미지 선택 후 `SettingProfileImagePicked(filePath)` 이벤트
- 비밀번호 변경 시 DioException status 400 → "현재 비밀번호가 올바르지 않습니다." (iOS와 동일)

## 6. 네트워크 / 인증 흐름

### 6.1 두 개의 Dio 인스턴스 분리

```dart
ApiClient.create(...)
  publicDio          // 인증 불필요 (로그인/회원가입/중복체크/토큰갱신)
  authenticatedDio   // accessToken 자동 첨부 + 401 시 refresh
```

iOS의 `NetworkProvider.authProvider()` / `authenticatedProvider()` 패턴과 1:1 대응.

### 6.2 토큰 갱신 (`AuthInterceptor.onError`)

iOS `AuthInterceptor`와 동일한 큐잉 전략:

1. 401 응답 발생 시 현재 요청을 `_pending` 큐에 적재
2. `_isRefreshing == false`면 `/auth/token/refresh` 호출 (별도 `refreshDio`로 무한 루프 차단)
3. 성공 시 새 토큰 저장 → 큐의 모든 요청에 새 헤더 붙여 `refreshDio.fetch()`로 재시도
4. 실패 시 `onForceLogout` 콜백 호출 → `AuthBloc.add(AuthLoggedOut())` → 로그인 화면

### 6.3 최초 실행 키체인 초기화

iOS와 동일하게 `hasLaunchedBefore` 키를 `SharedPreferences`에 저장하여
앱 재설치 시 잔존 토큰이 자동 로그인되는 문제를 막습니다 (`AuthBloc._onStarted`).

## 7. UI 컴포넌트 매핑

| SwiftUI | Flutter |
|---------|---------|
| `NavigationStack` + `navigationDestination` | `Navigator.push(MaterialPageRoute)` |
| `TabView` + `TabCase` | `BottomNavigationBar` + `IndexedStack` (탭 상태 유지) |
| `.sheet` | `showModalBottomSheet` |
| `.alert` | `showDialog<bool>` (AlertDialog) |
| `@FocusState` | `FocusNode.addListener` |
| `AsyncImage` | `CachedNetworkImage` |
| `PhotosPicker` | `ImagePicker().pickImage(source: gallery)` |
| `ProgressView` | `CircularProgressIndicator` |
| `SecureField` | `TextField(obscureText: true)` |
| `Menu` (...) | `PopupMenuButton<String>` |
| `Capsule` | `StadiumBorder` |
| `RoundedRectangle(cornerRadius:)` | `BorderRadius.circular(...)` |
| `Color(.systemGray6)` | `Color(0xFFF2F2F7)` (iOS systemGray6 RGB) |

## 8. 동작 검증

- `flutter pub get`: 성공 (80개 패키지 설치)
- `flutter analyze`: **에러 0건**, info 10건 (모두 `prefer_initializing_formals` — BLoC DI 표준 스타일이라 의도적 유지)
- iOS와 동일한 baseURL (`https://jsteam.site/api/v1`), 동일 엔드포인트, 동일 status 한글 변환

## 9. 미구현 / TODO

- iOS와 동일하게 **회원 탈퇴 API**는 미구현 (UI만 존재, 다이얼로그 후 TODO 표시)
- 이미지 업로드는 `image_picker`의 `XFile.path`로 처리. iOS와 다르게 `Data` 직접 전송이 아닌 `MultipartFile.fromFile` 사용
- `RootView`의 탭 전환 시 `popToRootView()`는 Flutter에서 각 탭이 독립 `IndexedStack`이라 별도 처리 불필요

## 10. 실행

```bash
cd ai_fairytale
flutter pub get
flutter run
```

`AndroidManifest.xml` / `Info.plist`에 다음 권한 추가가 필요할 수 있습니다 (iOS 원본 프로젝트의 권한과 동일):

- iOS: `NSPhotoLibraryUsageDescription` (이미지 선택용)
- Android: 인터넷 권한 (기본 포함), 외부 이미지 캐시 디렉터리 접근
