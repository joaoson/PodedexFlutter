import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/pokemon.dart';
import '../models/pokemon_details.dart';

class PokemonService {
  static const String baseUrl = 'https://pokeapi.co/api/v2';
  static const Duration timeoutDuration = Duration(seconds: 10);
  static const Duration loadingDelay = Duration(seconds: 4); // Added delay for loading indicator
  
  /// Busca uma lista de Pokémon com paginação
  static Future<PokemonListResponse> fetchPokemonList(String url) async {
    try {
      // Add delay to show loading indicator
      await Future.delayed(loadingDelay);
      
      final response = await http.get(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
      ).timeout(timeoutDuration);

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
          errorMessage: _getHttpErrorMessage(response.statusCode),
        );
      }
    } catch (e) {
      return PokemonListResponse(
        pokemonList: [],
        nextUrl: null,
        success: false,
        errorMessage: _getNetworkErrorMessage(e),
      );
    }
  }

  /// Busca detalhes de um Pokémon específico
  static Future<PokemonDetailsResponse> fetchPokemonDetails(String url) async {
    try {
      // Add delay to show loading indicator
      await Future.delayed(loadingDelay);
      
      final response = await http.get(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
      ).timeout(timeoutDuration);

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
          errorMessage: _getHttpErrorMessage(response.statusCode),
        );
      }
    } catch (e) {
      return PokemonDetailsResponse(
        pokemonDetails: null,
        success: false,
        errorMessage: _getNetworkErrorMessage(e),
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
        errorMessage: 'Pokémon "$query" não foi encontrado',
      );
    }
  }

  /// Busca múltiplos Pokémon por uma lista de nomes
  static Future<List<Pokemon>> searchMultiplePokemon(List<String> names) async {
    final List<Pokemon> results = [];
    
    // Add delay for the first request to show loading indicator
    bool isFirst = true;
    
    for (final name in names) {
      try {
        if (isFirst) {
          await Future.delayed(loadingDelay);
          isFirst = false;
        }
        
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

  /// Converte erros técnicos de rede em mensagens amigáveis
  static String _getNetworkErrorMessage(dynamic error) {
    final errorString = error.toString().toLowerCase();
    
    // Erro de conexão/internet
    if (errorString.contains('socketexception') || 
        errorString.contains('failed host lookup') ||
        errorString.contains('network is unreachable')) {
      return 'Sem conexão com a internet. Verifique sua conexão e tente novamente.';
    }
    
    // Timeout
    if (errorString.contains('timeout') || 
        errorString.contains('timedout') ||
        errorString.contains('timeoutexception')) {
      return 'A conexão está muito lenta. Tente novamente em alguns instantes.';
    }
    
    // Erro de certificado SSL/TLS
    if (errorString.contains('certificate') || 
        errorString.contains('handshake') ||
        errorString.contains('tls')) {
      return 'Erro de segurança na conexão. Verifique a data e hora do dispositivo.';
    }
    
    // Erro de formato de dados
    if (errorString.contains('formatexception') || 
        errorString.contains('json') ||
        errorString.contains('unexpected')) {
      return 'Os dados recebidos estão em formato incorreto. Tente novamente.';
    }
    
    // Cliente cancelou a requisição
    if (errorString.contains('clientexception')) {
      return 'Erro de conexão. Verifique sua internet e tente novamente.';
    }
    
    // Erro genérico
    return 'Erro de conexão. Verifique sua internet e tente novamente.';
  }

  /// Converte códigos de status HTTP em mensagens amigáveis
  static String _getHttpErrorMessage(int statusCode) {
    switch (statusCode) {
      case 400:
        return 'Solicitação inválida. Tente novamente.';
      case 401:
        return 'Acesso não autorizado ao servidor.';
      case 403:
        return 'Acesso negado pelo servidor.';
      case 404:
        return 'Pokémon não encontrado.';
      case 408:
        return 'Tempo limite da solicitação esgotado. Tente novamente.';
      case 429:
        return 'Muitas solicitações. Aguarde um momento e tente novamente.';
      case 500:
        return 'Erro interno do servidor. Tente novamente em alguns minutos.';
      case 502:
        return 'Servidor temporariamente indisponível. Tente novamente.';
      case 503:
        return 'Serviço em manutenção. Tente novamente mais tarde.';
      case 504:
        return 'Tempo limite do servidor esgotado. Tente novamente.';
      default:
        return 'Erro do servidor (código $statusCode). Tente novamente.';
    }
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