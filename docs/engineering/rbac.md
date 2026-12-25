# Role-Based Access Control (RBAC) Pattern Guide

Reference architecture for adding declarative, zero-dependency RBAC to apps built from `flutter-blueprint`. This guide is **opt-in**: the base template keeps `lib/core/` lean until your app needs role-based authorization.

## Core Principles

1. **Capability-Based Checks** — Features, Cubits/Blocs, and route guards check explicit permissions (e.g., `UserPermission.viewFinancialSummary`), **never** hardcoded role strings like `'admin'` or `'owner'`.
2. **Fail-Closed (Least Privilege)** — Unknown or missing roles map to `AppRole.unknown` with minimal safe access (e.g., `viewSettings` / logout only) and redirect safely to a landing route where the user can sign out.
3. **Separate RBAC from Tenant Feature Flags** — User permissions (`UserPermission`) stay separate from backend tenant/plan feature flags (`hasBilling`, `enableOfflineMode`, etc.).

---

## 1. End-to-End Flow

```mermaid
flowchart LR
    Login["Auth API Login<br/>(role / access)"] --> Store["ISessionStore<br/>(encrypted storage)"]
    Store --> Role["AppRole.parse(raw)<br/>(admin | member | viewer | unknown)"]
    Role --> Policy["RolePermissionPolicy<br/>Map<AppRole, Set<UserPermission>>"]
    Policy --> AC["AccessControl<br/>(can / canAll / canAny<br/>+ optional overridePermissions)"]
    AC --> Guard["RoutePermissionGuard<br/>(AppRouter.redirect)"]
    AC --> Shell["MainShellTab<br/>(visibleTabsForAccess)"]
    AC --> Cubit["Feature Cubit/Bloc<br/>(skip forbidden API calls)"]
    AC --> Gate["PermissionGate<br/>(UI hide / fallback)"]
    Guard -->|"Forbidden deep link"| Denied["AuthSessionNotifier.deniedEvent<br/>(one-shot nonce)"]
    Denied --> Toast["MainShellPage<br/>(post-frame AppToast warning)"]
```

---

## 2. Recommended File Layout

```text
lib/core/auth/
├─ app_role.dart                 # enum AppRole { admin, member, viewer, unknown } + parse()
├─ user_permission.dart          # Avoid name clash with OS permission enums
├─ role_permission_policy.dart   # Exhaustive Map<AppRole, Set<UserPermission>>
└─ access_control.dart           # can / canAll / canAny + optional overridePermissions

lib/core/widgets/auth/
└─ permission_gate.dart          # Declarative hide / fallback wrapper for UI sections

lib/navigation/config/
└─ route_permission_guard.dart   # Longest-prefix route -> permission map + safe redirect path
```

---

## 3. Implementation Checklist

1. **Avoid Enum Collisions**: Name the RBAC capability enum `UserPermission` or `StaffPermission` if your app also uses `AppPermission` for OS runtime permissions (camera, location, Bluetooth).
2. **Centralize Route Protection**: Match routes using **longest-prefix** (`location == prefix || location.startsWith('$prefix/')`) so nested sub-routes inherit protection automatically.
3. **One-Shot Access Denied Feedback**: When `GoRouter.redirect` blocks a direct deep link (distinct from initial boot landing redirect), emit a one-shot nonce event on `AuthSessionNotifier` and render `AppToast.show(..., tone: AppToastTone.warning)` inside `MainShellPage` post-frame.
4. **Hide Single-Tab Navigation Chrome**: When a restricted role can access only 1 shell tab (`tabs.length <= 1`), render `Scaffold(body: navigationShell)` without bottom bar / navigation rail.
5. **Skip Forbidden API Calls**: Check `accessControl.can(...)` inside Blocs/Cubits before firing restricted backend requests so clients never trigger predictable `403` bursts.
6. **Future Dynamic Permissions**: Support an optional `overridePermissions` set inside `AccessControl` so switching later from static role matrices to backend-supplied permission arrays requires zero caller changes.

---

## 4. Recommended Tests

- Exhaustiveness unit test asserting `RolePermissionPolicy` covers every `AppRole` value.
- `PermissionGate` widget test verifying `child` vs `fallback`.
- `RoutePermissionGuard` unit test covering allowed routes, nested sub-routes, and fail-closed unknown roles.
- `AppRouter` end-to-end redirect test verifying denied-event toast handling.
