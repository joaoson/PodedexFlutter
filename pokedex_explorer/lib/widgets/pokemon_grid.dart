import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../models/pokemon.dart';
import '../utils/constants.dart';
import 'pokemon_card.dart';

class PokemonGrid extends StatelessWidget {
  final List<Pokemon> pokemonList;
  final bool isLoading;
  final VoidCallback? onLoadMore;
  final bool hasMore;

  const PokemonGrid({
    Key? key,
    required this.pokemonList,
    this.isLoading = false,
    this.onLoadMore,
    this.hasMore = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (pokemonList.isEmpty && !isLoading) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: () => _handleRefresh(context),
      color: AppColors.primary,
      child: Column(
        children: [
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(AppDimensions.paddingMedium),
              gridDelegate: _getResponsiveGridDelegate(context),
              itemCount: pokemonList.length + (isLoading ? _getLoadingItemsCount(context) : 0),
              itemBuilder: (context, index) {
                if (index >= pokemonList.length) {
                  return _buildLoadingCard();
                }
                
                return PokemonCard(pokemon: pokemonList[index]);
              },
            ),
          ),
          
          // Área inferior para botões e indicadores
          _buildBottomArea(context),
        ],
      ),
    );
  }

  Widget _buildBottomArea(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      height: _shouldShowBottomArea() ? 80 : 0,
      child: Column(
        children: [
          // Botão "Carregar Mais"
          if (_shouldShowLoadMoreButton())
            _buildLoadMoreButton(),
          
          // Indicador de carregamento
          if (isLoading && pokemonList.isNotEmpty)
            const Padding(
              padding: EdgeInsets.all(AppDimensions.paddingMedium),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 12),
                  Text(
                    'Carregando mais Pokémon...',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  bool _shouldShowBottomArea() {
    return _shouldShowLoadMoreButton() || (isLoading && pokemonList.isNotEmpty);
  }

  bool _shouldShowLoadMoreButton() {
    return !isLoading && hasMore && pokemonList.isNotEmpty && onLoadMore != null;
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingLarge + 8,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.1),
                borderRadius: BorderRadius.circular(40),
              ),
              child: const Icon(
                Icons.search_off,
                size: 40,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: AppDimensions.paddingMedium),
            const Text(
              AppStrings.noResults,
              style: AppTextStyles.subtitle1,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Tente buscar por outro nome ou ID',
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingCard() {
    return Container(
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMedium),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Skeleton para imagem
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(30),
            ),
          ),
          const SizedBox(height: 12),
          // Skeleton para nome
          Container(
            width: 80,
            height: 12,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(height: 4),
          // Skeleton para ID
          Container(
            width: 40,
            height: 8,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadMoreButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingMedium,
        vertical: 8,
      ),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: () => _handleLoadMore(),
          icon: const Icon(Icons.add, size: 18),
          label: const Text(
            AppStrings.loadMore,
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMedium),
            ),
            elevation: 2,
          ),
        ),
      ),
    );
  }

  // Métodos de ação com tratamento de erro
  Future<void> _handleRefresh(BuildContext context) async {
    try {
      // A implementação real seria chamada no provider da tela pai
      // Aqui apenas mostramos feedback visual
      await Future.delayed(const Duration(milliseconds: 500));
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Erro ao atualizar. Tente novamente.'),
            backgroundColor: Colors.red,
            action: SnackBarAction(
              label: 'OK',
              textColor: Colors.white,
              onPressed: () {},
            ),
          ),
        );
      }
    }
  }

  void _handleLoadMore() {
    try {
      if (onLoadMore != null) {
        onLoadMore!();
      }
    } catch (e) {
      // O erro será tratado no provider, mas podemos adicionar feedback adicional se necessário
      debugPrint('Erro ao carregar mais Pokémon: $e');
    }
  }

  /// Calcula o grid delegate baseado no tamanho da tela e plataforma
  SliverGridDelegate _getResponsiveGridDelegate(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final orientation = MediaQuery.of(context).orientation;
    final isDesktop = kIsWeb || defaultTargetPlatform == TargetPlatform.macOS || 
                     defaultTargetPlatform == TargetPlatform.windows ||
                     defaultTargetPlatform == TargetPlatform.linux;
    
    int crossAxisCount;
    double childAspectRatio;
    
    if (isDesktop) {
      // Desktop/Web - mais colunas
      if (screenWidth > 1400) {
        crossAxisCount = 6;
        childAspectRatio = 0.85;
      } else if (screenWidth > 1000) {
        crossAxisCount = 5;
        childAspectRatio = 0.8;
      } else if (screenWidth > 700) {
        crossAxisCount = 4;
        childAspectRatio = 0.8;
      } else {
        crossAxisCount = 3;
        childAspectRatio = 0.8;
      }
    } else {
      // Mobile/Tablet
      if (orientation == Orientation.landscape) {
        // Landscape - mais colunas
        if (screenWidth > 800) {
          crossAxisCount = 4; // Tablets grandes em landscape
          childAspectRatio = 0.9;
        } else {
          crossAxisCount = 3; // Phones em landscape
          childAspectRatio = 0.85;
        }
      } else {
        // Portrait
        if (screenWidth > 500) {
          crossAxisCount = 3; // Tablets em portrait
          childAspectRatio = 0.8;
        } else {
          crossAxisCount = 2; // Phones em portrait
          childAspectRatio = 0.8;
        }
      }
    }
    
    return SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: crossAxisCount,
      childAspectRatio: childAspectRatio,
      crossAxisSpacing: _getResponsiveSpacing(context),
      mainAxisSpacing: _getResponsiveSpacing(context),
    );
  }

  /// Espaçamento responsivo baseado no tamanho da tela
  double _getResponsiveSpacing(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    
    if (screenWidth > 1000) {
      return 16.0; // Desktop - espaçamento maior
    } else if (screenWidth > 600) {
      return 12.0; // Tablet - espaçamento médio
    } else {
      return 8.0;  // Mobile - espaçamento menor
    }
  }

  /// Número de cards de loading baseado no número de colunas
  int _getLoadingItemsCount(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final orientation = MediaQuery.of(context).orientation;
    final isDesktop = kIsWeb || defaultTargetPlatform == TargetPlatform.macOS;
    
    if (isDesktop) {
      if (screenWidth > 1400) return 6;
      if (screenWidth > 1000) return 5;
      if (screenWidth > 700) return 4;
      return 3;
    } else {
      if (orientation == Orientation.landscape) {
        return screenWidth > 800 ? 4 : 3;
      } else {
        return screenWidth > 500 ? 3 : 2;
      }
    }
  }
}