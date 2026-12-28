import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskwarrior/app/utils/themes/theme_extension.dart';

void main() {
  const theme = TaskwarriorColorTheme(
    dialogBackgroundColor: Colors.white,
    primaryBackgroundColor: Colors.blue,
    secondaryBackgroundColor: Colors.teal,
    primaryTextColor: Colors.black,
    secondaryTextColor: Colors.indigo,
    primaryDisabledTextColor: Colors.brown,
    dividerColor: Colors.amber,
    purpleShade: Colors.purple,
    greyShade: Colors.grey,
    dimCol: Colors.black54,
    icons: Icons.add,
  );

  group('TaskwarriorColorTheme.copyWith', () {
    test('keeps all values when no overrides are supplied', () {
      final copy = theme.copyWith() as TaskwarriorColorTheme;

      expect(copy.dialogBackgroundColor, theme.dialogBackgroundColor);
      expect(copy.primaryBackgroundColor, theme.primaryBackgroundColor);
      expect(copy.secondaryBackgroundColor, theme.secondaryBackgroundColor);
      expect(copy.primaryTextColor, theme.primaryTextColor);
      expect(copy.secondaryTextColor, theme.secondaryTextColor);
      expect(copy.primaryDisabledTextColor, theme.primaryDisabledTextColor);
      expect(copy.dividerColor, theme.dividerColor);
      expect(copy.purpleShade, theme.purpleShade);
      expect(copy.greyShade, theme.greyShade);
      expect(copy.dimCol, theme.dimCol);
      expect(copy.icons, theme.icons);
    });

    test('changes one color without losing the other values', () {
      final copy =
          theme.copyWith(primaryTextColor: Colors.red) as TaskwarriorColorTheme;

      expect(copy.primaryTextColor, Colors.red);
      expect(copy.secondaryTextColor, theme.secondaryTextColor);
      expect(copy.icons, theme.icons);
    });

    test('overrides the purple shade and icon together', () {
      final copy = theme.copyWith(
        purpleShade: Colors.deepPurple,
        icons: Icons.remove,
      ) as TaskwarriorColorTheme;

      expect(copy.purpleShade, Colors.deepPurple);
      expect(copy.icons, Icons.remove);
      expect(copy.greyShade, theme.greyShade);
    });
  });
}
