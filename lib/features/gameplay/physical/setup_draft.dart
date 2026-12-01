import '../../../domain/models/configuration.dart';
import '../../../domain/models/player.dart';

/// Roster and settings carried through the setup flow.
class SetupDraft {
  const SetupDraft({required this.roster, required this.settings});

  final List<Player> roster;
  final MatchSettings settings;

  SetupDraft copyWith({List<Player>? roster, MatchSettings? settings}) {
    return SetupDraft(
      roster: roster ?? this.roster,
      settings: settings ?? this.settings,
    );
  }
}
