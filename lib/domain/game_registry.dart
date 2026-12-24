import 'board_game.dart';
import '../games/alchemists/alchemists_game.dart';
import '../games/castles_of_burgundy/cob_game.dart';
import '../games/cat_in_the_box/cat_in_the_box_game.dart';
import '../games/forest_shuffle/forest_shuffle_game.dart';
import '../games/century/century_east_to_west_all_game.dart';
import '../games/century/century_east_to_west_ew_game.dart';
import '../games/century/century_east_to_west_game.dart';
import '../games/century/century_eastern_wonders_game.dart';
import '../games/century/century_game.dart';
import '../games/century/century_new_world_game.dart';
import '../games/century/century_sand_to_sea_game.dart';
import '../games/great_western_trail/gwt_2e_game.dart';
import '../games/great_western_trail/gwt_argentina_game.dart';
import '../games/great_western_trail/gwt_el_paso_game.dart';
import '../games/great_western_trail/gwt_game.dart';
import '../games/great_western_trail/gwt_new_zealand_game.dart';
import '../games/lost_ruins_of_arnak/arnak_game.dart';
import '../games/new_york_zoo/new_york_zoo_game.dart';
import '../games/project_l/project_l_game.dart';
import '../games/shelfie_stacker/shelfie_game.dart';
import '../games/splendor/splendor_game.dart';
import '../games/stone_age/stone_age_game.dart';
import '../games/sushi_go_party/sushi_go_party_game.dart';
import '../games/takenoko/takenoko_game.dart';
import '../games/turing_machine/turing_game.dart';

/// Single registration point for available board games.
class GameRegistry {
  GameRegistry({List<BoardGame>? games})
    : games = List.unmodifiable(
        games ??
            const [
              GreatWesternTrailGame(),
              GreatWesternTrailSecondEditionGame(),
              GreatWesternTrailArgentinaGame(),
              GreatWesternTrailNewZealandGame(),
              GreatWesternTrailElPasoGame(),
              CenturySpiceRoadGame(),
              CenturyEasternWondersGame(),
              CenturyNewWorldGame(),
              // The combination games come after the three standalones.
              CenturySandToSeaGame(),
              CenturyEastToWestGame(),
              CenturyEastToWestEwGame(),
              CenturyEastToWestAllGame(),
              LostRuinsOfArnakGame(),
              CastlesOfBurgundySpecialEditionGame(),
              TakenokoGame(),
              StoneAgeGame(),
              SushiGoPartyGame(),
              CatInTheBoxGame(),
              ForestShuffleGame(),
              NewYorkZooGame(),
              ShelfieStackerGame(),
              TuringMachineGame(),
              AlchemistsGame(),
              SplendorGame(),
              ProjectLGame(),
            ],
      );

  final List<BoardGame> games;

  BoardGame lookup(String id) {
    return games.firstWhere(
      (game) => game.id == id,
      orElse: () => throw StateError('Unknown board game: $id'),
    );
  }

  BoardGame? tryLookup(String id) {
    for (final game in games) {
      if (game.id == id) {
        return game;
      }
    }
    return null;
  }
}
