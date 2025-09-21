import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/pokemon.dart';
import '../models/pokemon_details.dart';
import '../providers/pokemon_provider.dart';
import '../utils/constants.dart';
import '../utils/extensions.dart';

class PokemonDetailsScreen extends StatefulWidget {
  final Pokemon pokemon;

  const PokemonDetailsScreen({
    Key? key,
    required this.pokemon,
  }) : super(key: key);

  @override
  State<PokemonDetailsScreen> createState() => _PokemonDetailsScreenState();
}

class _PokemonDetailsScreenState extends State<PokemonDetailsScreen> {
  PokemonDetails? _pokemonDetails;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadPokemonDetails();
  }

  Future<void> _loadPokemonDetails() async {
    if (!mounted) return;
    
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final provider = Provider.of<PokemonProvider>(context, listen: false);
    
    try {
      final details = await provider.fetchPokemonDetails(widget.pokemon.url);
      if (mounted) {
        setState(() {
          _pokemonDetails = details;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          // A mensagem de erro já vem tratada do PokemonService
          _errorMessage = e.toString().contains('Exception:') 
              ? e.toString().split('Exception: ').last
              : e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildAppBar(),
          SliverToBoxAdapter(
            child: _buildBody(),
          ),
        ],
      ),
      floatingActionButton: _pokemonDetails != null ? _buildFavoriteButton() : null,
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      backgroundColor: AppColors.primary,
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          widget.pokemon.name.capitalize(),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.primary,
                AppColors.primary.lighten(0.2),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Center(
            child: Hero(
              tag: 'pokemon_${widget.pokemon.id}',
              child: Image.network(
                widget.pokemon.imageUrl,
                height: AppDimensions.pokemonDetailImageSize,
                width: AppDimensions.pokemonDetailImageSize,
                fit: BoxFit.contain,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    height: AppDimensions.pokemonDetailImageSize,
                    width: AppDimensions.pokemonDetailImageSize,
                    alignment: Alignment.center,
                    child: CircularProgressIndicator(
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded /
                              loadingProgress.expectedTotalBytes!
                          : null,
                      color: Colors.white,
                      strokeWidth: 3,
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: AppDimensions.pokemonDetailImageSize,
                    width: AppDimensions.pokemonDetailImageSize,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMedium),
                    ),
                    child: const Icon(
                      Icons.image_not_supported,
                      color: Colors.white,
                      size: 60,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return _buildLoadingState();
    }

    if (_errorMessage != null) {
      return _buildErrorState();
    }

    if (_pokemonDetails == null) {
      return const SizedBox(height: 400);
    }

    return Padding(
      padding: const EdgeInsets.all(AppDimensions.paddingMedium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildBasicInfo(),
          const SizedBox(height: AppDimensions.paddingLarge),
          _buildTypes(),
          const SizedBox(height: AppDimensions.paddingLarge),
          _buildAbilities(),
          const SizedBox(height: AppDimensions.paddingLarge),
          _buildStats(),
          const SizedBox(height: 80), // Espaço para o FAB
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Container(
      height: 500,
      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(40),
            ),
            child: const Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
                strokeWidth: 3,
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Carregando detalhes...',
            style: AppTextStyles.subtitle1,
          ),
          const SizedBox(height: 8),
          Text(
            'Buscando informações completas do ${widget.pokemon.name.capitalize()}',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Container(
      height: 500,
      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(40),
            ),
            child: Icon(
              _getErrorIcon(),
              size: 40,
              color: Colors.red,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Não foi possível carregar os detalhes',
            style: AppTextStyles.subtitle1.copyWith(
              color: Colors.red[700],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            _errorMessage!,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          
          // Botões de ação
          Column(
            children: [
              ElevatedButton.icon(
                onPressed: _loadPokemonDetails,
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text(AppStrings.tryAgain),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMedium),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back, size: 18),
                label: const Text('Voltar à lista'),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.grey[700],
                ),
              ),
            ],
          ),
          
          // Detalhes técnicos (colapsável)
          const SizedBox(height: 16),
          ExpansionTile(
            title: const Text(
              'Detalhes técnicos',
              style: TextStyle(fontSize: 14),
            ),
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _errorMessage ?? 'Erro desconhecido',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontFamily: 'monospace',
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  IconData _getErrorIcon() {
    if (_errorMessage == null) return Icons.error_outline;
    
    final error = _errorMessage!.toLowerCase();
    if (error.contains('internet') || error.contains('conexão')) {
      return Icons.wifi_off;
    } else if (error.contains('lenta') || error.contains('timeout')) {
      return Icons.hourglass_disabled;
    } else if (error.contains('servidor')) {
      return Icons.dns;
    } else if (error.contains('encontrado')) {
      return Icons.search_off;
    }
    return Icons.error_outline;
  }

  Widget _buildBasicInfo() {
    final details = _pokemonDetails!;
    
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMedium),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  details.name.capitalize(),
                  style: AppTextStyles.headline2,
                ),
                Text(
                  details.id.formatPokemonId(),
                  style: AppTextStyles.subtitle1.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.paddingMedium),
            Row(
              children: [
                Expanded(
                  child: _buildInfoItem(
                    AppStrings.height,
                    details.formattedHeight,
                    Icons.height,
                  ),
                ),
                Expanded(
                  child: _buildInfoItem(
                    AppStrings.weight,
                    details.formattedWeight,
                    Icons.fitness_center,
                  ),
                ),
                Expanded(
                  child: _buildInfoItem(
                    AppStrings.baseExperience,
                    '${details.baseExperience} XP',
                    Icons.star,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary, size: 24),
        const SizedBox(height: AppDimensions.paddingSmall),
        Text(
          label,
          style: AppTextStyles.caption,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTextStyles.subtitle1,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildTypes() {
    final details = _pokemonDetails!;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.type + (details.types.length > 1 ? 's' : ''),
          style: AppTextStyles.headline2,
        ),
        const SizedBox(height: AppDimensions.paddingMedium),
        Wrap(
          spacing: AppDimensions.paddingSmall,
          runSpacing: AppDimensions.paddingSmall,
          children: details.types.map((type) => _buildTypeChip(type)).toList(),
        ),
      ],
    );
  }

  Widget _buildTypeChip(String type) {
    final color = type.getPokemonTypeColor();
    
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingMedium,
        vertical: AppDimensions.paddingSmall,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLarge),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.4),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        type.capitalize(),
        style: TextStyle(
          color: color.contrastColor,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildAbilities() {
    final details = _pokemonDetails!;
    
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMedium),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.abilities,
              style: AppTextStyles.headline2,
            ),
            const SizedBox(height: AppDimensions.paddingMedium),
            ...details.abilities.map((ability) => Padding(
              padding: const EdgeInsets.only(bottom: AppDimensions.paddingSmall),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: AppDimensions.paddingSmall),
                  Expanded(
                    child: Text(
                      ability.capitalize(),
                      style: AppTextStyles.body1,
                    ),
                  ),
                ],
              ),
            )).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildStats() {
    final details = _pokemonDetails!;
    
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMedium),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.stats,
              style: AppTextStyles.headline2,
            ),
            const SizedBox(height: AppDimensions.paddingMedium),
            ...details.stats.map((stat) => _buildStatBar(stat)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatBar(PokemonStat stat) {
    final maxStat = 255.0; // Valor máximo comum para stats
    final percentage = (stat.baseStat / maxStat).clamp(0.0, 1.0);
    
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.paddingMedium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatStatName(stat.name),
                style: AppTextStyles.body1.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '${stat.baseStat}',
                style: AppTextStyles.body1.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: percentage,
            backgroundColor: Colors.grey[300],
            valueColor: AlwaysStoppedAnimation<Color>(
              _getStatColor(percentage),
            ),
            minHeight: 8,
          ),
        ],
      ),
    );
  }

  String _formatStatName(String statName) {
    switch (statName) {
      case 'hp':
        return 'HP';
      case 'attack':
        return 'Ataque';
      case 'defense':
        return 'Defesa';
      case 'special-attack':
        return 'Ataque Especial';
      case 'special-defense':
        return 'Defesa Especial';
      case 'speed':
        return 'Velocidade';
      default:
        return statName.capitalizeWords();
    }
  }

  Color _getStatColor(double percentage) {
    if (percentage < 0.3) return Colors.red;
    if (percentage < 0.6) return Colors.orange;
    if (percentage < 0.8) return Colors.blue;
    return Colors.green;
  }

  Widget _buildFavoriteButton() {
    return Consumer<PokemonProvider>(
      builder: (context, provider, child) {
        final isFavorite = provider.isFavorite(widget.pokemon);
        
        return FloatingActionButton.extended(
          onPressed: () {
            provider.toggleFavorite(widget.pokemon);
            final message = provider.isFavorite(widget.pokemon)
                ? '${widget.pokemon.name.capitalize()} adicionado aos favoritos!'
                : '${widget.pokemon.name.capitalize()} removido dos favoritos!';
            
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(message),
                backgroundColor: provider.isFavorite(widget.pokemon)
                    ? AppColors.success
                    : Colors.orange,
              ),
            );
          },
          backgroundColor: isFavorite ? Colors.red : AppColors.primary,
          icon: Icon(
            isFavorite ? Icons.favorite : Icons.favorite_border,
            color: Colors.white,
          ),
          label: Text(
            isFavorite ? AppStrings.removeFromFavorites : AppStrings.addToFavorites,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        );
      },
    );
  }
}