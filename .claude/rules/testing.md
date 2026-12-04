---
paths:
  - "**/test/**"
  - "**/integration_test/**"
---

# Testing rules

Background and commands: [docs/development/testing.md](../../docs/development/testing.md).

## Where tests go

Mirror `lib/` under the owning package's `test/`, with the `_test.dart` suffix:
`modules/domain/lib/bloc/auth/auth_cubit.dart` → `modules/domain/test/bloc/auth/auth_cubit_test.dart`.
Tests exist today only in `app`, `common`, `domain` and `tool/project_init`. When a package gets its first test,
create its `test/` directory (`melos run test` picks it up) and add `<pkg>/test` to `sonar.tests` in
`sonar-project.properties`.

## What a change must test

| Change | Minimum |
|---|---|
| Cubit | `blocTest` per public method: the success and error state sequences |
| Service | unit test with a mocked repository interface |
| Repository implementation | DTO → model mapping, and `DioException` → `Failure` for each handled error |
| `common` utility | unit tests for every branch |
| Page or significant widget | widget test for the loading, error and success renderings |
| Bug fix | a regression test that fails without the fix |

## Tools

- Mocks: **`mocktail` only** (no codegen). Don't add `mockito`.
- Cubits: `bloc_test` (`blocTest`, `MockCubit`). It is an `app` dev dependency today; add it to the package's
  `dev_dependencies` (for example `modules/domain`) before the first cubit test there.
- Flutter packages: `flutter_test`. Pure Dart (`tool/project_init`): `test`.

```dart
class _MockProductService extends Mock implements ProductService {}

void main() {
  late _MockProductService service;
  setUp(() => service = _MockProductService());

  blocTest<ProductsCubit, Resource<List<Product>>>(
    'emits loading then success',
    build: () {
      when(() => service.getProducts()).thenAnswer((_) async => TSuccess([product]));
      return ProductsCubit(service);
    },
    act: (cubit) => cubit.load(),
    expect: () => [isA<RLoading<List<Product>>>(), isA<RSuccess<List<Product>>>()],
  );
}
```

## Widget tests

- Wrap the widget in a `MaterialApp` with `localizationsDelegates: LangExtensions.appLocalizationDelegates` and
  `supportedLocales: LangExtensions.supportedLang` (see `app/test/presentation/utils/lang_extensions_test.dart`).
- Provide cubits with `BlocProvider.value(value: mockCubit, ...)` over a `MockCubit`, and stub `state`/`stream`.
- Register anything the widget reads from `getIt` in `setUp`, and call `GetIt.instance.reset()` in `tearDown`.
- Import `material_ui`, not `package:flutter/material.dart`.

## Running

`melos run test` (all packages, what CI runs), `cd <pkg> && fvm flutter test path/to/file_test.dart` (one file).
`melos run verify` before pushing: format, analyze with fatal infos, test.
