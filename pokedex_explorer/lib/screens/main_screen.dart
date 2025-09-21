import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pokemon_provider.dart';
import '../providers/audio_provider.dart';
import '../utils/constants.dart';
import '../widgets/pokemon_grid.dart';
import '../widgets/search_bar.dart';
import '../widgets/music_control_widget.dart';
import 'favorites_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({Key? key}) : super(key: key);

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<PokemonProvider>(context, listen: false).fetchInitialPokemon();
      // Initialize audio
      Provider.of<AudioProvider>(context, listen: false).initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_currentIndex == 0 ? AppStrings.pokemonListTitle : AppStrings.favoritesTitle),
        elevation: 0,
      ),
      body: Consumer<PokemonProvider>(
        builder: (context, provider, child) {
          if (_currentIndex == 0) {
            return _buildPokemonListTab(provider);
          } else {
            return FavoritesScreen(
              onExplorePressed: () {
                // Volta para a aba da Pokédex (índice 0)
                setState(() {
                  _currentIndex = 0;
                });
              },
            );
          }
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.catching_pokemon),
            label: AppStrings.pokemonListTitle,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: AppStrings.favoritesTitle,
          ),
        ],
      ),
      // Floating music control button
      floatingActionButton: Consumer<AudioProvider>(
        builder: (context, audioProvider, child) {
          return FloatingActionButton.small(
            onPressed: () => _showMusicDialog(context),
            backgroundColor: AppColors.primary,
            heroTag: "music_fab", // Avoid hero tag conflicts
            child: Icon(
              audioProvider.isPlaying ? Icons.music_note : Icons.music_off,
              color: Colors.white,
              size: 20,
            ),
          );
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.miniStartTop,
    );
  }

  void _showMusicDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLarge),
          ),
          child: const MusicControlWidget(),
        );
      },
    );
  }

  // In your MainScreen, update the search bar usage:

Widget _buildPokemonListTab(PokemonProvider provider) {
  return RefreshIndicator(
    onRefresh: provider.refreshPokemonList,
    color: AppColors.primary,
    child: Column(
      children: [
        // Barra de busca
        PokemonSearchBar(
          initialValue: provider.searchQuery,
          onChanged: (query) async {
            // Now the search is async
            await provider.updateSearchQuery(query);
          },
          onClear: provider.clearSearch,
        ),
        
        // Show searching indicator
        if (provider.isSearching)
          Container(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Procurando...',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
        
        // Lista de Pokémon
        Expanded(
          child: _buildPokemonContent(provider),
        ),
      ],
    ),
  );
}

  Widget _buildPokemonContent(PokemonProvider provider) {
    if (provider.hasError) {
      return _buildErrorState(provider);
    }

    if (provider.pokemonList.isEmpty && provider.isLoading) {
      return _buildInitialLoadingState();
    }

    return PokemonGrid(
      pokemonList: provider.filteredPokemonList,
      isLoading: provider.isLoading,
      hasMore: provider.hasMorePokemon,
      onLoadMore: provider.fetchPokemon,
    );
  }

  Widget _buildErrorState(PokemonProvider provider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingLarge + 8,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: AppColors.error,
            ),
            const SizedBox(height: AppDimensions.paddingMedium),
            Text(
              provider.errorMessage,
              style: AppTextStyles.subtitle1,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppDimensions.paddingMedium),
            ElevatedButton(
              onPressed: () {
                provider.refreshPokemonList();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text(AppStrings.tryAgain),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInitialLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: AppColors.primary,
          ),
          SizedBox(height: AppDimensions.paddingMedium),
          Text(
            'Carregando Pokémon...',
            style: AppTextStyles.subtitle1,
          ),
        ],
      ),
    );
  }
}