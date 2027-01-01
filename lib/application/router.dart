import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../domain/models/configuration.dart';
import '../domain/models/player.dart';
import '../features/gameplay/physical/gather_crew_screen.dart';
import '../features/gameplay/physical/how_to_play_screen.dart';
import '../features/gameplay/physical/match_setup_screen.dart';
import '../features/gameplay/physical/match_summary_screen.dart';
import '../features/gameplay/physical/physical_session_screen.dart';
import '../features/gameplay/physical/setup_draft.dart';
import '../features/home/home_screen.dart';
import '../features/recovery/recovery_screen.dart'
    show RecoveryScreen, kEnableRecoveryScreen;

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        name: 'home',
        pageBuilder: (context, state) => NoTransitionPage<void>(
          key: state.pageKey,
          child: const HomeScreen(),
        ),
        routes: [
          GoRoute(
            path: 'match',
            name: 'match',
            pageBuilder: (context, state) {
              final extra = state.extra;
              return NoTransitionPage<void>(
                key: state.pageKey,
                child: GatherCrewScreen(
                  initial: extra is SetupDraft ? extra : null,
                  replaceMatchId: state.uri.queryParameters['replace'],
                ),
              );
            },
            routes: [
              GoRoute(
                path: 'setup',
                name: 'match-setup',
                pageBuilder: (context, state) {
                  return NoTransitionPage<void>(
                    key: state.pageKey,
                    child: MatchSetupScreen(
                      initial: _draftFrom(state.extra),
                      replaceMatchId: state.uri.queryParameters['replace'],
                    ),
                  );
                },
              ),
              GoRoute(
                path: 'summary',
                name: 'match-summary',
                pageBuilder: (context, state) {
                  return NoTransitionPage<void>(
                    key: state.pageKey,
                    child: MatchSummaryScreen(
                      initial: _draftFrom(state.extra),
                      replaceMatchId: state.uri.queryParameters['replace'],
                    ),
                  );
                },
              ),
              GoRoute(
                path: 'howto',
                name: 'match-howto',
                pageBuilder: (context, state) {
                  return NoTransitionPage<void>(
                    key: state.pageKey,
                    child: HowToPlayScreen(
                      initial: _draftFrom(state.extra),
                      replaceMatchId: state.uri.queryParameters['replace'],
                      // Mid-match (pause) opens with ?view=1 — Got it only pops.
                      viewOnly: state.uri.queryParameters['view'] == '1',
                    ),
                  );
                },
              ),
              GoRoute(
                path: 'play',
                name: 'match-play',
                pageBuilder: (context, state) => NoTransitionPage<void>(
                  key: state.pageKey,
                  child: const PhysicalSessionScreen(),
                ),
              ),
            ],
          ),
          GoRoute(
            path: 'recovery',
            name: 'recovery',
            redirect: (context, state) {
              // Recovery UI disabled; keep route for tests / re-enable.
              if (!kEnableRecoveryScreen) {
                return '/';
              }
              return null;
            },
            pageBuilder: (context, state) => NoTransitionPage<void>(
              key: state.pageKey,
              child: const RecoveryScreen(),
            ),
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

SetupDraft _draftFrom(Object? extra) {
  if (extra is SetupDraft) {
    return extra;
  }
  return const SetupDraft(
    roster: [
      Player(id: 'player-1', name: 'Player 1', avatarIndex: 0),
      Player(id: 'player-2', name: 'Player 2', avatarIndex: 1),
    ],
    settings: MatchSettings(),
  );
}
