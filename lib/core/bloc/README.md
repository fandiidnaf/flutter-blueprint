# `core/bloc`

Shared `bloc` / `cubit` lifecycle mixins preventing async emission crashes.

- `safe_emit_mixin.dart`: `SafeEmitMixin<S>` providing `safeEmit(nextState)` to guard async `Cubit` emissions when the widget disposes before an `await` settles.
