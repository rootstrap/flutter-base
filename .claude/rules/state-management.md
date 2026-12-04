---
paths:
  - "modules/domain/lib/bloc/**/*.dart"
  - "modules/common/lib/core/**/*.dart"
  - "app/lib/presentation/**/*.dart"
  - "app/lib/main/**/*.dart"
---

# State management rules (flutter_bloc Cubits)

State is managed with **Cubits** from `flutter_bloc`. There are no `Bloc` classes with events; don't add them
without an architecture decision. Cubits are domain classes: they live in `modules/domain/lib/bloc/<feature>/`.

## Building blocks

| Type | File | Use it for |
|---|---|---|
| `BaseCubit<T>` | `domain/lib/bloc/base_cubit.dart` | Any async screen (load, submit). State is `Resource<T>`. |
| `ListBlocState<T>` | `domain/lib/bloc/list_cubit.dart` | A list with local add/remove/set/clear, built on `BaseCubit<List<T>>`. |
| `Resource<T>` | `common/lib/core/resource.dart` | The state: `RLoading` / `RSuccess` / `RError`. Each keeps the last `data`; `RError` also has `exception` and `message`. |
| `ResultType<T>` | `common/lib/core/result_type.dart` | What services return: sealed `TSuccess(data)` / `TError(error)`. |
| `CancelableCubitMixin` | `common/lib/core/mixins/cancelable_cubit_mixin.dart` | Cancels in-flight futures when the cubit closes. Wrap calls with `toCancelable(...)`. |
| Plain `Cubit<S>` + immutable state with `copyWith` | `domain/lib/bloc/app/` | Synchronous settings state (`AppCubit` / `AppState`). |

`BaseCubit` helpers: `isLoading()`, `isSuccess(data)`, `isError(exception)`, and `onResult(result)`, which maps
`TSuccess` → `RSuccess` and `TError` → `RError`.

## Writing a cubit

```dart
// modules/domain/lib/bloc/products/products_cubit.dart
class ProductsCubit extends BaseCubit<List<Product>> with CancelableCubitMixin {
  final ProductService _service;

  ProductsCubit(this._service) : super(RSuccess(data: const []));

  Future<void> load() async {
    isLoading();
    onResult(await toCancelable(_service.getProducts()));
  }
}
```

- File names: `<feature>_cubit.dart` and, when the state is its own type, `<feature>_state.dart` in the same folder.
- Depend on a **service**, injected through the constructor. Never on a repository implementation, Dio or
  `Preferences`, and never on another cubit.
- Start from a meaningful state: `RSuccess(data: <empty value>)`, or a sealed "unknown" state like
  `AuthStateUnknown()`.
- Call `isLoading()` before the await, then `onResult(...)` (or a `switch` on `TSuccess` / `TError`) after it.
  `mapSuccess` / `mapError` also work for side effects, as `AuthCubit` does.
- Multi-variant state: a `sealed class` hierarchy used as the `T` of `Resource<T>` (see `auth_state.dart`).
  Settings-like state: an immutable class with `final` fields and `copyWith` (see `app_state.dart`).
- No `BuildContext`, widgets, strings for the UI, or navigation inside cubits. Expose state; the widget decides.

## Global vs screen cubits

- **Global** (live for the whole app): only `AppCubit` (theme, language) and `AuthCubit` (session) today.
  They are `registerSingleton` in `DomainInit` and provided once in `App` (`MultiBlocProvider`). Add a new
  global cubit only when several unrelated screens need the same live state.
- **Screen** (the default for a new feature): not registered in GetIt. Create it in the page so it is closed
  with the route:

```dart
BlocProvider(
  create: (_) => ProductsCubit(getIt())..load(),
  child: const ProductsView(),
)
```

## Consuming state in widgets

- Rebuild: `BlocBuilder<ProductsCubit, Resource<List<Product>>>` and branch on the subtype:
  `RLoading` → a spinner or `PrimaryButton(isLoading: true)`, `RError` → `FailureWidget(failure: state.exception as Failure?, onRetry: ...)`,
  `RSuccess` → content from `state.data`.
- Side effects (navigation, snackbars): `BlocListener` with a `listenWhen`, as the `/` route does for `AuthCubit`.
  Both at once: `BlocConsumer`.
- Trigger actions with `context.read<FooCubit>().method()` in callbacks. Never in `build`.
- Read one field and rebuild only when it changes: `context.select<AppCubit, ThemeType>((c) => c.state.themeType)`.
- Pass a cubit to a pushed subtree with `BlocProvider.value`, not by creating a second instance.

## Tests

Every public cubit method gets a `blocTest` for success and error paths with a mocked service. See
[testing.md](testing.md).
