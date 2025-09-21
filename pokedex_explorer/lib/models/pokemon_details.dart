class PokemonDetails {
  final int id;
  final String name;
  final int height;
  final int weight;
  final List<String> types;
  final List<String> abilities;
  final String imageUrl;
  final String officialArtwork;
  final int baseExperience;
  final List<PokemonStat> stats;

  PokemonDetails({
    required this.id,
    required this.name,
    required this.height,
    required this.weight,
    required this.types,
    required this.abilities,
    required this.imageUrl,
    required this.officialArtwork,
    required this.baseExperience,
    required this.stats,
  });

  factory PokemonDetails.fromJson(Map<String, dynamic> json) {
    final sprites = json['sprites'] as Map<String, dynamic>;
    final otherSprites = sprites['other'] as Map<String, dynamic>?;
    final officialArtwork = otherSprites?['official-artwork']?['front_default'] ?? '';

    final statsData = json['stats'] as List;
    final stats = statsData.map((stat) => PokemonStat.fromJson(stat)).toList();

    return PokemonDetails(
      id: json['id'],
      name: json['name'],
      height: json['height'],
      weight: json['weight'],
      types: (json['types'] as List)
          .map((type) => type['type']['name'] as String)
          .toList(),
      abilities: (json['abilities'] as List)
          .map((ability) => ability['ability']['name'] as String)
          .toList(),
      imageUrl: sprites['front_default'] ?? '',
      officialArtwork: officialArtwork,
      baseExperience: json['base_experience'] ?? 0,
      stats: stats,
    );
  }

  String get formattedHeight => '${(height / 10).toStringAsFixed(1)} m';
  String get formattedWeight => '${(weight / 10).toStringAsFixed(1)} kg';
}

class PokemonStat {
  final String name;
  final int baseStat;
  final int effort;

  PokemonStat({
    required this.name,
    required this.baseStat,
    required this.effort,
  });

  factory PokemonStat.fromJson(Map<String, dynamic> json) {
    return PokemonStat(
      name: json['stat']['name'],
      baseStat: json['base_stat'],
      effort: json['effort'],
    );
  }
}