import '../core/constants.dart';

// ─────────────────────────────────────────────
// COUNTRY MODEL
// Represents a single country/territory entry
// Used by FlagData, QuestionService, and all screens
// ─────────────────────────────────────────────

class Country {
  const Country({
    required this.code,
    required this.name,
    required this.continent,
    required this.difficulty,
  });

  /// ISO 3166-1 alpha-2 code — matches flag asset filename
  /// e.g. 'us' → assets/flags/us.webp
  final String code;

  /// Display name of the country/territory
  final String name;

  /// Which continent this country belongs to
  final Continent continent;

  /// Difficulty level for quiz filtering
  final Difficulty difficulty;

  // ── Computed properties ──────────────────────

  /// Full asset path for flag image
  String get flagAsset => 'assets/flags/${code.toLowerCase()}.webp';

  /// Whether this is a territory rather than a sovereign state
  /// Territories are always expert difficulty
  bool get isTerritory => difficulty == Difficulty.expert &&
      _knownTerritories.contains(code);

  // ── Equality & hashing ───────────────────────

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Country &&
          runtimeType == other.runtimeType &&
          code == other.code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => 'Country(code: $code, name: $name)';

  // ── copyWith ─────────────────────────────────

  Country copyWith({
    String? code,
    String? name,
    Continent? continent,
    Difficulty? difficulty,
  }) {
    return Country(
      code: code ?? this.code,
      continent: continent ?? this.continent,
      difficulty: difficulty ?? this.difficulty,
      name: name ?? this.name,
    );
  }

  // ── JSON serialization ───────────────────────

  Map<String, dynamic> toJson() => {
        'code': code,
        'name': name,
        'continent': continent.name,
        'difficulty': difficulty.name,
      };

  factory Country.fromJson(Map<String, dynamic> json) => Country(
        code: json['code'] as String,
        name: json['name'] as String,
        continent: Continent.values.firstWhere(
          (c) => c.name == json['continent'],
          orElse: () => Continent.world,
        ),
        difficulty: Difficulty.values.firstWhere(
          (d) => d.name == json['difficulty'],
          orElse: () => Difficulty.expert,
        ),
      );
}

// ─────────────────────────────────────────────
// KNOWN TERRITORIES SET
// Used by Country.isTerritory getter
// ─────────────────────────────────────────────

const Set<String> _knownTerritories = {
  // Africa territories
  'eh', 're', 'yt',

  // Asia territories
  'hk', 'mo',

  // Europe territories
  'gi', 'je', 'gg', 'im', 'fo', 'ax',

  // Americas territories
  'pr', 'vi', 'ky', 'gp', 'mq', 'aw',
  'bq', 'cw', 'sx', 'tc', 'vg', 'ai',
  'ms', 'fk', 'gf', 'pm',

  // Oceania territories
  'nc', 'pf', 'gu', 'mp', 'as', 'ck',
  'nu', 'tk', 'wf', 'nf', 'cx', 'cc', 'pn',
};