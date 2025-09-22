# Pokédex

Pokédex é um aplicativo Flutter que utiliza a PokéAPI para montar um catálogo interativo de Pokémon. Ele lista criaturas, exibe detalhes completos, permite favoritar e oferece busca por nome ou id. A experiência prioriza navegação fluida, indicadores visuais de carregamento e mensagens de erro amigáveis, garantindo uso simples e consistente em dispositivos móveis e emuladores.

<img width="1916" height="1074" alt="image" src="https://github.com/user-attachments/assets/2bdec866-fdba-410f-9979-72bf1b0d769a" />


- **Vídeo de demonstração:** → [Pokédex](https://www.youtube.com/watch?v=QY-sYRbu-Y8)
  
- **Alunos:** Amanda Queiroz, Carlos Hobmeier e João Vitor de Freitas.

---

## 🔴 RF01 — Tela Principal (Pokédex)
Ao iniciar, o app consome a PokéAPI para buscar uma lista inicial de Pokémon, exibi-los em um GridView com a imagem (sprite) e o nome, e disponibiliza um botão **Carregar Mais** para buscar a próxima página e anexar novos itens à lista.

```dart
@override 
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<PokemonProvider>(context, listen: false).fetchInitialPokemon();

    });
  }
```

```dart
class PokemonService {
  static const String baseUrl = 'https://pokeapi.co/api/v2';
  
  /// Busca uma lista de Pokémon com paginação
  static Future<PokemonListResponse> fetchPokemonList(String url) async {
```
```dart
return Column(
      children: [
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(AppDimensions.paddingMedium),
```
```dart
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
```

---

## 🔴 RF02 — Navegação para Detalhes
Ao tocar em um Pokémon exibido na grade, o usuário é levado para a Tela de Detalhes. A navegação é feita com o **Navigator**, garantindo transição fluida e preservando o histórico.

```dart
return GestureDetector(
          onTap: () => _navigateToDetails(context),
```
```dart
void _navigateToDetails(BuildContext context) { 
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PokemonDetailsScreen(pokemon: pokemon),
      ),
    );
  }
```

---

## 🔴 RF03 — Tela de Detalhes do Pokémon
A Tela de Detalhes recebe o Pokémon selecionado, realiza uma nova requisição à API e exibe a imagem, o nome, número da Pokédex, tipos e algumas habilidades para contextualizar o usuário com as principais informações.

```dart
@override
  void initState() {
    super.initState();
    _loadPokemonDetails();
  }

  Future<void> _loadPokemonDetails() async {
    final provider = Provider.of<PokemonProvider>(context, listen: false);
    
    try {
      final details = await provider.fetchPokemonDetails(widget.pokemon.url);
      if (mounted) {
        setState(() {
          _pokemonDetails = details;
          _isLoading = false;
        });
```
```dart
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
```

---

## 🔴 RF04 — Gerenciamento de Estado (Favoritos) com Provider
Na Tela de Detalhes existe um botão para **favoritar** ou **desfavoritar** o Pokémon; o estado é **global** via **Provider**, e o ícone/rotulo muda imediatamente, com feedback visual ao usuário.

```dart
          label: Text(
            isFavorite ? AppStrings.removeFromFavorites : AppStrings.addToFavorites,
            style: const TextStyle(
              color: Colors.white,
```
```dart
return FloatingActionButton.extended(
          onPressed: () {
            provider.toggleFavorite(widget.pokemon);
            final message = provider.isFavorite(widget.pokemon)
                ? '{widget.pokemon.name.capitalize()} adicionado aos favoritos!'
                : '{widget.pokemon.name.capitalize()} removido dos favoritos!';
```
```dart
          label: Text(
            isFavorite ? AppStrings.removeFromFavorites : AppStrings.addToFavorites,
            style: const TextStyle(
              color: Colors.white,
```

---

## 🔴 RF05 — Tela de Favoritos
A tela principal possui acesso dedicado à **Tela de Favoritos**; nela, a lista de Pokémon favoritados é exibida (ListView ou GridView) a partir do Provider e permanece atualizada quando se volta dos detalhes após desfavoritar.

```dart
// Grid de favoritos 
            Expanded(
              child: PokemonGrid(
                pokemonList: provider.favorites,
                isLoading: false,
                hasMore: false,
```
```dart
return Column(
      children: [
        Expanded(
          child: GridView.builder(
```

---

## 🔴 RF06 — Funcionalidade de Busca
A tela principal oferece um **TextField** para digitar nome ou número de um Pokémon.

```dart
@override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(AppDimensions.paddingMedium),
      child: TextField(
        controller: _controller,
        decoration: InputDecoration(
          hintText: AppStrings.searchHint,
          prefixIcon: const Icon(
            Icons.search,
            color: Colors.grey,
          ),
          suffixIcon: _hasText
              ? IconButton(
```

---

## 🔴 RF07 — Feedback de UI (Loading e Erro Amigável)
Durante as requisições — no carregamento inicial, no “Carregar Mais” e na busca — exibimos **CircularProgressIndicator**. Em falhas de comunicação ou resposta da API, mostramos **mensagens de erro amigáveis** em português, indicando como proceder (por exemplo, verificar a internet ou tentar novamente mais tarde). No serviço de API, os erros são analisados e traduzidos para textos claros (conexão, timeout etc).

```dart
if (isLoading && pokemonList.isNotEmpty)
  const Padding(
    padding: EdgeInsets.all(AppDimensions.paddingMedium),
    child: CircularProgressIndicator(),
  ),
```

```dart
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
```

