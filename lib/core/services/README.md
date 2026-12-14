# `core/services`

Platform and third-party vendor abstractions (Push Notifications, Analytics, Biometrics, Printer, Scanner, etc.).

## Folder Structure Convention

Keep this folder empty until a service is actively implemented. When adding a new service, create a dedicated subfolder with **separate interface and implementation files**:

```text
lib/core/services/
└─ <service_name>/
   ├─ <service_name>_service.dart        # abstract interface class I<Name>Service
   ├─ <vendor>_<service_name>_impl.dart  # concrete implementation
   └─ noop_<service_name>_impl.dart      # optional fallback / test / unsupported-platform stub
```

Wire the active implementation inside `lib/core/di/core_module.dart`.
