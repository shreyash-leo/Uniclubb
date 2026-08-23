import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniclub/core/theme/app_theme.dart';
import 'package:uniclub/ui/app_colors.dart';

void main() {
  test('theme uses the approved single-accent palette', () {
    final theme = AppTheme.light;

    expect(theme.colorScheme.primary, AppColors.primary);
    expect(theme.colorScheme.primaryContainer, AppColors.primaryLight);
    expect(theme.colorScheme.onSurface, AppColors.textPrimary);
    expect(theme.colorScheme.onSurfaceVariant, AppColors.textSecondary);
  });

  test('tabs use the compact red underline system', () {
    final tabs = AppTheme.light.tabBarTheme;

    expect(tabs.indicator, isA<UnderlineTabIndicator>());
    final decoration = tabs.indicator! as UnderlineTabIndicator;
    expect(decoration.borderSide.color, AppColors.primary);
    expect(decoration.borderSide.width, 2);
    expect(tabs.labelColor, AppColors.primary);
    expect(tabs.splashFactory, NoSplash.splashFactory);
  });

  test('buttons and navigation keep stable target sizes', () {
    final theme = AppTheme.light;
    final button = theme.filledButtonTheme.style;

    expect(button?.minimumSize?.resolve({}), const Size(64, 44));
    expect(theme.navigationBarTheme.height, 64);
    expect(theme.navigationBarTheme.indicatorColor, Colors.transparent);
    expect(
      theme.navigationBarTheme.labelBehavior,
      NavigationDestinationLabelBehavior.alwaysShow,
    );
  });

  test('theme uses the bundled Hanken Grotesk family', () {
    expect(AppTheme.light.textTheme.bodyMedium?.fontFamily, 'HankenGrotesk');
    expect(AppTheme.light.cardTheme.shape, isA<RoundedRectangleBorder>());
  });
}
