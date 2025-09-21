import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pokemon_provider.dart';
import '../utils/constants.dart';
import '../widgets/pokemon_grid.dart';

class FavoritesScreen extends StatelessWidget {
  // Callback para trocar de aba
  final VoidCallback? onExplorePressed;
  
  const FavoritesScreen({
    Key? key,
    this.onExplorePressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<PokemonProvider>(
      builder: (context, provider, child) {
        if (provider.favorites.isEmpty) {
          return _buildEmptyState(context);
        }

        return Column(
          children: [
            // Header com contador de favoritos
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppDimensions.paddingMedium),
              margin: const EdgeInsets.all(AppDimensions.paddingMedium),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMedium),
                border: Border.all(
                  color: AppColors.primary.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${provider.favorites.length} Pokémon${provider.favorites.length != 1 ? 's' : ''} Favorito${provider.favorites.length != 1 ? 's' : ''}',
                        style: AppTextStyles.subtitle1.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Seus Pokémon salvos',
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                  if (provider.favorites.isNotEmpty)
                    IconButton(
                      onPressed: () => _showClearDialog(context, provider),
                      icon: const Icon(
                        Icons.clear_all,
                        color: AppColors.primary,
                      ),
                      tooltip: 'Limpar favoritos',
                    ),
                ],
              ),
            ),
            
            // Grid de favoritos
            Expanded(
              child: PokemonGrid(
                pokemonList: provider.favorites,
                isLoading: false,
                hasMore: false,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.favorite_border,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: AppDimensions.paddingLarge),
          Text(
            AppStrings.noFavorites,
            style: AppTextStyles.headline2.copyWith(
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppDimensions.paddingSmall),
          Text(
            'Toque no ❤️ em qualquer Pokémon\npara adicioná-lo aos seus favoritos!',
            style: AppTextStyles.body1.copyWith(
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppDimensions.paddingLarge),
          ElevatedButton.icon(
            onPressed: onExplorePressed, // Usa o callback
            icon: const Icon(Icons.explore),
            label: const Text('Explorar Pokémon'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingLarge,
                vertical: AppDimensions.paddingMedium,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLarge),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showClearDialog(BuildContext context, PokemonProvider provider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Limpar Favoritos'),
          content: Text(
            'Tem certeza que deseja remover todos os ${provider.favorites.length} Pokémon dos seus favoritos?',
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMedium),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                provider.clearFavorites();
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Todos os favoritos foram removidos!'),
                    backgroundColor: AppColors.success,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
              ),
              child: const Text('Limpar'),
            ),
          ],
        );
      },
    );
  }
}