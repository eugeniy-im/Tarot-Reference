import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String appVersion = '1.2.0';
const String buildDate = String.fromEnvironment('BUILD_DATE', defaultValue: 'Not set');


class LanguageScope extends InheritedNotifier<ValueNotifier<bool>> {
  const LanguageScope({super.key, required ValueNotifier<bool> notifier, required Widget child})
      : super(notifier: notifier, child: child);
  static bool isEnglish(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LanguageScope>()?.notifier?.value ?? false;
}

List<TarotCard> currentCards = [];

String tr(BuildContext context, String russian, String english) =>
    LanguageScope.isEnglish(context) ? english : russian;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TarotApp());
}

class TarotApp extends StatefulWidget {
  const TarotApp({super.key});
  @override
  State<TarotApp> createState() => _TarotAppState();
}

class _TarotAppState extends State<TarotApp> {
  ThemeMode _themeMode = ThemeMode.light;
  final ValueNotifier<bool> _language = ValueNotifier<bool>(false);
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString('themeMode') ?? 'light';
    _language.value = prefs.getBool('englishLanguage') ?? false;
    if (!mounted) return;
    setState(() {
      _themeMode = value == 'dark' ? ThemeMode.dark : ThemeMode.light;
      _ready = true;
    });
  }

  Future<void> _setLanguage() async {
    _language.value = !_language.value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('englishLanguage', _language.value);
  }

  Future<void> _setTheme(ThemeMode mode) async {
    setState(() => _themeMode = mode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('themeMode', mode == ThemeMode.dark ? 'dark' : 'light');
  }

  ThemeData _theme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF687B91),
      brightness: brightness,
      surface: dark ? const Color(0xFF191B1F) : const Color(0xFFF7F7F5),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: dark ? const Color(0xFF24272C) : Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withOpacity(.55),
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: dark ? const Color(0xFF24272C) : Colors.white,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: _theme(Brightness.light),
        home: const Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }
    return MaterialApp(
      title: 'Tarot Reference',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: _themeMode,
      home: LanguageScope(notifier: _language, child: HomePage(themeMode: _themeMode, onThemeChanged: _setTheme, onLanguageToggle: _setLanguage)),
    );
  }
}

class CardAspect {
  final String title;
  final String text;
  CardAspect({required this.title, required this.text});
  factory CardAspect.fromJson(Map<String, dynamic> json) =>
      CardAspect(title: json['title'] ?? '', text: json['text'] ?? '');
}

class TarotCard {
  final int id;
  final String title;
  final String image;
  final bool isBlank;
  final List<CardAspect> upright;
  final List<CardAspect> reversed;

  TarotCard({
    required this.id,
    required this.title,
    required this.image,
    required this.isBlank,
    required this.upright,
    required this.reversed,
  });

  factory TarotCard.fromJson(Map<String, dynamic> json) => TarotCard(
        id: json['id'] as int,
        title: json['title'] as String,
        image: json['image'] as String,
        isBlank: json['is_blank'] as bool? ?? false,
        upright: (json['upright'] as List)
            .map((e) => CardAspect.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        reversed: (json['reversed'] as List)
            .map((e) => CardAspect.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
      );

  String get displayTitle => isBlank ? 'Бланка' : title;
  String get numberLabel => isBlank ? '' : '$id';
}

class SpreadPosition {
  final int number;
  final int x;
  final int y;
  final int order;
  final String title;
  final String meaning;

  SpreadPosition({
    required this.number,
    required this.x,
    required this.y,
    required this.order,
    required this.title,
    required this.meaning,
  });

  factory SpreadPosition.fromJson(Map<String, dynamic> j) => SpreadPosition(
        number: j['number'] ?? 1,
        x: j['x'] ?? 0,
        y: j['y'] ?? 0,
        order: j['order'] ?? 1,
        title: j['title'] ?? '',
        meaning: j['meaning'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'number': number, 'x': x, 'y': y, 'order': order,
        'title': title, 'meaning': meaning,
      };
}

class TarotSpread {
  final String id;
  final String title;
  final String description;
  final int gridWidth;
  final int gridHeight;
  final bool isCustom;
  final List<SpreadPosition> positions;

  TarotSpread({
    required this.id,
    required this.title,
    required this.description,
    required this.gridWidth,
    required this.gridHeight,
    required this.isCustom,
    required this.positions,
  });

  factory TarotSpread.fromJson(Map<String, dynamic> j) => TarotSpread(
        id: j['id'],
        title: j['title'],
        description: j['description'] ?? '',
        gridWidth: j['gridWidth'] ?? 3,
        gridHeight: j['gridHeight'] ?? 1,
        isCustom: j['isCustom'] ?? false,
        positions: (j['positions'] as List? ?? [])
            .map((e) => SpreadPosition.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'id': id, 'title': title, 'description': description,
        'gridWidth': gridWidth, 'gridHeight': gridHeight,
        'isCustom': isCustom,
        'positions': positions.map((e) => e.toJson()).toList(),
      };
}

class HomePage extends StatefulWidget {
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeChanged;
  final VoidCallback onLanguageToggle;
  const HomePage({super.key, required this.themeMode, required this.onThemeChanged, required this.onLanguageToggle});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final GlobalKey<NavigatorState> _spreadsNavigatorKey = GlobalKey<NavigatorState>();
  final GlobalKey<NavigatorState> _cardsNavigatorKey = GlobalKey<NavigatorState>();
  int _tab = 0;
  List<TarotCard> _cards = [];
  List<TarotSpread> _spreads = [];
  Set<String> _favorites = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final english = prefs.getBool('englishLanguage') ?? false;
    final cardsJson = jsonDecode(await rootBundle.loadString(english ? 'assets/data/cards_en.json' : 'assets/data/cards.json')) as List;
    final spreadJson = jsonDecode(await rootBundle.loadString('assets/data/spreads.json')) as List;

    // Сохраняем весь список, а не только пользовательские расклады:
    // это позволяет редактировать и удалять встроенные расклады.
    final savedAll = prefs.getString('allSpreads');
    final legacyCustomRaw = prefs.getString('customSpreads');
    final loadedSpreads = savedAll != null
        ? (jsonDecode(savedAll) as List)
            .map((e) => TarotSpread.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : [
            ...spreadJson.map((e) => TarotSpread.fromJson(Map<String, dynamic>.from(e))),
            if (legacyCustomRaw != null)
              ...(jsonDecode(legacyCustomRaw) as List)
                  .map((e) => TarotSpread.fromJson(Map<String, dynamic>.from(e))),
          ];

    if (!mounted) return;
    setState(() {
      _cards = cardsJson.map((e) => TarotCard.fromJson(Map<String, dynamic>.from(e))).toList();
      currentCards = _cards;
      _spreads = loadedSpreads;
      _favorites = (prefs.getStringList('favoriteSpreads') ?? []).toSet();
      _loading = false;
    });
  }

  Future<void> _reloadCardsForLanguage() async {
    final english = LanguageScope.isEnglish(context);
    final raw = await rootBundle.loadString(english ? 'assets/data/cards_en.json' : 'assets/data/cards.json');
    final decoded = jsonDecode(raw) as List;
    if (mounted) setState(() { _cards = decoded.map((e) => TarotCard.fromJson(Map<String, dynamic>.from(e))).toList(); currentCards = _cards; });
  }

  Future<void> _saveFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('favoriteSpreads', _favorites.toList());
  }

  Future<void> _saveSpreads() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('allSpreads', jsonEncode(_spreads.map((s) => s.toJson()).toList()));
    // Удаляем старый ключ после миграции на общий список.
    await prefs.remove('customSpreads');
  }

  void _toggleFavorite(String id) {
    setState(() {
      if (_favorites.contains(id)) {
        _favorites.remove(id);
      } else {
        _favorites.add(id);
      }
    });
    _saveFavorites();
  }

  Future<void> _addSpread() async {
    final result = await _spreadsNavigatorKey.currentState?.push<TarotSpread>(
      MaterialPageRoute(builder: (_) => SpreadEditorPage()),
    );
    if (result != null && mounted) {
      setState(() => _spreads.add(result));
      await _saveSpreads();
    }
  }

  Future<TarotSpread?> _editSpread(TarotSpread old) async {
    final result = await _spreadsNavigatorKey.currentState?.push<TarotSpread>(
      MaterialPageRoute(builder: (_) => SpreadEditorPage(existing: old)),
    );
    if (result != null && mounted) {
      setState(() {
        final index = _spreads.indexWhere((s) => s.id == old.id);
        if (index >= 0) _spreads[index] = result;
      });
      await _saveSpreads();
    }
    return result;
  }

  Future<bool> _deleteSpread(TarotSpread spread) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr(context, 'Удалить расклад?', 'Delete spread?')),
        content: Text(tr(context, '«${spread.title}» будет удалён с устройства.', '“${spread.title}” will be deleted from this device.')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(tr(context, 'Отмена', 'Cancel'))),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(tr(context, 'Удалить', 'Delete'))),
        ],
      ),
    );
    if (yes == true && mounted) {
      setState(() {
        _spreads.removeWhere((s) => s.id == spread.id);
        _favorites.remove(spread.id);
      });
      await _saveSpreads();
      await _saveFavorites();
      return true;
    }
    return false;
  }

  Future<void> _showAboutPoem() async {
    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => Dialog(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => Navigator.of(dialogContext).pop(),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 28, vertical: 30),
            child: Text(
              'Я знаю точно наперед -\n\n'
              'Сегодня кто-нибудь умрет.\n\n'
              'Я знаю где, я знаю как.\n\n'
              'Я не гадалка, я - маньяк.',
              textAlign: TextAlign.center,
              style: TextStyle(fontStyle: FontStyle.italic, height: 1.35),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showAppInfo() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('About'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tarot Reference'),
            SizedBox(height: 6),
            Text('Version $appVersion'),
            Text('Build: $buildDate'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _showAboutPoem();
            },
            child: const Text('About'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tarot Reference'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(38, 34),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
              ),
              onPressed: () async { widget.onLanguageToggle(); await Future<void>.delayed(Duration.zero); await _reloadCardsForLanguage(); },
              child: Text(LanguageScope.isEnglish(context) ? 'en' : 'ru',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
            ),
          ),
          PopupMenuButton<ThemeMode>(
            tooltip: tr(context, 'Тема оформления', 'Appearance'),
            icon: const Icon(Icons.contrast_outlined),
            onSelected: widget.onThemeChanged,
            itemBuilder: (_) => [
              PopupMenuItem(value: ThemeMode.light, child: Text(tr(context, 'Светлая тема', 'Light theme'))),
              PopupMenuItem(value: ThemeMode.dark, child: Text(tr(context, 'Тёмная тема', 'Dark theme'))),
            ],
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Row(
                    children: [
                      _TopTab(label: tr(context, 'Расклады', 'Spreads'), selected: _tab == 0, onTap: () => setState(() => _tab = 0)),
                      const SizedBox(width: 8),
                      _TopTab(label: tr(context, 'Значения карт', 'Card meanings'), selected: _tab == 1, onTap: () => setState(() => _tab = 1)),
                    ],
                  ),
                ),
                Expanded(
                  child: IndexedStack(
                    index: _tab,
                    children: [
                      NavigatorPopHandler<Object>(
                        enabled: _tab == 0,
                        onPop: () { _spreadsNavigatorKey.currentState?.maybePop(); },
                        child: Navigator(
                          key: _spreadsNavigatorKey,
                          onGenerateRoute: (_) => MaterialPageRoute(
                            builder: (_) => SpreadsTab(
                              spreads: _spreads,
                              favorites: _favorites,
                              onToggleFavorite: _toggleFavorite,
                              onAdd: _addSpread,
                              onEdit: _editSpread,
                              onDelete: _deleteSpread,
                              onInfo: _showAppInfo,
                            ),
                          ),
                        ),
                      ),
                      NavigatorPopHandler<Object>(
                        enabled: _tab == 1,
                        onPop: () { _cardsNavigatorKey.currentState?.maybePop(); },
                        child: Navigator(
                          key: _cardsNavigatorKey,
                          onGenerateRoute: (_) => MaterialPageRoute(
                            builder: (_) => CardsTab(cards: _cards),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}


class _TopTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _TopTab({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? scheme.secondaryContainer : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(label, style: TextStyle(
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? scheme.onSecondaryContainer : scheme.onSurfaceVariant,
            )),
          ),
        ),
      ),
    );
  }
}

class SpreadsTab extends StatelessWidget {
  final List<TarotSpread> spreads;
  final Set<String> favorites;
  final ValueChanged<String> onToggleFavorite;
  final VoidCallback onAdd;
  final Future<TarotSpread?> Function(TarotSpread) onEdit;
  final Future<bool> Function(TarotSpread) onDelete;
  final VoidCallback onInfo;

  const SpreadsTab({
    super.key,
    required this.spreads,
    required this.favorites,
    required this.onToggleFavorite,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
    required this.onInfo,
  });

  @override
  Widget build(BuildContext context) {
    final sorted = [...spreads]..sort((a, b) {
      final af = favorites.contains(a.id) ? 0 : 1;
      final bf = favorites.contains(b.id) ? 0 : 1;
      return af.compareTo(bf);
    });
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 2, 20, 10),
          child: Row(
            children: [
              Expanded(child: Text(tr(context, 'Расклады', 'Spreads'), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700))),
              IconButton(
                onPressed: onInfo,
                tooltip: 'About',
                icon: const Icon(Icons.info_outline),
              ),
              IconButton.filledTonal(
                onPressed: onAdd,
                tooltip: tr(context, 'Добавить расклад', 'Add spread'),
                icon: const Icon(Icons.add),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            key: const PageStorageKey('spreads-list'),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            itemCount: sorted.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final spread = sorted[index];
              final favorite = favorites.contains(spread.id);
              return Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => SpreadDetailPage(
                      spread: spread,
                      onEdit: () => onEdit(spread),
                      onDelete: () async {
                        final deleted = await onDelete(spread);
                        if (deleted && context.mounted) {
                          Navigator.of(context).pop();
                        }
                      },
                    ),
                  )),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(spread.title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                            const SizedBox(height: 5),
                            Text(spread.description, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                            const SizedBox(height: 7),
                            Text('${spread.positions.length} ${tr(context, 'карт', 'cards')}', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                          ],
                        )),
                        IconButton(
                          tooltip: favorite ? tr(context, 'Убрать из избранного', 'Remove from favorites') : tr(context, 'В избранное', 'Add to favorites'),
                          onPressed: () => onToggleFavorite(spread.id),
                          icon: Icon(favorite ? Icons.star_rounded : Icons.star_border_rounded,
                            color: favorite ? const Color(0xFFD2A33A) : Theme.of(context).colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}


class CardsTab extends StatelessWidget {
  final List<TarotCard> cards;
  const CardsTab({super.key, required this.cards});

  @override
  Widget build(BuildContext context) {
    LanguageScope.isEnglish(context);
    final displayCards = currentCards.isEmpty ? cards : currentCards;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 2, 20, 10),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(tr(context, 'Значения карт', 'Card meanings'), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
          ),
        ),
        Expanded(
          child: GridView.builder(
            key: const PageStorageKey('cards-grid'),
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3, crossAxisSpacing: 10, mainAxisSpacing: 12,
              childAspectRatio: .61,
            ),
            itemCount: displayCards.length,
            itemBuilder: (context, index) {
              final card = displayCards[index];
              return InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => CardDetailPage(card: card),
                )),
                child: Column(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(card.image, fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.broken_image_outlined))),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(card.isBlank ? tr(context, 'Бланка', 'The Blank Card') : '${card.id}. ${card.displayTitle}',
                      maxLines: 2, overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600)),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class CardDetailPage extends StatefulWidget {
  final TarotCard card;
  const CardDetailPage({super.key, required this.card});
  @override
  State<CardDetailPage> createState() => _CardDetailPageState();
}

class _CardDetailPageState extends State<CardDetailPage> {
  bool _reversed = false;
  final ScrollController _scrollController = ScrollController();
  final Map<int, GlobalKey> _sectionKeys = {};

  List<CardAspect> get _aspects {
    final current = currentCards.firstWhere((c) => c.id == widget.card.id, orElse: () => widget.card);
    return _reversed ? current.reversed : current.upright;
  }

  @override
  void initState() {
    super.initState();
    for (var i = 0; i < 10; i++) {
      _sectionKeys[i] = GlobalKey();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _goTo(int index) async {
    final context = _sectionKeys[index]?.currentContext;
    if (context != null) {
      await Scrollable.ensureVisible(context,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
        alignment: .04);
    }
  }

  @override
  Widget build(BuildContext context) {
    LanguageScope.isEnglish(context);
    final card = currentCards.firstWhere((c) => c.id == widget.card.id, orElse: () => widget.card);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: tr(context, 'Назад к картам', 'Back to cards'),
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(card.isBlank ? tr(context, 'Бланка', 'The Blank Card') : '${card.id}. ${card.displayTitle}',
          maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: SegmentedButton<bool>(
              segments: [
                ButtonSegment(value: false, label: Text(tr(context, 'Прямое', 'Upright'))),
                ButtonSegment(value: true, label: Text(tr(context, 'Перевёрнутое', 'Reversed'))),
              ],
              selected: {_reversed},
              onSelectionChanged: (v) {
                setState(() => _reversed = v.first);
                _scrollController.jumpTo(0);
              },
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Transform.rotate(
                        angle: _reversed ? math.pi : 0,
                        child: Image.asset(card.image, height: 300, fit: BoxFit.contain),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8, runSpacing: 8,
                    children: List.generate(_aspects.length, (i) => ActionChip(
                      label: Text(_aspects[i].title),
                      onPressed: () => _goTo(i),
                    )),
                  ),
                  const SizedBox(height: 20),
                  if (_aspects.isEmpty)
                    Text(tr(context, 'Для этой карты пока нет текста толкования.', 'No interpretation is available for this card yet.'))
                  else
                    ...List.generate(_aspects.length, (i) {
                      final aspect = _aspects[i];
                      return Padding(
                        key: _sectionKeys[i],
                        padding: const EdgeInsets.only(bottom: 22),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(aspect.title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                            const SizedBox(height: 7),
                            Text(aspect.text, style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.55)),
                          ],
                        ),
                      );
                    }),
                  const SizedBox(height: 8),
                  Center(
                    child: TextButton.icon(
                      onPressed: () => _scrollController.animateTo(0,
                        duration: const Duration(milliseconds: 350), curve: Curves.easeInOut),
                      icon: const Icon(Icons.arrow_upward, size: 18),
                      label: Text(tr(context, 'Наверх', 'Back to top')),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SpreadDetailPage extends StatefulWidget {
  final TarotSpread spread;
  final Future<TarotSpread?> Function() onEdit;
  final VoidCallback onDelete;
  const SpreadDetailPage({
    super.key,
    required this.spread,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<SpreadDetailPage> createState() => _SpreadDetailPageState();
}

class _SpreadDetailPageState extends State<SpreadDetailPage> {
  late TarotSpread _spread;

  @override
  void initState() {
    super.initState();
    _spread = widget.spread;
  }

  Future<void> _edit() async {
    final updated = await widget.onEdit();
    if (updated != null && mounted) {
      setState(() => _spread = updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    final spread = _spread;
    final sorted = [...spread.positions]..sort((a, b) => a.order.compareTo(b.order));
    final byCell = <String, SpreadPosition>{};
    for (final p in spread.positions) {
      byCell['${p.x},${p.y}'] = p;
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(spread.title),
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'edit') _edit();
              if (v == 'delete') widget.onDelete();
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'edit', child: Text(tr(context, 'Редактировать', 'Edit'))),
              PopupMenuItem(value: 'delete', child: Text(tr(context, 'Удалить', 'Delete'))),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(spread.description, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 20),
          LayoutBuilder(builder: (context, constraints) {
            final cellWidth = math.max(54.0, (constraints.maxWidth - (spread.gridWidth - 1) * 8) / spread.gridWidth);
            final cellHeight = cellWidth * 1.25;
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: spread.gridWidth * cellWidth + (spread.gridWidth - 1) * 8,
                child: Column(
                  children: List.generate(spread.gridHeight, (y) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: List.generate(spread.gridWidth, (x) {
                        final p = byCell['$x,$y'];
                        return Container(
                          width: cellWidth, height: cellHeight,
                          margin: EdgeInsets.only(right: x == spread.gridWidth - 1 ? 0 : 8),
                          decoration: BoxDecoration(
                            color: p == null ? Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(.35) : Theme.of(context).colorScheme.secondaryContainer,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
                          ),
                          alignment: Alignment.center,
                          child: p == null ? const SizedBox.shrink() : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('${p.number}', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                              Text(p.title, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.labelSmall),
                            ],
                          ),
                        );
                      }),
                    ),
                  )),
                ),
              ),
            );
          }),
          const SizedBox(height: 22),
          Text(tr(context, 'Порядок выкладки и значения позиций', 'Dealing order and position meanings'), style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          ...sorted.map((p) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              CircleAvatar(radius: 15, child: Text('${p.order}')),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(p.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 3),
                Text(p.meaning, style: Theme.of(context).textTheme.bodyMedium),
                Text('${tr(context, 'Позиция', 'Position')} ${p.number}', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
              ])),
            ]),
          )),
        ],
      ),
    );
  }
}


class SpreadEditorPage extends StatefulWidget {
  final TarotSpread? existing;
  SpreadEditorPage({super.key, this.existing});
  @override
  State<SpreadEditorPage> createState() => _SpreadEditorPageState();
}

class _SpreadEditorPageState extends State<SpreadEditorPage> {
  late final TextEditingController _title;
  late final TextEditingController _description;
  late int _width;
  late int _height;
  final Map<String, SpreadPosition> _positions = {};

  @override
  void initState() {
    super.initState();
    final old = widget.existing;
    _title = TextEditingController(text: old?.title ?? '');
    _description = TextEditingController(text: old?.description ?? '');
    _width = old?.gridWidth ?? 3;
    _height = old?.gridHeight ?? 3;
    for (final p in old?.positions ?? []) {
      _positions['${p.x},${p.y}'] = p;
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _editCell(int x, int y) async {
    final key = '$x,$y';
    final old = _positions[key];
    if (old == null && _positions.length >= 78) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr(context, 'В одном раскладе может быть не более 78 позиций.', 'A spread can contain no more than 78 positions.'))),
      );
      return;
    }
    final number = TextEditingController(text: '${old?.number ?? _positions.length + 1}');
    final order = TextEditingController(text: '${old?.order ?? _positions.length + 1}');
    final title = TextEditingController(text: old?.title ?? '');
    final meaning = TextEditingController(text: old?.meaning ?? '');
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(old == null ? tr(context, 'Добавить позицию', 'Add position') : tr(context, 'Изменить позицию', 'Edit position')),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: number, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: tr(context, 'Номер позиции', 'Position number'))),
            const SizedBox(height: 8),
            TextField(controller: order, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: tr(context, 'Очередность выкладки', 'Dealing order'))),
            const SizedBox(height: 8),
            TextField(controller: title, decoration: InputDecoration(labelText: tr(context, 'Название позиции', 'Position title'))),
            const SizedBox(height: 8),
            TextField(controller: meaning, minLines: 2, maxLines: 4, decoration: InputDecoration(labelText: tr(context, 'Значение позиции', 'Position meaning'))),
          ]),
        ),
        actions: [
          if (old != null) TextButton(onPressed: () => Navigator.pop(context, false), child: Text(tr(context, 'Удалить', 'Delete'))),
          TextButton(onPressed: () => Navigator.pop(context), child: Text(tr(context, 'Отмена', 'Cancel'))),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(tr(context, 'Сохранить', 'Save'))),
        ],
      ),
    );
    if (result == true) {
      setState(() {
        _positions[key] = SpreadPosition(
          number: int.tryParse(number.text) ?? _positions.length + 1,
          x: x, y: y,
          order: int.tryParse(order.text) ?? _positions.length + 1,
          title: title.text.trim().isEmpty ? tr(context, 'Позиция ${_positions.length + 1}', 'Position ${_positions.length + 1}') : title.text.trim(),
          meaning: meaning.text.trim(),
        );
      });
    } else if (result == false && old != null) {
      setState(() => _positions.remove(key));
    }
    number.dispose(); order.dispose(); title.dispose(); meaning.dispose();
  }

  void _save() {
    if (_title.text.trim().isEmpty || _positions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr(context, 'Укажите название и добавьте хотя бы одну позицию.', 'Enter a name and add at least one position.'))));
      return;
    }
    final spread = TarotSpread(
      id: widget.existing?.id ?? 'custom_${DateTime.now().microsecondsSinceEpoch}',
      title: _title.text.trim(),
      description: _description.text.trim(),
      gridWidth: _width,
      gridHeight: _height,
      isCustom: widget.existing?.isCustom ?? true,
      positions: _positions.values.toList()..sort((a,b) => a.order.compareTo(b.order)),
    );
    Navigator.of(context).pop(spread);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.existing == null ? tr(context, 'Новый расклад', 'New spread') : tr(context, 'Редактировать расклад', 'Edit spread'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(controller: _title, decoration: InputDecoration(labelText: tr(context, 'Название расклада', 'Spread name'))),
          const SizedBox(height: 12),
          TextField(controller: _description, minLines: 2, maxLines: 4, decoration: InputDecoration(labelText: tr(context, 'Краткое описание', 'Short description'))),
          const SizedBox(height: 18),
          Text(tr(context, 'Размер сетки', 'Grid size'), style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: DropdownButtonFormField<int>(
              value: _width, decoration: InputDecoration(labelText: tr(context, 'Ширина', 'Width')),
              items: List.generate(12, (i) => DropdownMenuItem(value: i+1, child: Text('${i+1}'))),
              onChanged: (v) => setState(() => _width = v ?? _width),
            )),
            const SizedBox(width: 12),
            Expanded(child: DropdownButtonFormField<int>(
              value: _height, decoration: InputDecoration(labelText: tr(context, 'Высота', 'Height')),
              items: List.generate(12, (i) => DropdownMenuItem(value: i+1, child: Text('${i+1}'))),
              onChanged: (v) => setState(() => _height = v ?? _height),
            )),
          ]),
          const SizedBox(height: 18),
          Text(tr(context, 'Нажмите на ячейку, чтобы добавить или изменить позицию.', 'Tap a cell to add or edit a position.'),
            style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 10),
          LayoutBuilder(builder: (context, constraints) {
            final cell = math.max(42.0, (constraints.maxWidth - (_width-1)*6) / _width);
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: _width * cell + (_width-1)*6,
                child: Column(children: List.generate(_height, (y) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(children: List.generate(_width, (x) {
                    final p = _positions['$x,$y'];
                    return Container(
                      width: cell, height: cell * 1.25,
                      margin: EdgeInsets.only(right: x == _width-1 ? 0 : 6),
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: () => _editCell(x,y),
                        child: p == null ? const Icon(Icons.add, size: 18) : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('${p.number}', style: const TextStyle(fontWeight: FontWeight.bold)),
                            Text(p.title, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10)),
                          ],
                        ),
                      ),
                    );
                  })),
                ))),
              ),
            );
          }),
          const SizedBox(height: 24),
          FilledButton.icon(onPressed: _save, icon: const Icon(Icons.save_outlined), label: Text(tr(context, 'Сохранить расклад', 'Save spread'))),
        ],
      ),
    );
  }
}
