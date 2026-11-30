import '../../domain/json_values.dart';
import '../../domain/models/game_config.dart';
import '../../domain/models/game_state.dart';
import '../../domain/models/game_status.dart';
import '../../domain/models/player.dart';

class StoneAgeConfig extends GameConfig {
  const StoneAgeConfig({this.expansion = false});

  /// Stone Age: The Expansion: a 5th player, the merchant and jewelry.
  final bool expansion;

  StoneAgeConfig copyWith({bool? expansion}) =>
      StoneAgeConfig(expansion: expansion ?? this.expansion);

  @override
  Map<String, dynamic> toJson() => {'expansion': expansion};

  factory StoneAgeConfig.fromJson(Map<String, dynamic> json) =>
      StoneAgeConfig(expansion: json['expansion'] == true);
}

/// One player's column on the score pad.
class StoneAgeLine {
  const StoneAgeLine({
    this.track = 0,
    this.cultureFirst = 0,
    this.cultureSecond = 0,
    this.farmers = 0,
    this.foodTrack = 0,
    this.toolMakers = 0,
    this.tools = 0,
    this.hutBuilders = 0,
    this.buildings = 0,
    this.shamans = 0,
    this.people = 0,
    this.merchants = 0,
    this.merchantTrack = 0,
    this.resources = 0,
  });

  /// Points on the score track when the game ends. Can be negative.
  final int track;

  /// Different culture symbols in the first set, and in the second set.
  final int cultureFirst;
  final int cultureSecond;

  /// Figures on sand-bottomed cards, and what each multiplies.
  final int farmers;
  final int foodTrack;
  final int toolMakers;
  final int tools;
  final int hutBuilders;
  final int buildings;
  final int shamans;
  final int people;

  /// Expansion: merchants on sand-bottomed cards × merchant track space.
  final int merchants;
  final int merchantTrack;

  /// Wood, brick, stone and gold left (food scores nothing).
  final int resources;

  int get culturePoints =>
      cultureFirst * cultureFirst + cultureSecond * cultureSecond;
  int get farmerPoints => farmers * foodTrack;
  int get toolMakerPoints => toolMakers * tools;
  int get hutBuilderPoints => hutBuilders * buildings;
  int get shamanPoints => shamans * people;
  int get merchantPoints => merchants * merchantTrack;

  int get total =>
      track +
      culturePoints +
      farmerPoints +
      toolMakerPoints +
      hutBuilderPoints +
      shamanPoints +
      merchantPoints +
      resources;

  /// Tie-breaker: food track + tools + people.
  int get tieBreak => foodTrack + tools + people;

  bool get isEmpty =>
      track == 0 &&
      cultureFirst == 0 &&
      cultureSecond == 0 &&
      farmers == 0 &&
      foodTrack == 0 &&
      toolMakers == 0 &&
      tools == 0 &&
      hutBuilders == 0 &&
      buildings == 0 &&
      shamans == 0 &&
      people == 0 &&
      merchants == 0 &&
      merchantTrack == 0 &&
      resources == 0;

  StoneAgeLine copyWith({
    int? track,
    int? cultureFirst,
    int? cultureSecond,
    int? farmers,
    int? foodTrack,
    int? toolMakers,
    int? tools,
    int? hutBuilders,
    int? buildings,
    int? shamans,
    int? people,
    int? merchants,
    int? merchantTrack,
    int? resources,
  }) {
    return StoneAgeLine(
      track: track ?? this.track,
      cultureFirst: cultureFirst ?? this.cultureFirst,
      cultureSecond: cultureSecond ?? this.cultureSecond,
      farmers: farmers ?? this.farmers,
      foodTrack: foodTrack ?? this.foodTrack,
      toolMakers: toolMakers ?? this.toolMakers,
      tools: tools ?? this.tools,
      hutBuilders: hutBuilders ?? this.hutBuilders,
      buildings: buildings ?? this.buildings,
      shamans: shamans ?? this.shamans,
      people: people ?? this.people,
      merchants: merchants ?? this.merchants,
      merchantTrack: merchantTrack ?? this.merchantTrack,
      resources: resources ?? this.resources,
    );
  }

  Map<String, dynamic> toJson() => {
    'track': track,
    'cultureFirst': cultureFirst,
    'cultureSecond': cultureSecond,
    'farmers': farmers,
    'foodTrack': foodTrack,
    'toolMakers': toolMakers,
    'tools': tools,
    'hutBuilders': hutBuilders,
    'buildings': buildings,
    'shamans': shamans,
    'people': people,
    'merchants': merchants,
    'merchantTrack': merchantTrack,
    'resources': resources,
  };

  factory StoneAgeLine.fromJson(Map<String, dynamic> json) {
    return StoneAgeLine(
      track: readInt(json['track']),
      cultureFirst: readInt(json['cultureFirst']),
      cultureSecond: readInt(json['cultureSecond']),
      farmers: readInt(json['farmers']),
      foodTrack: readInt(json['foodTrack']),
      toolMakers: readInt(json['toolMakers']),
      tools: readInt(json['tools']),
      hutBuilders: readInt(json['hutBuilders']),
      buildings: readInt(json['buildings']),
      shamans: readInt(json['shamans']),
      people: readInt(json['people']),
      merchants: readInt(json['merchants']),
      merchantTrack: readInt(json['merchantTrack']),
      resources: readInt(json['resources']),
    );
  }
}

class StoneAgeState extends GameState {
  const StoneAgeState({
    required this.players,
    required this.status,
    required this.lines,
    this.config = const StoneAgeConfig(),
  });

  @override
  final List<Player> players;

  @override
  final GameStatus status;

  final Map<String, StoneAgeLine> lines;

  @override
  final StoneAgeConfig config;

  bool get expansion => config.expansion;

  StoneAgeLine lineFor(String playerId) =>
      lines[playerId] ?? const StoneAgeLine();

  /// A player's total. Merchant points only count with the expansion on,
  /// so turning it off keeps the numbers but drops them from the total.
  int totalFor(String playerId) {
    final line = lineFor(playerId);
    return line.total - (expansion ? 0 : line.merchantPoints);
  }

  StoneAgeState copyWithConfig(StoneAgeConfig config) {
    return StoneAgeState(
      players: players,
      status: status,
      config: config,
      lines: lines,
    );
  }

  StoneAgeState updateLine(String playerId, StoneAgeLine line) {
    return StoneAgeState(
      players: players,
      status: status,
      config: config,
      lines: {...lines, playerId: line},
    );
  }

  @override
  GameState copyWithPlayers(List<Player> players) {
    return StoneAgeState(
      players: players,
      status: status,
      config: config,
      lines: {
        for (final player in players)
          player.id: lines[player.id] ?? const StoneAgeLine(),
      },
    );
  }

  @override
  GameState copyWithStatus(GameStatus status) {
    return StoneAgeState(
      players: players,
      status: status,
      config: config,
      lines: lines,
    );
  }

  @override
  Map<String, dynamic> toJson() => {
    'players': players.map((player) => player.toJson()).toList(),
    'status': status.name,
    'config': config.toJson(),
    'lines': {
      for (final entry in lines.entries) entry.key: entry.value.toJson(),
    },
  };

  factory StoneAgeState.fromJson(Map<String, dynamic> json) {
    return StoneAgeState(
      players: readMapList(json['players']).map(Player.fromJson).toList(),
      status: GameStatus.fromName(json['status'] as String?),
      config: StoneAgeConfig.fromJson(readMap(json['config'])),
      lines: {
        for (final entry in readMap(json['lines']).entries)
          entry.key: StoneAgeLine.fromJson(readMap(entry.value)),
      },
    );
  }
}
