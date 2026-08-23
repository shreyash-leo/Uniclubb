import 'package:flutter/material.dart';

import '../../ui/app_colors.dart';
import '../../ui/design_tokens.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isLight = brightness == Brightness.light;
    final background = isLight ? AppColors.background : const Color(0xFF121214);
    final surface = isLight ? AppColors.surface : const Color(0xFF1C1C1E);
    final secondarySurface =
        isLight ? AppColors.secondaryBackground : const Color(0xFF262628);
    final textPrimary =
        isLight ? AppColors.textPrimary : const Color(0xFFF5F5F6);
    final textSecondary =
        isLight ? AppColors.textSecondary : const Color(0xFFB1B1B5);
    final muted = isLight ? AppColors.textMuted : const Color(0xFF929297);
    final outline = isLight ? AppColors.outline : const Color(0xFF343438);
    final outlineStrong =
        isLight ? AppColors.outlineStrong : const Color(0xFF46464B);

    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: brightness,
    ).copyWith(
      primary: AppColors.primary,
      onPrimary: Colors.white,
      primaryContainer:
          isLight ? AppColors.primaryLight : const Color(0xFF4C151B),
      onPrimaryContainer:
          isLight ? AppColors.primaryPressed : const Color(0xFFFFE6E8),
      secondary: textPrimary,
      onSecondary: surface,
      secondaryContainer: secondarySurface,
      onSecondaryContainer: textPrimary,
      tertiary: textSecondary,
      onTertiary: surface,
      tertiaryContainer: secondarySurface,
      onTertiaryContainer: textPrimary,
      surface: surface,
      onSurface: textPrimary,
      onSurfaceVariant: textSecondary,
      outline: outlineStrong,
      outlineVariant: outline,
      surfaceContainer: secondarySurface,
      surfaceContainerLow: background,
      surfaceContainerHighest: secondarySurface,
      error: AppColors.danger,
      onError: Colors.white,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: 'HankenGrotesk',
      scaffoldBackgroundColor: background,
      visualDensity: VisualDensity.standard,
      splashFactory: InkSparkle.splashFactory,
    );

    TextStyle style({
      required double size,
      required double height,
      required FontWeight weight,
      double letterSpacing = 0,
      Color? color,
    }) =>
        TextStyle(
          fontFamily: 'HankenGrotesk',
          fontSize: size,
          height: height / size,
          fontWeight: weight,
          letterSpacing: letterSpacing,
          color: color ?? textPrimary,
        );

    final text = base.textTheme.copyWith(
      displayLarge: style(
        size: 32,
        height: 38,
        weight: FontWeight.w700,
        letterSpacing: -.5,
      ),
      displayMedium: style(
        size: 28,
        height: 34,
        weight: FontWeight.w700,
        letterSpacing: -.4,
      ),
      displaySmall: style(
        size: 24,
        height: 30,
        weight: FontWeight.w700,
        letterSpacing: -.3,
      ),
      headlineLarge: style(
        size: 28,
        height: 34,
        weight: FontWeight.w700,
        letterSpacing: -.4,
      ),
      headlineMedium: style(
        size: 24,
        height: 30,
        weight: FontWeight.w700,
        letterSpacing: -.3,
      ),
      headlineSmall: style(
        size: 20,
        height: 26,
        weight: FontWeight.w700,
        letterSpacing: -.2,
      ),
      titleLarge: style(size: 18, height: 24, weight: FontWeight.w700),
      titleMedium: style(size: 16, height: 21, weight: FontWeight.w600),
      titleSmall: style(size: 14, height: 20, weight: FontWeight.w600),
      bodyLarge: style(size: 16, height: 22, weight: FontWeight.w400),
      bodyMedium: style(size: 14, height: 20, weight: FontWeight.w400),
      bodySmall: style(
        size: 12,
        height: 17,
        weight: FontWeight.w500,
        color: textSecondary,
      ),
      labelLarge: style(size: 14, height: 18, weight: FontWeight.w600),
      labelMedium: style(
        size: 12,
        height: 17,
        weight: FontWeight.w600,
        color: textSecondary,
      ),
      labelSmall: style(
        size: 11,
        height: 15,
        weight: FontWeight.w500,
        color: muted,
      ),
    );

    final buttonShape = RoundedRectangleBorder(
      borderRadius: AppRadii.buttonBorder,
    );
    final inputBorder = OutlineInputBorder(
      borderRadius: AppRadii.inputBorder,
      borderSide: BorderSide(color: outlineStrong),
    );

    return base.copyWith(
      textTheme: text,
      primaryTextTheme: text,
      appBarTheme: AppBarTheme(
        toolbarHeight: AppSizes.appBar,
        backgroundColor: surface,
        foregroundColor: textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.headlineMedium,
        iconTheme: IconThemeData(color: textPrimary, size: AppSizes.icon),
        actionsIconTheme:
            IconThemeData(color: textPrimary, size: AppSizes.icon),
        shape: Border(bottom: BorderSide(color: outline)),
      ),
      cardTheme: CardThemeData(
        margin: EdgeInsets.zero,
        elevation: isLight ? .5 : 0,
        shadowColor: Colors.black.withValues(alpha: .08),
        color: surface,
        surfaceTintColor: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.cardBorder,
          side: BorderSide(color: outline),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: outline,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        constraints: const BoxConstraints(minHeight: AppSizes.control),
        isDense: true,
        hintStyle: text.bodyMedium?.copyWith(color: muted),
        labelStyle: text.labelMedium?.copyWith(color: textSecondary),
        floatingLabelStyle:
            text.labelMedium?.copyWith(color: AppColors.primary),
        prefixIconColor: textSecondary,
        suffixIconColor: textSecondary,
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadii.inputBorder,
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadii.inputBorder,
          borderSide: const BorderSide(color: AppColors.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadii.inputBorder,
          borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        dividerColor: outline,
        indicatorSize: TabBarIndicatorSize.label,
        indicator: const UnderlineTabIndicator(
          borderSide: BorderSide(color: AppColors.primary, width: 2),
          borderRadius: BorderRadius.vertical(top: Radius.circular(2)),
        ),
        labelColor: AppColors.primary,
        unselectedLabelColor: textSecondary,
        overlayColor: WidgetStatePropertyAll(
          AppColors.primary.withValues(alpha: .06),
        ),
        splashFactory: NoSplash.splashFactory,
        labelStyle: text.labelMedium?.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: text.labelMedium,
        labelPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: AppSizes.bottomNavigation,
        elevation: 0,
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: Colors.transparent,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: AppSizes.icon,
            color: states.contains(WidgetState.selected)
                ? AppColors.primary
                : textSecondary,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => text.labelSmall?.copyWith(
            color: states.contains(WidgetState.selected)
                ? AppColors.primary
                : textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(
            Size(64, AppSizes.button),
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: AppSpacing.md),
          ),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return isLight ? AppColors.disabled : const Color(0xFF36363A);
            }
            if (states.contains(WidgetState.pressed)) {
              return AppColors.primaryPressed;
            }
            if (states.contains(WidgetState.hovered)) {
              return AppColors.primaryHover;
            }
            return AppColors.primary;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) =>
              states.contains(WidgetState.disabled)
                  ? AppColors.disabledText
                  : Colors.white),
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          elevation: const WidgetStatePropertyAll(0),
          shape: WidgetStatePropertyAll(buttonShape),
          textStyle: WidgetStatePropertyAll(text.labelLarge),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(64, AppSizes.button),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.disabled,
          disabledForegroundColor: AppColors.disabledText,
          elevation: 0,
          shape: buttonShape,
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, AppSizes.button),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          backgroundColor: surface,
          foregroundColor: textPrimary,
          side: BorderSide(color: outlineStrong),
          shape: buttonShape,
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(AppSizes.minimumTapTarget, 36),
          foregroundColor: AppColors.primary,
          shape: buttonShape,
          textStyle: text.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size.square(AppSizes.minimumTapTarget),
          foregroundColor: textSecondary,
          highlightColor: AppColors.primary.withValues(alpha: .08),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: secondarySurface,
        selectedColor: isLight
            ? AppColors.primaryLight
            : AppColors.primary.withValues(alpha: .2),
        disabledColor: AppColors.disabled,
        side: BorderSide.none,
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 7),
        labelPadding: EdgeInsets.zero,
        labelStyle: text.labelSmall?.copyWith(
          color: textSecondary,
          fontWeight: FontWeight.w600,
        ),
        secondaryLabelStyle: text.labelSmall?.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(44, 40)),
          visualDensity: VisualDensity.compact,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: AppRadii.inputBorder),
          ),
          side: WidgetStatePropertyAll(BorderSide(color: outline)),
          backgroundColor: WidgetStateProperty.resolveWith((states) =>
              states.contains(WidgetState.selected)
                  ? surface
                  : secondarySurface),
          foregroundColor: WidgetStateProperty.resolveWith((states) =>
              states.contains(WidgetState.selected)
                  ? AppColors.primary
                  : textSecondary),
          textStyle: WidgetStatePropertyAll(text.labelMedium),
        ),
      ),
      listTileTheme: ListTileThemeData(
        minTileHeight: 52,
        minLeadingWidth: 32,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        iconColor: textSecondary,
        textColor: textPrimary,
        titleTextStyle: text.titleSmall,
        subtitleTextStyle: text.bodySmall,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.inputBorder),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 2,
        focusElevation: 2,
        hoverElevation: 2,
        highlightElevation: 1,
        extendedPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        extendedTextStyle: text.labelLarge?.copyWith(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: AppRadii.inputBorder),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.modalBorder),
        titleTextStyle: text.headlineMedium,
        contentTextStyle: text.bodyMedium,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        modalBackgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: Colors.black.withValues(alpha: .42),
        showDragHandle: true,
        dragHandleColor: outlineStrong,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadii.modal),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: const Color(0xFF1C1C1E),
        contentTextStyle: text.bodyMedium?.copyWith(color: Colors.white),
        actionTextColor: Colors.white,
        behavior: SnackBarBehavior.floating,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.inputBorder),
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: AppColors.primary,
        textColor: Colors.white,
        textStyle: text.labelSmall?.copyWith(color: Colors.white),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
        linearTrackColor: AppColors.disabled,
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? AppColors.primary
                : textSecondary),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? AppColors.primary
                : Colors.transparent),
        checkColor: const WidgetStatePropertyAll(Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.small / 2),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? Colors.white
                : AppColors.textMuted),
        trackColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? AppColors.primary
                : AppColors.disabled),
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.primary,
        selectionHandleColor: AppColors.primary,
        selectionColor: Color(0x33D21624),
      ),
    );
  }
}
