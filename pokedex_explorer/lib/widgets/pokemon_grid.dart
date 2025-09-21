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

    return Column(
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
        
        // Botão "Carregar Mais"
        if (!isLoading && hasMore && pokemonList.isNotEmpty)
          _buildLoadMoreButton(),
        
        // Indicador de carregamento
        if (isLoading && pokemonList.isNotEmpty)
          const Padding(
            padding: EdgeInsets.all(AppDimensions.paddingMedium),
            child: CircularProgressIndicator(),
          ),
      ],
    );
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

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 64,
            color: Colors.grey,
          ),
          SizedBox(height: AppDimensions.paddingMedium),
          Text(
            AppStrings.noResults,
            style: AppTextStyles.subtitle1,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingCard() {
    return Container(
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMedium),
      ),
      child: const Center(
        child: CircularProgressIndicator(
          strokeWidth: 2,
        ),
      ),
    );
  }

  Widget _buildLoadMoreButton() {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.paddingMedium),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: onLoadMore,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: AppDimensions.paddingMedium),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMedium),
            ),
          ),
          child: const Text(
            AppStrings.loadMore,
            style: AppTextStyles.subtitle1,
          ),
        ),
      ),
    );
  }
}