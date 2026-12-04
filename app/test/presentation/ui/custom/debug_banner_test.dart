import 'package:app/presentation/ui/custom/debug_banner.dart';
import 'package:app/presentation/utils/lang_extensions.dart';
import 'package:domain/bloc/app/app_cubit.dart';
import 'package:domain/models/app_lang.dart';
import 'package:domain/models/theme_type.dart';
import 'package:domain/repositories/common_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _MockCommonRepository extends Mock implements CommonRepository {}

const _statusBarHeight = 44.0;

void main() {
  late _MockCommonRepository repository;

  setUp(() {
    repository = _MockCommonRepository();
    when(() => repository.getAppLang()).thenReturn(AppLang.en);
    when(() => repository.getTheme()).thenReturn(ThemeType.light);
  });

  Future<void> pumpBanner(WidgetTester tester, Widget child) {
    return tester.pumpWidget(
      BlocProvider(
        create: (_) => AppCubit(repository),
        child: MaterialApp(
          localizationsDelegates: LangExtensions.appLocalizationDelegates,
          supportedLocales: LangExtensions.supportedLang,
          // Simulate a device with a status bar.
          builder: (context, app) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              padding: const EdgeInsets.only(top: _statusBarHeight),
              viewPadding: const EdgeInsets.only(top: _statusBarHeight),
            ),
            child: app!,
          ),
          home: DebugBanner(child: child),
        ),
      ),
    );
  }

  testWidgets('keeps its controls below the status bar', (tester) async {
    await pumpBanner(tester, const SizedBox.expand());
    await tester.pumpAndSettle();

    final label = tester.getTopLeft(find.text('DEV'));
    expect(label.dy, greaterThanOrEqualTo(_statusBarHeight));
  });

  testWidgets('does not pass the top inset on to the page', (tester) async {
    late EdgeInsets pagePadding;
    await pumpBanner(
      tester,
      Builder(
        builder: (context) {
          pagePadding = MediaQuery.paddingOf(context);
          return const SizedBox.expand();
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(pagePadding.top, 0);
  });
}
