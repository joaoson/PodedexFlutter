import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/pokemon.dart';
import '../models/pokemon_details.dart';

class PokemonService {
  static const String baseUrl = 'https://pokeapi.co/api/v2';
  
  /// Busca uma lista de Pokémon com paginação
  static Future<PokemonListResponse> fetchPokemonList(String url) async {
    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final results = data['results'] as List;
        
        final pokemonList = results.map((json) => Pokemon.fromJson(json)).toList();
        final nextUrl = data['next'] as String?;
        
        return PokemonListResponse(
          pokemonList: pokemonList,
          nextUrl: nextUrl,
          success: true,
        );
      } else {
        return PokemonListResponse(
          pokemonList: [],
          nextUrl: null,
          success: false,
          errorMessage: 'Erro HTTP: ${response.statusCode}',
        );
      }
    } catch (e) {
      return PokemonListResponse(
        pokemonList: [],
        nextUrl: null,
        success: false,
        errorMessage: 'Erro ao carregar Pokémon: $e',
      );
    }
  }

  /// Busca detalhes de um Pokémon específico
  static Future<PokemonDetailsResponse> fetchPokemonDetails(String url) async {
    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final pokemonDetails = PokemonDetails.fromJson(data);
        
        return PokemonDetailsResponse(
          pokemonDetails: pokemonDetails,
          success: true,
        );
      } else {
        return PokemonDetailsResponse(
          pokemonDetails: null,
          success: false,
          errorMessage: 'Erro HTTP: ${response.statusCode}',
        );
      }
    } catch (e) {
      return PokemonDetailsResponse(
        pokemonDetails: null,
        success: false,
        errorMessage: 'Erro ao carregar detalhes: $e',
      );
    }
  }

  /// Busca um Pokémon pelo nome ou ID
  static Future<PokemonDetailsResponse> searchPokemon(String query) async {
    try {
      final url = '$baseUrl/pokemon/${query.toLowerCase()}';
      return await fetchPokemonDetails(url);
    } catch (e) {
      return PokemonDetailsResponse(
        pokemonDetails: null,
        success: false,
        errorMessage: 'Pokémon não encontrado: $e',
      );
    }
  }

  /// Busca múltiplos Pokémon por uma lista de nomes
  static Future<List<Pokemon>> searchMultiplePokemon(List<String> names) async {
    final List<Pokemon> results = [];
    
    for (final name in names) {
      try {
        final response = await searchPokemon(name);
        if (response.success && response.pokemonDetails != null) {
          final pokemonDetails = response.pokemonDetails!;
          final pokemon = Pokemon(
            name: pokemonDetails.name,
            url: '$baseUrl/pokemon/${pokemonDetails.id}/',
            id: pokemonDetails.id,
            imageUrl: pokemonDetails.imageUrl,
          );
          results.add(pokemon);
        }
      } catch (e) {
        // Continue with other names if one fails
        continue;
      }
    }
    
    return results;
  }
}

/// Classe para resposta da lista de Pokémon
class PokemonListResponse {
  final List<Pokemon> pokemonList;
  final String? nextUrl;
  final bool success;
  final String? errorMessage;

  PokemonListResponse({
    required this.pokemonList,
    required this.nextUrl,
    required this.success,
    this.errorMessage,
  });
}

/// Classe para resposta dos detalhes do Pokémon
class PokemonDetailsResponse {
  final PokemonDetails? pokemonDetails;
  final bool success;
  final String? errorMessage;

  PokemonDetailsResponse({
    required this.pokemonDetails,
    required this.success,
    this.errorMessage,
  });
}