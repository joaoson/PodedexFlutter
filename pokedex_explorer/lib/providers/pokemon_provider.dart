import 'package:flutter/material.dart';
import '../models/pokemon.dart';
import '../models/pokemon_details.dart';
import '../services/pokemon_service.dart';
import '../utils/constants.dart';

class PokemonProvider with ChangeNotifier {
  List<Pokemon> _pokemonList = [];
  List<Pokemon> _searchResults = [];
  List<Pokemon> _favorites = [];
  bool _isLoading = false;
  bool _isSearching = false;
  bool _hasError = false;
  String _errorMessage = '';
  String _nextUrl = ApiConstants.initialUrl;
  String _searchQuery = '';

  // Getters
  List<Pokemon> get pokemonList => _pokemonList;
  List<Pokemon> get favorites => _favorites;
  bool get isLoading => _isLoading;
  bool get isSearching => _isSearching;
  bool get hasError => _hasError;
  String get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  bool get hasMorePokemon => _nextUrl.isNotEmpty;

  // Lista filtrada baseada na busca (agora com busca na API)
  List<Pokemon> get filteredPokemonList {
    if (_searchQuery.isEmpty) {
      return _pokemonList;
    }
    
    // Se há resultados de busca da API, retorna eles junto com os locais
    if (_searchResults.isNotEmpty) {
      final localResults = _pokemonList
          .where((pokemon) =>
              pokemon.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              pokemon.id.toString() == _searchQuery)
          .toList();
      
      // Combina resultados locais e da API, removendo duplicatas
      final combinedResults = <Pokemon>[];
      final seenIds = <int>{};
      
      for (final pokemon in [...localResults, ..._searchResults]) {
        if (!seenIds.contains(pokemon.id)) {
          seenIds.add(pokemon.id);
          combinedResults.add(pokemon);
        }
      }
      
      return combinedResults;
    }
    
    // Busca apenas local
    return _pokemonList
        .where((pokemon) =>
            pokemon.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            pokemon.id.toString() == _searchQuery)
        .toList();
  }

  /// Carrega a lista inicial de Pokémon
  Future<void> fetchInitialPokemon() async {
    if (_pokemonList.isNotEmpty) return;
    
    await fetchPokemon();
  }

  /// Carrega mais Pokémon (paginação)
  Future<void> fetchPokemon() async {
    if (_isLoading || _nextUrl.isEmpty) return;

    _setLoading(true);
    _clearError();

    final response = await PokemonService.fetchPokemonList(_nextUrl);
    
    if (response.success) {
      _pokemonList.addAll(response.pokemonList);
      _nextUrl = response.nextUrl ?? '';
    } else {
      _setError(response.errorMessage ?? 'Erro desconhecido');
    }

    _setLoading(false);
  }

  /// Busca detalhes de um Pokémon específico
  Future<PokemonDetails?> fetchPokemonDetails(String url) async {
  final response = await PokemonService.fetchPokemonDetails(url);
  
  if (response.success) {
    return response.pokemonDetails;
  } else {
    // Lança exceção em vez de definir erro no provider
    throw Exception(response.errorMessage ?? 'Erro ao carregar detalhes');
  }
}

  /// Atualiza a query de busca e executa busca na API se necessário
  Future<void> updateSearchQuery(String query) async {
    _searchQuery = query;
    _searchResults.clear();
    
    if (query.isEmpty) {
      notifyListeners();
      return;
    }

    // Primeiro verifica se há resultados locais
    final localResults = _pokemonList
        .where((pokemon) =>
            pokemon.name.toLowerCase().contains(query.toLowerCase()) ||
            pokemon.id.toString() == query)
        .toList();

    // Se não há resultados locais e a busca tem pelo menos 3 caracteres, busca na API
    if (localResults.isEmpty && query.length >= 3) {
      await _searchPokemonInAPI(query);
    }
    
    notifyListeners();
  }

  /// Busca um Pokémon específico na API
  Future<void> _searchPokemonInAPI(String query) async {
    _setSearching(true);
    
    try {
      // Lista expandida de Pokémon (primeiras 3 gerações) para busca parcial
      final List<String> pokemonNames = [
        'bulbasaur', 'ivysaur', 'venusaur', 'charmander', 'charmeleon', 'charizard',
        'squirtle', 'wartortle', 'blastoise', 'caterpie', 'metapod', 'butterfree',
        'weedle', 'kakuna', 'beedrill', 'pidgey', 'pidgeotto', 'pidgeot', 'rattata',
        'raticate', 'spearow', 'fearow', 'ekans', 'arbok', 'pikachu', 'raichu',
        'sandshrew', 'sandslash', 'nidoran-f', 'nidorina', 'nidoqueen', 'nidoran-m',
        'nidorino', 'nidoking', 'clefairy', 'clefable', 'vulpix', 'ninetales',
        'jigglypuff', 'wigglytuff', 'zubat', 'golbat', 'oddish', 'gloom', 'vileplume',
        'paras', 'parasect', 'venonat', 'venomoth', 'diglett', 'dugtrio', 'meowth',
        'persian', 'psyduck', 'golduck', 'mankey', 'primeape', 'growlithe', 'arcanine',
        'poliwag', 'poliwhirl', 'poliwrath', 'abra', 'kadabra', 'alakazam', 'machop',
        'machoke', 'machamp', 'bellsprout', 'weepinbell', 'victreebel', 'tentacool',
        'tentacruel', 'geodude', 'graveler', 'golem', 'ponyta', 'rapidash', 'slowpoke',
        'slowbro', 'magnemite', 'magneton', 'farfetchd', 'doduo', 'dodrio', 'seel',
        'dewgong', 'grimer', 'muk', 'shellder', 'cloyster', 'gastly', 'haunter',
        'gengar', 'onix', 'drowzee', 'hypno', 'krabby', 'kingler', 'voltorb',
        'electrode', 'exeggcute', 'exeggutor', 'cubone', 'marowak', 'hitmonlee',
        'hitmonchan', 'lickitung', 'koffing', 'weezing', 'rhyhorn', 'rhydon',
        'chansey', 'tangela', 'kangaskhan', 'horsea', 'seadra', 'goldeen', 'seaking',
        'staryu', 'starmie', 'mr-mime', 'scyther', 'jynx', 'electabuzz', 'magmar',
        'pinsir', 'tauros', 'magikarp', 'gyarados', 'lapras', 'ditto', 'eevee',
        'vaporeon', 'jolteon', 'flareon', 'porygon', 'omanyte', 'omastar', 'kabuto',
        'kabutops', 'aerodactyl', 'snorlax', 'articuno', 'zapdos', 'moltres',
        'dratini', 'dragonair', 'dragonite', 'mewtwo', 'mew'
      ];
      
      // Encontra Pokémon que contém a busca (partial matching)
      final matchingNames = pokemonNames
          .where((name) => name.toLowerCase().contains(query.toLowerCase()))
          .take(8) // Aumentado para mostrar mais resultados
          .toList();
      
      if (matchingNames.isNotEmpty) {
        // Usa o novo método para buscar múltiplos Pokémon
        final foundPokemon = await PokemonService.searchMultiplePokemon(matchingNames);
        _searchResults.addAll(foundPokemon);
      }
      
      // Se não encontrou nada na lista, tenta busca exata
      if (_searchResults.isEmpty) {
        final response = await PokemonService.searchPokemon(query);
        
        if (response.success && response.pokemonDetails != null) {
          final pokemonDetails = response.pokemonDetails!;
          final pokemon = Pokemon(
            name: pokemonDetails.name,
            url: '${PokemonService.baseUrl}/pokemon/${pokemonDetails.id}/',
            id: pokemonDetails.id,
            imageUrl: pokemonDetails.imageUrl,
          );
          
          _searchResults.add(pokemon);
        }
      }
    } catch (e) {
      // Se der erro na busca da API, não mostra erro para não atrapalhar a UX
      print('Erro na busca da API: $e');
    }
    
    _setSearching(false);
  }

  /// Limpa a busca
  void clearSearch() {
    _searchQuery = '';
    _searchResults.clear();
    notifyListeners();
  }

  /// Adiciona ou remove um Pokémon dos favoritos
  void toggleFavorite(Pokemon pokemon) {
    if (isFavorite(pokemon)) {
      _favorites.removeWhere((fav) => fav.id == pokemon.id);
    } else {
      _favorites.add(pokemon);
    }
    notifyListeners();
  }

  /// Verifica se um Pokémon está nos favoritos
  bool isFavorite(Pokemon pokemon) {
    return _favorites.any((fav) => fav.id == pokemon.id);
  }

  /// Recarrega toda a lista (pull to refresh)
  Future<void> refreshPokemonList() async {
    _pokemonList.clear();
    _searchResults.clear();
    _nextUrl = ApiConstants.initialUrl;
    _clearError();
    await fetchPokemon();
  }

  /// Remove um Pokémon dos favoritos
  void removeFavorite(Pokemon pokemon) {
    _favorites.removeWhere((fav) => fav.id == pokemon.id);
    notifyListeners();
  }

  /// Limpa todos os favoritos
  void clearFavorites() {
    _favorites.clear();
    notifyListeners();
  }

  // Métodos privados para gerenciar estado
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setSearching(bool searching) {
    _isSearching = searching;
    notifyListeners();
  }

  void _setError(String message) {
    _hasError = true;
    _errorMessage = message;
    notifyListeners();
  }

  void _clearError() {
    _hasError = false;
    _errorMessage = '';
    notifyListeners();
  }

  // Limpa todos os dados (útil para logout ou reset)
  void clearAllData() {
    _pokemonList.clear();
    _searchResults.clear();
    _favorites.clear();
    _nextUrl = ApiConstants.initialUrl;
    _searchQuery = '';
    _clearError();
    notifyListeners();
  }
}