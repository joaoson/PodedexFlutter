import 'package:flutter/material.dart';

class ApiConstants {
  static const String baseUrl = 'https://pokeapi.co/api/v2';
  static const String initialUrl = '$baseUrl/pokemon?limit=20';
  static const String pokemonImageUrl = 'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/';
}

class AppColors {
  static const Color primary = Colors.red;
  static const Color secondary = Color(0xFF1976D2);
  static const Color background = Color(0xFFF5F5F5);
  static const Color surface = Colors.white;
  static const Color error = Color(0xFFD32F2F);
  static const Color success = Color(0xFF388E3C);
  
  // Cores dos tipos de Pokémon
  static const Map<String, Color> pokemonTypes = {
    'normal': Color(0xFFA8A878),
    'fighting': Color(0xFFC03028),
    'flying': Color(0xFFA890F0),
    'poison': Color(0xFFA040A0),
    'ground': Color(0xFFE0C068),
    'rock': Color(0xFFB8A038),
    'bug': Color(0xFFA8B820),
    'ghost': Color(0xFF705898),
    'steel': Color(0xFFB8B8D0),
    'fire': Color(0xFFF08030),
    'water': Color(0xFF6890F0),
    'grass': Color(0xFF78C850),
    'electric': Color(0xFFF8D030),
    'psychic': Color(0xFFF85888),
    'ice': Color(0xFF98D8D8),
    'dragon': Color(0xFF7038F8),
    'dark': Color(0xFF705848),
    'fairy': Color(0xFFEE99AC),
    'unknown': Color(0xFF68A090),
    'shadow': Color(0xFF604E82),
  };
}

class AppStrings {
  static const String appName = 'Pokédex Explorer';
  static const String pokemonListTitle = 'Pokédex';
  static const String favoritesTitle = 'Favoritos';
  static const String searchHint = 'Buscar Pokémon...';
  static const String loadMore = 'Carregar Mais';
  static const String noFavorites = 'Nenhum Pokémon favorito ainda';
  static const String noResults = 'Nenhum resultado encontrado';
  static const String errorLoading = 'Erro ao carregar dados';
  static const String tryAgain = 'Tentar novamente';
  static const String height = 'Altura';
  static const String weight = 'Peso';
  static const String type = 'Tipo';
  static const String abilities = 'Habilidades';
  static const String baseExperience = 'Experiência Base';
  static const String stats = 'Estatísticas';
  static const String addToFavorites = 'Adicionar aos Favoritos';
  static const String removeFromFavorites = 'Remover dos Favoritos';
}

class AppDimensions {
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  
  static const double borderRadiusSmall = 8.0;
  static const double borderRadiusMedium = 12.0;
  static const double borderRadiusLarge = 16.0;
  
  static const double pokemonCardHeight = 200.0;
  static const double pokemonImageSize = 120.0;
  static const double pokemonDetailImageSize = 200.0;
  
  // Responsive grid settings - now dynamic, these are fallbacks
  static const int gridCrossAxisCount = 2; // Mobile portrait fallback
  static const double gridChildAspectRatio = 0.8; // Fallback ratio
  
  // Responsive breakpoints
  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 900;
  static const double desktopBreakpoint = 1200;
  static const double largeDesktopBreakpoint = 1400;
}

class AppTextStyles {
  static const TextStyle headline1 = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: Colors.black87,
  );
  
  static const TextStyle headline2 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: Colors.black87,
  );
  
  static const TextStyle subtitle1 = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: Colors.black87,
  );
  
  static const TextStyle body1 = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    color: Colors.black87,
  );
  
  static const TextStyle caption = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: Colors.black54,
  );
  
  static const TextStyle pokemonName = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: Colors.white,
  );
  
  static const TextStyle pokemonId = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: Colors.white70,
  );
}

class AppAnimations {
  static const Duration shortDuration = Duration(milliseconds: 200);
  static const Duration mediumDuration = Duration(milliseconds: 300);
  static const Duration longDuration = Duration(milliseconds: 500);
  
  static const Curve defaultCurve = Curves.easeInOut;
}