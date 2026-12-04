import 'package:app/presentation/resources/locale/generated/l10n.dart';
import 'package:app/presentation/utils/lang_extensions.dart';
import 'package:domain/models/app_lang.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Pumps a [MaterialApp] configured like the app (same delegates and locales)
/// and returns the [BuildContext] of a widget inside it.
Future<BuildContext> _pumpLocalized(WidgetTester tester, Locale locale) async {
  late BuildContext captured;
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      supportedLocales: LangExtensions.supportedLang,
      localizationsDelegates: LangExtensions.appLocalizationDelegates,
      home: Builder(
        builder: (context) {
          captured = context;
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  await tester.pumpAndSettle();
  return captured;
}

void main() {
  group('appLocalizationDelegates', () {
    testWidgets('resolve the English strings', (tester) async {
      final context = await _pumpLocalized(tester, AppLang.en.locale);

      expect(S.of(context).ctaLogin, 'Login');
      expect(S.of(context).onboardingPageIndicator(1, 3), 'Page 1 of 3');
      expect(MaterialLocalizations.of(context).okButtonLabel, 'OK');
    });

    testWidgets('resolve the Spanish strings', (tester) async {
      final context = await _pumpLocalized(tester, AppLang.es.locale);

      expect(S.of(context).ctaLogin, 'Iniciar sesión');
      expect(S.of(context).onboardingPageIndicator(2, 3), 'Página 2 de 3');
      expect(MaterialLocalizations.of(context).okButtonLabel, 'ACEPTAR');
    });
  });

  test('every supported language has a locale in supportedLang', () {
    for (final lang in AppLang.values) {
      expect(LangExtensions.supportedLang, contains(lang.locale));
    }
  });
}
