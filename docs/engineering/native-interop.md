# Native Interop Guide — `jnigen` (Android) & `ffigen` (iOS)

When a Flutter feature needs custom native platform functionality that built-in Flutter APIs and maintained `pub.dev` packages do not cover (hardware SDKs, NFC readers, device security checks, in-app update APIs, custom OS frameworks), `flutter-blueprint` prefers **type-safe bindings via `jnigen` and `ffigen`** over stringly-typed `MethodChannel` boilerplate.

> **Decision Reference**: See [`AGENTS.md`](../../AGENTS.md) and [`docs/engineering/platforms.md`](platforms.md). Note that `jnigen`, `ffigen`, `jni`, `jni_flutter`, `ffi`, and `objective_c` are **opt-in**—add them only when your downstream app actually introduces a native bridge.

---

## 1. Decision Order

1. **Built-in Flutter / Dart API** first.
2. **Maintained `pub.dev` package** (latest stable, verified for Android `builtInKotlin` + iOS SPM) second.
3. **`jnigen` (Android Kotlin/Java) & `ffigen` (iOS Swift/Obj-C/C)** third — reserve `MethodChannel` only for trivial one-off plugins or legacy SDKs that cannot expose clean bindings.

---

## 2. Recommended Directory Layout

Mirror every native bridge cleanly by capability so `core/services/<capability>/` hides platform specifics behind pure Dart interfaces:

```text
lib/core/
├─ native/
│  ├─ generated/<capability>/
│  │  ├─ android/                  # Output of tool/jnigen.dart (committed)
│  │  └─ ios/                      # Output of tool/ffigen.dart (committed)
│  └─ README.md
└─ services/<capability>/
   ├─ <capability>_service.dart    # Abstract I<Capability>Service contract
   ├─ models/                      # Pure Dart immutable DTOs / statuses
   ├─ impl/
   │  ├─ android_<capability>_service.dart   # Calls jnigen bindings
   │  ├─ ios_<capability>_service.dart       # Calls ffigen bindings
   │  └─ noop_<capability>_service.dart      # Fallback for tests / unsupported OS
   └─ README.md                    # Permissions, plist/manifest setup, verification

android/app/src/main/kotlin/<org>/<app>/nativebridge/<capability>/
└─ <Capability>Bridge.kt           # @Keep public object/class exposed to jnigen

ios/Runner/Native/<Capability>/
└─ <Capability>Bridge.swift        # @objc public final class exposed to ffigen

tool/
├─ jnigen.dart                     # Repeatable Android binding generator script
└─ ffigen.dart                     # Repeatable iOS binding generator script
```

---

## 3. Architecture & Data Flow

```text
Feature Bloc/Cubit
  └─▶ I<Capability>Service (abstract interface in core/services/<capability>/)
        ├─ Android: Android<Capability>Service ─▶ jnigen bindings ─▶ <Capability>Bridge.kt
        ├─ iOS:     Ios<Capability>Service     ─▶ ffigen bindings ─▶ <Capability>Bridge.swift
        └─ Tests:   Noop / Mock<Capability>Service
```

Register the platform-specific implementation once in `lib/core/di/core_module.dart` (switching on `defaultTargetPlatform` / `Platform.isAndroid` / `Platform.isIOS` and attaching `dispose:` callbacks on stateful singletons).

---

## 4. Android Setup (`jnigen`)

1. **Dependencies (latest from `pub.dev`)**:
   - Runtime: `jni`, `jni_flutter`
   - Dev: `jnigen`
2. **Kotlin Bridge Contract (`<Capability>Bridge.kt`)**:
   - Annotate bridge classes/methods with `@Keep` (`androidx.annotation.Keep`) so R8/ProGuard release minification does not strip methods called reflectively via JNI.
   - Use simple primitive/String/JSON/byte-array parameters and return types so bindings stay compact and easy to audit.
   - Run blocking hardware/I/O work on a background thread/coroutine and deliver callbacks cleanly back without holding stale `Activity` references.
3. **Accessing `Context` / `Activity`**:
   - Pass the Android `Application` or current `Activity` safely via `jni_flutter` helpers (or `Jni.getCachedApplicationContext()`), checking nullability and lifecycle state before invoking UI APIs.
4. **Generation & Verification**:
   - Run `fvm dart run tool/jnigen.dart` after editing Kotlin signatures.
   - Keep `android.newDsl=true` and `android.builtInKotlin=true` cleanly enabled.
   - Add JUnit unit tests under `android/app/src/test/` and verify via:
     ```bash
     cd android && ./gradlew :app:testProdDebugUnitTest :app:lintProdDebug --console=plain
     ```

---

## 5. iOS Setup (`ffigen` / Objective-C / Swift)

1. **Dependencies (latest from `pub.dev`)**:
   - Runtime: `ffi`, `objective_c`
   - Dev: `ffigen`
2. **Swift Bridge Contract (`<Capability>Bridge.swift`)**:
   - Inherit from `NSObject` and mark the class and exposed methods/properties with `@objc` / `@objcMembers`.
   - Ensure the Swift file belongs to the `Runner` target in Xcode (`ios/Runner.xcodeproj`).
   - Run UIKit calls on `DispatchQueue.main` and check `UIApplication.shared` scene/window APIs (`UIScene` compatible).
3. **Header / Bridging & SPM Caveats (Critical)**:
   - Always verify Swift Package Manager (SPM) compatibility and bridging headers (`Runner-Bridging-Header.h`) against live Apple / Flutter docs **and** plugin native sources in `~/.pub-cache/hosted/pub.dev/<pkg>-<ver>/`.
   - Never assume CocoaPods `Podfile` instructions apply when the project uses SPM.
   - **Shared Delegate Ordering**: When multiple native plugins hook `UNUserNotificationCenter.delegate` or `UIApplicationDelegate` (e.g., `firebase_messaging` + `flutter_local_notifications`), check exact delegate forwarding order in plugin source before modifying `AppDelegate.swift` or `SceneDelegate`.
   - Always document required `ios/Runner/Info.plist` usage descriptions and `Runner.entitlements` keys inside `lib/core/services/<capability>/README.md`.
4. **Generation & Verification**:
   - Run `fvm dart run tool/ffigen.dart` after editing Swift `@objc` signatures.
   - Add Swift Testing / XCTest unit tests under `ios/RunnerTests/` and verify via:
     ```bash
     xcodebuild test -workspace ios/Runner.xcworkspace -scheme prod -destination 'platform=iOS Simulator,name=iPhone 16'
     ```

---

## 6. Lifecycle, Error & Security Best Practices

- **Never throw raw JNI/Obj-C errors into UI**: catch native exceptions/status codes inside `impl/`, map them to typed domain statuses or `AppFailure`, and log redacted diagnostics through `AppLogger`.
- **Release native references**: release temporary `JObject` / `JReference` handles when using `jnigen` inside loops or long-running streams (`using` arena or `.release()`).
- **Memoize async initializers**: guard concurrent one-shot initialization calls with an in-flight `Future<void>? _pendingInit` rather than setting `_isInitialized = true` before `await` finishes.
- **No domain coupling**: keep bridge DTOs generic and push business workflows into `lib/features/<feature>/`.
