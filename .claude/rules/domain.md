---
paths:
  - "modules/domain/**"
---

# Domain layer rules (`modules/domain`)

Business logic: models, repository interfaces, services, cubits (see [state-management.md](state-management.md))
and `EnvConfig`. Depends only on `common`.

## Folders

| Folder | Holds | Example |
|---|---|---|
| `lib/models/` | Immutable models and enums. No JSON, no Flutter widgets. | `user.dart`, `app_lang.dart` |
| `lib/repositories/` | Abstract repository interfaces, one per data area | `auth_repository.dart` |
| `lib/services/` | Services that orchestrate repositories and hold business rules | `auth_service.dart` |
| `lib/bloc/<feature>/` | Cubit + state | `bloc/auth/auth_cubit.dart` |
| `lib/env/` | `EnvConfig` (environment and API URL lookup) | `env_config.dart` |
| `lib/init.dart` | `DomainInit.initialize(getIt)`: services, then global cubits | |

## Models

- `final` fields, a `const` constructor when possible, `copyWith` when the model changes over time.
- Enums that are persisted or sent over the wire provide `toName()` and `static fromName(String)` (see `AppLang`, `ThemeType`).
- Domain models never know JSON. Parsing lives in `data` and maps to the model.

## Repository interfaces

```dart
// modules/domain/lib/repositories/product_repository.dart
abstract class ProductRepository {
  Future<ResultType<List<Product>>> getProducts();
  Future<ResultType<Product>> getProduct(String id);
}
```

- Async methods that can fail return `Future<ResultType<T>>`. Use `ResultType<void>` for commands.
- Synchronous reads of local state may return plain values (`bool isLoggedIn()`), as `AuthRepository` does.
- Name: `<Name>Repository` in `<name>_repository.dart`. The implementation is `<Name>RepositoryImpl` in `data`.

## Services

```dart
// modules/domain/lib/services/product_service.dart
class ProductService {
  final ProductRepository _repository;

  ProductService(this._repository);

  Future<ResultType<List<Product>>> getProducts() => _repository.getProducts();
}
```

- One service per domain area, named `<Name>Service` in `<name>_service.dart` (snake_case file name).
- Put cross-repository logic and business rules here, not in cubits and not in widgets.
- Register in `DomainInit`: `getIt.registerLazySingleton(() => ProductService(getIt()));`
- A service interface is needed only when `data` must implement it (`EnvironmentService` is the example).

## Dependencies

Only `common` from the workspace. `flutter_bloc` and `get_it` are allowed. Never import `dio`,
`shared_preferences`, `package:data/...` or `package:app/...` here.
