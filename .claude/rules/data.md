---
paths:
  - "modules/data/**"
---

# Data layer rules (`modules/data`)

Implements the repository interfaces declared in `domain`. Depends on `domain` and `common`.

## Folders

| Folder | Holds |
|---|---|
| `lib/repositories/` | `<Name>RepositoryImpl implements <Name>Repository` |
| `lib/network/config/` | `NetworkConfig.provideDio`, `NetworkConstants` (paths, headers, timeouts), `EnvironmentServiceImpl` |
| `lib/network/interceptors/` | `AuthTokenInterceptor` (adds the `token` header, clears preferences on 401/403/422) |
| `lib/preferences/` | `Preferences` interface + `PreferencesImpl` over `SharedPreferences` |
| `lib/data_sources/remote/`, `lib/data_sources/local/` | Optional data sources when a repository combines several sources (only READMEs today) |
| `lib/init.dart` | `DataInit.initialize(getIt)` |

## Remote calls

- Use the single registered `Dio` (`getIt<Dio>()`, injected through the constructor). Don't create another
  Dio instance or add another HTTP client.
- The base URL comes from `EnvConfig.apiUrl`. Put endpoint paths in `NetworkConstants`.
- Catch `DioException` and return `TError(e.toFailure())` (`common/lib/core/failure/failure_mapper.dart`).
  Every failure the UI sees is a `Failure` (`ConnectionFailure`, `SocketTimeOutFailure`, `HttpFailure`, `UnexpectedFailure`).

```dart
class ProductRepositoryImpl implements ProductRepository {
  final Dio _dio;

  ProductRepositoryImpl(this._dio);

  @override
  Future<ResultType<List<Product>>> getProducts() async {
    try {
      final res = await _dio.get(NetworkConstants.productsPath);
      final items = (res.data['products'] as List)
          .map((json) => ProductDto.fromJson(json as Map<String, dynamic>).toModel())
          .toList();
      return TSuccess(items);
    } on DioException catch (e) {
      return TError(e.toFailure());
    }
  }
}
```

## Parsing (DTOs)

- No code generation: write `fromJson` (and `toJson` if needed) by hand.
- DTO classes live in `data` next to the repository or under `lib/dtos/`, named `<Name>Dto` in `<name>_dto.dart`,
  with a `toModel()` that returns the domain model. Domain models never see JSON.
- Parse defensively (`as num?`, `?.toDouble()`, defaults). A malformed payload should become a `TError`, not a crash.

## Local data

- Small key/value data: add getters/setters to the `Preferences` interface and `PreferencesImpl`.
- Only `data` touches `Preferences` or `SharedPreferences`. Other layers use a domain repository
  (`CommonRepository` for settings).
- There is no database, secure storage or cache layer. Adding one (for tokens, use secure storage) is an
  architecture decision.

## Registration

In `DataInit`, against the interface type, in the matching section (Network / Data Sources / Repositories):

```dart
getIt.registerLazySingleton<ProductRepository>(() => ProductRepositoryImpl(getIt()));
```

## Current state to know

`AuthRepositoryImpl` is a fake (waits one second and stores `'new-token'`); no repository calls Dio yet. Replace the
fake in real projects; in the template keep it as the example.
