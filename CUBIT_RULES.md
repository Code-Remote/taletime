# Concise Cubit Implementation Rules

> **Prerequisites**: Use Mason brick to generate feature scaffolding first:
> `mason make feature --feature_name [name] --use_local_datasource [true/false]`

The brick creates the foundation (domain, data, presentation layers, base cubit/state/event, dependencies).
These rules cover what to do **after** generation and patterns not handled by the brick.

---

## 📂 File Organization (Widget-Level Cubits)

The Mason brick generates **feature-level** cubits. For widget-specific cubits:

**Single widget cubit:**
```
lib/features/[feature]/presentation/widgets/[widget_name]_cubit.dart
lib/features/[feature]/presentation/widgets/[widget_name]_state.dart
lib/features/[feature]/presentation/widgets/[widget_name]_event.dart
```

**Multiple widget cubits:**
```
lib/features/[feature]/presentation/widgets/
  ├── [widget1]/
  │   ├── [widget1]_cubit.dart
  │   ├── [widget1]_state.dart
  │   └── [widget1]_event.dart
  └── [widget2]/
      ├── [widget2]_cubit.dart
      ├── [widget2]_state.dart
      └── [widget2]_event.dart
```

**Remember:** Register widget cubits in `[feature]_dependencies.dart` as factories.

---

## 🎯 Cubit Implementation Patterns

### Method Naming
Use **action-oriented names** for public methods (what the user does):

✅ **Good:**
```dart
void handleLoginTap() { ... }
void handleSearchSubmit(String query) { ... }
void handleRetry() { ... }
void handleItemSelect(Item item) { ... }
```

❌ **Bad:**
```dart
void login() { ... }
void search(String query) { ... }
void retry() { ... }
void selectItem(Item item) { ... }
```

### Async Operations

**Always** use explicit success/failure checks:

✅ **Good:**
```dart
final result = await _repository.getData();

if (result.isSuccess) {
  safeEmit(state.copyWith(data: result.data, isLoading: false));
  safeEmitPresentation(DataLoadedSuccessfully(result.data!));
} else {
  safeEmit(state.copyWith(
    isLoading: false,
    hasError: true,
    exception: result.exception,  // AppException, not String!
  ));
}
```

❌ **Never use:**
```dart
result.when(
  success: (data) => ...,
  failure: (error) => ...,
);
```

### Error Handling

- **Only use `AppException`** (never error message strings)
- UI layer maps exceptions to user-friendly messages
- Include exception in state for UI to handle

```dart
// In Cubit - just pass the exception
safeEmit(state.copyWith(
  hasError: true,
  exception: result.exception,  // AppException
));

// UI handles translation
Text(
  // map AppException to user message based on Localization implementation
)
```

---

## 📋 Event Guidelines

Events are **business-focused** single events (what happened), not UI-focused (what to do):

✅ **Good (Business Events):**
```dart
sealed class AuthEvent {
  const AuthEvent();
}

class AuthEventLoggedIn extends AuthEvent {
  const UserLoggedIn(this.user);
  final User user;
}

class AuthEventDataFetched extends AuthEvent {
  const AuthEventDataFetched(this.data);
  final Data data;
}

class AuthEventSessionExpired extends AuthEvent {
  const AuthEventSessionExpired();
}
```

❌ **Bad (UI Events):**
```dart
// Don't do this - these are UI concerns, not business events
class NavigateToHome extends AuthEvent { }
class ShowSnackbar extends AuthEvent { }
class ShowLoadingDialog extends AuthEvent { }
```

**Remember:**
- Events are **internal** to the cubit
- Widgets call cubit **methods** directly, not events
- Events triggered by `safeEmitPresentation` for navigation/side effects
- Events always start with the sealed class name suffixed with the eventName(e.g., `AuthEventSomething`, not just `Something` or `SomethingEvent`)

---

## 📊 State Management

### State Properties

```dart
class FeatureState extends Equatable {
  const FeatureState({
    this.data,
    this.isLoading = false,
    this.hasError = false,
    this.exception,  // AppException only!
  });

  final Data? data;
  final bool isLoading;
  final bool hasError;
  final AppException? exception;  // NOT String errorMessage

  // copyWith for updates
  FeatureState copyWith({...}) { ... }

  @override
  List<Object?> get props => [data, isLoading, hasError, exception];

  // ❌ NO toString override - use Equatable props for debugging
}
```

### State Updates

Always use `safeEmit`:
```dart
safeEmit(state.copyWith(isLoading: true));  // ✅
emit(state.copyWith(isLoading: true));      // ❌ Never use
```

Always use `safeEmitPresentation` for events:
```dart
safeEmitPresentation(UserLoggedIn(user));  // ✅
emitPresentation(UserLoggedIn(user));      // ❌ Never use
```

---

## 🧹 Cleanup

Always clean up resources in `close()`:

```dart
@override
Future<void> close() {
  _subscription?.cancel();
  _controller?.close();
  return super.close();
}
```

---

## ✅ Quick Checklist

Before committing a cubit:

- [ ] Uses `part` directives (cubit ← state, event)
- [ ] State extends `Equatable` with `props`
- [ ] Event does NOT extend `Equatable`
- [ ] Repositories are required named params → private fields
- [ ] Public methods are action-oriented (`handleXTap`)
- [ ] Uses `result.isSuccess` / `result.isFailure`
- [ ] Uses `safeEmit` for states, `safeEmitPresentation` for events
- [ ] Errors use `AppException`, never strings
- [ ] Events are business-focused (not UI-focused)
- [ ] Cleanup handled in `close()` if needed
- [ ] Registered in `[feature]_dependencies.dart`

---

## 📚 Example: Complete Cubit

```dart
// login_cubit.dart
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:we_compare_luiers/core/exceptions/app_exception.dart';
import 'package:we_compare_luiers/core/presentation/bloc/bloc_presentation_mixin.dart';
import 'package:we_compare_luiers/features/auth/domain/entities/user.dart';
import 'package:we_compare_luiers/features/auth/domain/repositories/auth_repository.dart';

part 'login_state.dart';
part 'login_event.dart';

class LoginCubit extends Cubit<LoginState>
    with BlocPresentationMixin<LoginState, LoginEvent> {
  LoginCubit({
    required AuthRepository authRepository,
  })  : _authRepository = authRepository,
        super(const LoginState());

  final AuthRepository _authRepository;

  void handleLoginTap(String email, String password) async {
    safeEmit(state.copyWith(isLoading: true, hasError: false, clearException: true));

    final result = await _authRepository.login(email, password);

    if (result.isSuccess) {
      safeEmit(state.copyWith(isLoading: false));
      safeEmitPresentation(UserLoggedIn(result.data!));
    } else {
      safeEmit(state.copyWith(
        isLoading: false,
        hasError: true,
        exception: result.exception,
      ));
    }
  }

  void handleRetry() {
    safeEmit(state.copyWith(hasError: false, clearException: true));
  }
}
```

```dart
// login_state.dart
part of 'login_cubit.dart';

class LoginState extends Equatable {
  const LoginState({
    this.isLoading = false,
    this.hasError = false,
    this.exception,
  });

  final bool isLoading;
  final bool hasError;
  final AppException? exception;

  LoginState copyWith({
    bool? isLoading,
    bool? hasError,
    AppException? exception,
    bool clearException = false,
  }) {
    return LoginState(
      isLoading: isLoading ?? this.isLoading,
      hasError: hasError ?? this.hasError,
      exception: clearException ? null : exception ?? this.exception,
    );
  }

  @override
  List<Object?> get props => [isLoading, hasError, exception];
}
```

```dart
// login_event.dart
part of 'login_cubit.dart';

sealed class LoginEvent {
  const LoginEvent();
}

class LoginEventUserLoggedIn extends LoginEvent {
  const LoginEventUserLoggedIn(this.user);
  final User user;
}

class LoginEventFailed extends LoginEvent {
  const LoginEventFailed();
}
```

---

That's it! The Mason brick handles the architecture, these rules handle the implementation details.
