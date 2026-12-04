import 'package:project_init/project_init.dart';
import 'package:test/test.dart';

void main() {
  final validator = IdentityValidator(reservedPackageNames: {'common', 'dio'});

  group('displayName', () {
    test('accepts names with spaces, accents and punctuation', () {
      for (final name in ['My App', 'Café Délice', "Joe's App", 'A & B']) {
        expect(validator.displayName(name), isNull, reason: name);
      }
    });

    test('rejects values that would break a platform file', () {
      for (final name in [
        '',
        '  ',
        ' leading',
        'trailing ',
        'a\nb',
        r'Pay$',
        'a//b',
        r'a\b',
        '@string/app',
        '?attr',
        'My {App}',
        'a}b',
      ]) {
        expect(validator.displayName(name), isNotNull, reason: name);
      }
    });
  });

  group('board', () {
    test('accepts http(s) board URLs', () {
      for (final url in [
        'https://company.atlassian.net/jira/software/projects/ABC/boards/1',
        'https://linear.app/company/team/ABC/active',
        'https://github.com/orgs/company/projects/3',
        'http://jira.internal/board?id=1',
      ]) {
        expect(validator.board(url), isNull, reason: url);
      }
    });

    test('rejects values that are not a plain http(s) URL', () {
      for (final url in [
        '',
        'not a url',
        'ftp://example.com/board',
        'company.atlassian.net/board',
        'https://',
        'https://example.com/a b',
        'https://example.com/<board>',
      ]) {
        expect(validator.board(url), isNotNull, reason: url);
      }
    });
  });

  group('packageName', () {
    test('accepts valid Dart package names', () {
      for (final name in ['my_app', 'app2', 'a']) {
        expect(validator.packageName(name), isNull, reason: name);
      }
    });

    test('rejects invalid, reserved and taken names', () {
      for (final name in [
        '',
        'My_App',
        '2app',
        '_app',
        'my-app',
        'class',
        'common',
        'dio',
      ]) {
        expect(validator.packageName(name), isNotNull, reason: name);
      }
    });
  });

  group('androidApplicationId', () {
    test('accepts valid IDs', () {
      for (final id in ['com.company.app', 'io.rootstrap.my_app', 'a.b']) {
        expect(validator.androidApplicationId(id), isNull, reason: id);
      }
    });

    test('rejects invalid IDs', () {
      for (final id in [
        '',
        'app',
        'com..app',
        'com.company.my-app',
        'com.1company.app',
        'com.company.new',
        '.com.app',
      ]) {
        expect(validator.androidApplicationId(id), isNotNull, reason: id);
      }
    });
  });

  group('iosBundleId', () {
    test('accepts valid identifiers, including hyphens', () {
      for (final id in [
        'com.company.app',
        'com.company.my-app',
        'io.rs.App1',
      ]) {
        expect(validator.iosBundleId(id), isNull, reason: id);
      }
    });

    test('rejects invalid identifiers', () {
      for (final id in [
        '',
        'app',
        'com..app',
        'com.company.my_app',
        'com.company.my app',
      ]) {
        expect(validator.iosBundleId(id), isNotNull, reason: id);
      }
    });
  });
}
