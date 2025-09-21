import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'constants.dart';

extension StringExtensions on String {
  /// Capitaliza a primeira letra da string
  String capitalize() {
    if (isEmpty) return this;
    return this[0].toUpperCase() + substring(1);
  }

  /// Capitaliza a primeira letra de cada palavra
  String capitalizeWords() {
    if (isEmpty) return this;
    return split(' ').map((word) => word.capitalize()).join(' ');
  }

  /// Retorna a cor correspondente ao tipo do Pokémon
  Color getPokemonTypeColor() {
    return AppColors.pokemonTypes[toLowerCase()] ?? AppColors.pokemonTypes['normal']!;
  }

  /// Verifica se a string é um número
  bool get isNumeric {
    return double.tryParse(this) != null;
  }

  /// Formata o ID do Pokémon com zeros à esquerda
  String formatPokemonId() {
    if (isNumeric) {
      return '#${int.parse(this).toString().padLeft(3, '0')}';
    }
    return this;
  }
}

extension IntExtensions on int {
  /// Formata o ID do Pokémon com zeros à esquerda
  String formatPokemonId() {
    return '#${toString().padLeft(3, '0')}';
  }

  /// Converte decímetros para metros (altura)
  String toHeightString() {
    final meters = this / 10;
    return '${meters.toStringAsFixed(1)} m';
  }

  /// Converte hectogramas para quilogramas (peso)
  String toWeightString() {
    final kg = this / 10;
    return '${kg.toStringAsFixed(1)} kg';
  }
}

extension ColorExtensions on Color {
  /// Retorna uma versão mais clara da cor
  Color lighten([double amount = 0.1]) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(this);
    final hslLight = hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0));
    return hslLight.toColor();
  }

  /// Retorna uma versão mais escura da cor
  Color darken([double amount = 0.1]) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(this);
    final hslDark = hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0));
    return hslDark.toColor();
  }

  /// Verifica se a cor é escura
  bool get isDark {
    final luminance = computeLuminance();
    return luminance < 0.5;
  }

  /// Retorna branco ou preto dependendo da luminosidade da cor
  Color get contrastColor {
    return isDark ? Colors.white : Colors.black;
  }
}

extension ListExtensions<T> on List<T> {
  /// Verifica se a lista não está vazia
  bool get isNotEmpty => !isEmpty;

  /// Retorna o primeiro elemento ou null se a lista estiver vazia
  T? get firstOrNull => isEmpty ? null : first;

  /// Retorna o último elemento ou null se a lista estiver vazia
  T? get lastOrNull => isEmpty ? null : last;
}

extension ContextExtensions on BuildContext {
  /// Acesso rápido ao MediaQuery
  MediaQueryData get mediaQuery => MediaQuery.of(this);
  
  /// Acesso rápido às dimensões da tela
  Size get screenSize => mediaQuery.size;
  double get screenWidth => screenSize.width;
  double get screenHeight => screenSize.height;
  
  /// Breakpoints responsivos
  bool get isMobile => screenWidth < AppDimensions.mobileBreakpoint;
  bool get isTablet => screenWidth >= AppDimensions.mobileBreakpoint && 
                      screenWidth < AppDimensions.desktopBreakpoint;
  bool get isDesktop => screenWidth >= AppDimensions.desktopBreakpoint;
  bool get isLargeDesktop => screenWidth >= AppDimensions.largeDesktopBreakpoint;
  
  /// Orientação
  bool get isLandscape => mediaQuery.orientation == Orientation.landscape;
  bool get isPortrait => mediaQuery.orientation == Orientation.portrait;
  
  /// Platform helpers
  bool get isWeb => kIsWeb;
  bool get isDesktopPlatform => defaultTargetPlatform == TargetPlatform.macOS ||
                               defaultTargetPlatform == TargetPlatform.windows ||
                               defaultTargetPlatform == TargetPlatform.linux;
  
  /// Responsive grid columns
  int get responsiveGridColumns {
    if (isDesktopPlatform || isWeb) {
      if (screenWidth > 1400) return 6;
      if (screenWidth > 1000) return 5;
      if (screenWidth > 700) return 4;
      return 3;
    } else {
      if (isLandscape) {
        return screenWidth > 800 ? 4 : 3;
      } else {
        return screenWidth > 500 ? 3 : 2;
      }
    }
  }
  
  /// Acesso rápido ao tema
  ThemeData get theme => Theme.of(this);
  TextTheme get textTheme => theme.textTheme;
  ColorScheme get colorScheme => theme.colorScheme;
  
  /// Navegação simplificada
  NavigatorState get navigator => Navigator.of(this);
  
  void pushNamed(String routeName, {Object? arguments}) {
    navigator.pushNamed(routeName, arguments: arguments);
  }
  
  void pop([Object? result]) {
    navigator.pop(result);
  }
  
  /// Mostra SnackBar
  void showSnackBar(String message, {Color? backgroundColor, Duration? duration}) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
        duration: duration ?? const Duration(seconds: 3),
      ),
    );
  }
  
  /// Mostra SnackBar de erro
  void showErrorSnackBar(String message) {
    showSnackBar(message, backgroundColor: AppColors.error);
  }
  
  /// Mostra SnackBar de sucesso
  void showSuccessSnackBar(String message) {
    showSnackBar(message, backgroundColor: AppColors.success);
  }
}