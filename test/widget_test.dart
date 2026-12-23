import 'package:flutter_test/flutter_test.dart';
import 'package:kids_app/core/l10n.dart';
import 'package:kids_app/data/models.dart';

void main() {
  test('strings exist in both languages', () {
    const ar = L10n(true);
    const en = L10n(false);
    expect(ar.t('appName'), 'رحلة');
    expect(en.t('appName'), 'Rihla');
    expect(ar.dir.name, 'rtl');
    expect(en.dir.name, 'ltr');
  });

  test('children round-trip through storage maps', () {
    final child = Child(
      id: 'c1',
      name: 'Sara',
      ageYears: 5,
      avatarKind: 'picture',
      avatarValue: 'cat',
      colorIndex: 2,
      createdAt: DateTime.utc(2026, 12, 23),
    );
    final back = Child.fromMap(child.id, child.toMap());
    expect(back.name, 'Sara');
    expect(back.assetPath, 'assets/avatars/cat.png');
    expect(Child.defaultKindFor(5), 'picture');
    expect(Child.defaultKindFor(9), 'number');
  });
}
