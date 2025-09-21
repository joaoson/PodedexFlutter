import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/pokemon.dart';
import '../providers/pokemon_provider.dart';
import '../screens/pokemon_details_screen.dart';
import '../utils/constants.dart';
import '../utils/extensions.dart';

class PokemonCard extends StatelessWidget {
  final Pokemon pokemon;

  const PokemonCard({
    Key? key,
    required this.pokemon,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<PokemonProvider>(
      builder: (context, provider, child) {
        final isFavorite = provider.isFavorite(pokemon);
        
        return GestureDetector(
          onTap: () => _navigateToDetails(context),
          child: Container(
            margin: const EdgeInsets.all(AppDimensions.paddingSmall),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMedium),
              gradient: LinearGradient(
                colors: [
                  AppColors.primary,
                  AppColors.primary.lighten(0.2),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Stack(
              children: [
                // Conteúdo principal centralizado (ocupa todo o espaço disponível)
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.only(
                      top: AppDimensions.paddingLarge,
                      bottom: AppDimensions.paddingMedium,
                      left: AppDimensions.paddingSmall,
                      right: AppDimensions.paddingSmall,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Imagem do Pokémon (flexível mas com limite)
                        Flexible(
                          flex: 3,
                          child: Center(
                            child: Hero(
                              tag: 'pokemon_${pokemon.id}',
                              child: Image.network(
                                pokemon.imageUrl,
                                height: 90, // Tamanho fixo menor
                                width: 90,
                                fit: BoxFit.contain,
                                loadingBuilder: (context, child, loadingProgress) {
                                  if (loadingProgress == null) return child;
                                  return Container(
                                    height: 90,
                                    width: 90,
                                    alignment: Alignment.center,
                                    child: CircularProgressIndicator(
                                      value: loadingProgress.expectedTotalBytes != null
                                          ? loadingProgress.cumulativeBytesLoaded /
                                              loadingProgress.expectedTotalBytes!
                                          : null,
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  );
                                },
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    height: 90,
                                    width: 90,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(AppDimensions.borderRadiusSmall),
                                    ),
                                    child: const Icon(
                                      Icons.image_not_supported,
                                      color: Colors.white,
                                      size: 35,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                        
                        // Espaçamento mínimo
                        const SizedBox(height: 8),
                        
                        // Textos (sem Expanded para evitar overflow)
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Nome do Pokémon
                            Text(
                              pokemon.name.capitalize(),
                              style: AppTextStyles.pokemonName.copyWith(
                                fontSize: 16, // Tamanho menor
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            
                            // ID do Pokémon
                            Text(
                              pokemon.id.formatPokemonId(),
                              style: AppTextStyles.pokemonId.copyWith(
                                fontSize: 12, // Tamanho menor
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                
                // Botão de favorito (posicionado absolutamente, não afeta layout)
                Positioned(
                  top: AppDimensions.paddingSmall,
                  right: AppDimensions.paddingSmall,
                  child: GestureDetector(
                    onTap: () => _toggleFavorite(context, provider),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.3),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: isFavorite ? Colors.red : Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _navigateToDetails(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PokemonDetailsScreen(pokemon: pokemon),
      ),
    );
  }

  void _toggleFavorite(BuildContext context, PokemonProvider provider) {
    provider.toggleFavorite(pokemon);
    
    final message = provider.isFavorite(pokemon)
        ? '${pokemon.name.capitalize()} adicionado aos favoritos!'
        : '${pokemon.name.capitalize()} removido dos favoritos!';
    
    context.showSnackBar(message);
  }
}